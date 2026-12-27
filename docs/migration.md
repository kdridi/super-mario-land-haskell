# De la ROM aux sources Haskell

Ce guide décrit le chemin suivi pour ce jeu, de la cartouche d'origine à un dépôt qui la reconstruit seul, et ce qu'il faut refaire pour un autre. Chaque étape est marquée : **automatique** (un programme le fait), **décision** (quelqu'un a choisi), **propre au jeu** (à refaire pour chaque jeu).

```
ROM d'origine ──▶ projet RGBDS documenté ──▶ sources Haskell ──▶ ROM identique
     (1)                  (2)                      (3)                (4)
   hors dépôt          hors dépôt            ce dépôt            ce dépôt, seul
```

Les étapes 1 et 2 sont **en amont** : elles ne font pas partie de ce dépôt, et la construction n'en dépend pas. La frontière est le type `Stmt` de `SM83.Types` (voir [haskell.md](haskell.md)) : un importeur, quel qu'il soit, n'a qu'à produire le texte Haskell qui écrit ces valeurs.

## 1. De la ROM à un projet RGBDS documenté (en amont)

| | |
|---|---|
| Désassembler, suivre le code depuis les vecteurs, séparer code et données | automatique pour l'essentiel, avec des corrections à la main |
| Nommer routines, variables et constantes ; commenter ; découper en fichiers par sujet | **décision** : les noms sont les nôtres, pas ceux des auteurs |
| Reconnaître les formats de données (niveaux, musiques, images) et écrire leurs convertisseurs | **propre au jeu** |
| Vérifier que le projet redonne la ROM, octet pour octet | automatique |

Pour ce jeu, ce travail est le projet `games/super-mario-land` de l'atelier GBLab (révision `6f2c1f18fd8d`) : 77 fichiers `.asm`, 11 fichiers `.inc`, des convertisseurs en Python. Il n'y a pas de désassembleur universel dans ce dépôt, et il n'en faut pas.

## 2. Du projet RGBDS aux modules Haskell (fait une fois)

`history/migration/asm2hs.py` a traduit chaque fichier assembleur en un module Haskell, en une passe (**automatique**, mais le script est écrit pour ce projet : ses conventions de nommage, ses trois macros, ses commentaires). Il est gardé comme document : **il ne sert plus et ne doit pas être rejoué**, il écraserait les sources.

Une routine réelle, avant et après :

```asm
; In: BC = record + REC_ARC_INDEX, HL = step table ended by ARC_END. Clobbers A, C, DE, HL.
ApplyArc::
    ld a, [bc]                          ; E = arc index
    ld e, a
    ld d, $00
    dec c                               ; REC_JUMP_STATE
    ld a, [bc]
    ...
    and a, a
    ret z
    cp a, JUMP_FALLING
    jr z, .falling
```

```haskell
-- In: BC = record + REC_ARC_INDEX, HL = step table ended by ARC_END. Clobbers A, C, DE, HL.
applyArc :: Asm ()
applyArc = do
    label ApplyArc
    ld a [bc]                           -- E = arc index
    ld e a
    ld d 0x00
    dec c                               -- REC_JUMP_STATE
    ld a [bc]
    ...
    and a a
    ret z
    cp a JUMP_FALLING
    jr z ".falling"
```

Elle se trouve dans `super-mario-land/src/Game/Player/Jump.hs`, section `Resume Cut Arc`. Dans la ROM construite, `ApplyArc` est en `03:490D` ; `.\build.cmd where 03:490D` redonne le fichier et la ligne.

Les **décisions** de cette étape, à reprendre ou non pour un autre jeu :

- une définition Haskell par routine (coupée aux labels globaux), un module par fichier assembleur, les mêmes noms ;
- les constantes partagées dans `Game/Include/`, les labels partagés dans `Game/Labels.hs`, les variables dans `Game/Ram.hs` ;
- les macros deviennent des fonctions Haskell (`Game/Macros.hs`) ;
- les octets auxquels rien ne se réfère sont isolés dans `Game/UnusedBytes.hs`, section par section, pour pouvoir les retirer (`--free`).

## 3. Des outils d'origine à une chaîne tout en Haskell (ce dépôt)

Après l'étape 2, les modules Haskell écrivaient encore de l'assembleur pour RGBDS, et les assets passaient par Python. Trois remplacements ont rendu le dépôt autonome :

| Avant | Maintenant | Nature |
|---|---|---|
| `rgbasm` : encoder les instructions | `SM83.Encode` | général : tout le jeu d'instructions SM83, contrôlé par une table écrite à part (500 instructions) |
| `rgblink` + `layout.link` : placer | `GameBoy.Link` + `Game/Layout.hs` | l'éditeur de liens est général ; la disposition est **propre au jeu** (traduite ligne à ligne de `layout.link`) |
| `rgbfix` : en-tête et sommes de contrôle | `GameBoy.Cartridge` + `Game/Cartridge.hs` | l'écriture est générale ; titre, type, version sont **propres au jeu** |
| `conv_graphics.py`, `conv_levels.py`, `conv_music.py` | `Assets.Graphics`, `Assets.Levels`, `Assets.Music` | **propres au jeu** : ce sont ses formats |
| lecture de PNG, TMX, MIDI, TOML | `Formats.Png` (JuicyPixels), `Formats.Tiled` (xml), `Formats.Smf` (binary), `Assets.Settings` (toml-parser) | généraux : des formats standard, sans règle du jeu |

Pendant ce travail, l'ancienne chaîne a servi de **témoin** : sa ROM, son fichier de symboles et sa carte, construits à part dans un dossier temporaire, ont été comparés aux nôtres. Elle n'est plus dans le dépôt et la construction ne l'appelle jamais.

Un asset réel, du fichier à la ROM. Dans `assets/levels/level_1_1.tmx`, calque `Enemies`, le premier objet :

```xml
<object id="1" name="CHIBIBO" type="CHIBIBO" x="672" y="104">
```

`Assets.Levels` en fait un enregistrement de trois octets : le bloc de 16 pixels où l'ennemi apparaît, compté depuis le début de la partie jouable (x = 480) ; sa ligne de 8 pixels, comptée depuis 16 pixels au-dessus de la carte ; son type.

```
bloc  = (672 − 480) / 16 = 12          → $0C
ligne = (104 + 16) / 8   = 15          → $0F      (quart de bloc 0 dans les deux bits du haut)
type  = OBJT_CHIBIBO                   → $00
```

Ce sont les trois premiers octets de `Enemies_1_1`, en `02:6002` : `0C 0F 00`. Le convertisseur n'écrit pas d'octets : il produit les mêmes valeurs `Stmt` qu'un module du jeu (`db [12, 0 .<<. 6 .|. 15, OBJT_CHIBIBO]`), avec le fichier `.tmx` pour lieu. L'éditeur de liens ne distingue pas les deux origines, et `where 02:6002` répond `assets/levels/level_1_1.tmx`.

Ce qu'il a fallu reproduire exactement, et qu'on ne devine pas (**propre au jeu**, trouvé en comparant au témoin) :

- les arrondis des positions (au plus proche pour les ennemis, vers zéro pour les tuyaux et les blocs) ;
- les tris stables : deux ennemis du même bloc gardent l'ordre du calque ;
- le partage des écrans identiques d'une même banque, le premier donnant son nom ;
- une liste vide qui n'a pas d'octet à elle et partage la marque de fin de la précédente ;
- pour la musique, des indications que les notes seules ne portent pas (voir [musique.md](musique.md)) ;
- l'ordre des tables de durées dans la ROM, que l'ancien outil prenait de l'ordre du fichier TOML : il est maintenant écrit (`layout.note_lengths`), parce que le lecteur TOML ne garde pas l'ordre des tables.

## 4. La preuve

`.\build.cmd verify` compare la taille et le SHA-256 à `reference.sha256` ; `.\build.cmd compare CHEMIN` compare octet par octet à une copie locale de la ROM d'origine, après avoir vérifié que c'en est bien une. Voir [construire.md](construire.md).

## Pour un autre jeu

| À refaire | À reprendre tel quel |
|---|---|
| le désassemblage documenté (étape 1) | `hega-sm83` : types, vocabulaire, expressions, encodeur |
| un importeur vers Haskell adapté aux conventions de ce projet-là, ou une écriture directe | `hega-gb` : éditeur de liens, en-tête, rapports |
| la disposition (`Layout.hs`), les paramètres de cartouche | les lecteurs `Formats.*` si le jeu a des assets en PNG, Tiled ou MIDI |
| les convertisseurs d'assets, s'il y en a | la commande `sml` comme modèle (elle tient en un fichier) |
| les variables et constantes, les macros | les essais de `hega-sm83/test` et `hega-gb/test` |

Ce qui manquerait sans doute : d'autres contrôleurs de banques que MBC1 simple (RAM de cartouche, plus de 32 banques), la Game Boy Color (banques de RAM vidéo et de travail), des opérateurs d'expression absents ici. Ils s'ajoutent dans `hega-gb` et `hega-sm83`, sans toucher au jeu.
