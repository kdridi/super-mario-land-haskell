# Super Mario Land (World, Rev A) · le programme en Haskell

Le jeu complet, écrit dans un petit langage assembleur embarqué dans Haskell : une instruction SM83 par expression, les noms, les commentaires, les tables et le découpage en modules du projet RGBDS d'origine. Sans modification, la construction donne une ROM identique à l'originale, octet pour octet. Aucune ROM et aucune source assembleur du jeu ne sont lues pendant la construction.

```haskell
-- Moves a sprite record by one frame of its jump arc; does nothing when its jump state is JUMP_NONE.
applyArc :: Asm ()
applyArc = do
    label ApplyArc
    ld a [bc]                           -- E = arc index
    ld e a
    ld d 0x00
    dec c                               -- REC_JUMP_STATE
    ld a [bc]
    ...
```

Ce dépôt part de la reconstruction RGBDS `games/super-mario-land` (GBLab `6f2c1f18fd8d`). La migration a été faite une fois par `history/migration/asm2hs.py` ; depuis, **les fichiers `.hs` sont les sources** et se modifient à la main.

## Construire

Il faut Python 3.11 ou plus (bibliothèque standard seulement), GHC 9.6 ou plus (le compilateur et ses bibliothèques livrées, ni cabal ni paquet externe) et RGBDS 1.0.x.

| Commande | Usage |
|---|---|
| `python build.py` | tout construire et comparer à l'empreinte de référence |
| `python build.py --no-check` | construire un jeu modifié dont aucune partie n'a grandi |
| `python build.py --free` | construire un jeu modifié dont les parties peuvent grandir et se déplacer |

GHC est trouvé par `--ghc DOSSIER`, la variable `GHC_BIN` ou le `PATH` ; RGBDS par `--rgbds DOSSIER`, la variable `RGBDS` ou le `PATH`. À défaut, `build.py` essaie les emplacements de cet atelier (`D:\GB\_private\toolchains` pour GHC, le dossier GBLab pour RGBDS).

Résultat dans `build/` : `game.gb`, `game.sym`, `game.map`, `correspondence.tsv` (chaque label avec son adresse et la ligne Haskell qui le définit), et `hs/gen/` (l'assembleur intermédiaire, à lire mais jamais à modifier : il est réécrit à chaque construction).

## La chaîne

1. GHC compile `src/Main.hs` ; le programme obtenu écrit, pour chaque module Haskell du jeu, un fichier d'assembleur RGBDS, et les fichiers de constantes.
2. `tools/convert.py` convertit les images, les cartes et les musiques de `assets/` en tables de données.
3. `rgbasm`, `rgblink` (avec `layout.link`) et `rgbfix` encodent, placent et signent.

Le langage décrit le programme ; l'encodage des instructions en octets reste fait par RGBDS. Voir [docs/haskell.md](docs/haskell.md).

## Où se trouve quoi

| Dossier | Contenu |
|---|---|
| `src/SM83/` | le langage : types (`Types.hs`), vocabulaire (`Asm.hs`), impression pour RGBDS (`Rgbds.hs`), taille des instructions (`Size.hs`) |
| `src/Game/` | le jeu, un dossier par sujet ; `Include/` pour les constantes, `Ram.hs` pour les variables, `Labels.hs` pour les noms partagés entre modules, `Macros.hs` pour les séquences répétées, `All.hs` pour la liste des modules |
| `assets/`, `tools/` | images PNG, cartes Tiled, musiques MIDI et leurs convertisseurs, repris tels quels de la référence |
| `layout.link` | ordre des parties dans la ROM, repris tel quel |
| `tests/` | couverture, modification d'un opérande, équivalence avec la référence, formats des convertisseurs |
| `docs/` | [le langage](docs/haskell.md), puis la documentation du jeu : [architecture](docs/architecture.md), [niveaux](docs/niveaux.md), [graphismes](docs/graphismes.md), [objets et ennemis](docs/objets.md), [musique et sons](docs/musique.md), [limites et doutes](docs/limites.md) |
| `history/` | scripts de la migration, à ne pas rejouer |

Trois modules pour commencer : `src/Game/Objects/ScriptVm.hs` (`RunScript`, l'interpréteur des scripts d'objets), `src/Game/Player/Platforms.hs` (`StandOnObjects`), `src/Game/Player/Jump.hs` (`ApplyArc` et `JumpArcTable`).

## Premières modifications

- **La hauteur du saut.** `JumpArcTable` dans `src/Game/Player/Jump.hs` : pixels montés à chaque image.
- **Une constante.** `src/Game/Include/*.hs` : la ligne `equ NOM valeur`.
- **Une instruction.** Changer l'opérande, puis `python build.py --no-check` ; si la routine grandit, `--free`.
- **Une routine nouvelle.** L'écrire comme les autres (`label Nom` puis les instructions), l'ajouter à la liste de sa section en tête du module, et déclarer `pattern Nom = Sym "Nom"` dans le module, ou dans `Game/Labels.hs` si d'autres modules l'appellent.
- **Un niveau, une image, une musique.** Comme dans la référence : `assets/`, puis `python build.py --free`.

## Vérifier

```
python tests/coverage.py
python tests/mutation.py DOSSIER_DE_TRAVAIL
python tests/reference_equivalence.py DOSSIER_DE_LA_REFERENCE
python tests/formats.py DOSSIER_DE_TRAVAIL
```

- `coverage.py` : aucune source assembleur dans le dépôt, aucune instruction dans les fichiers des convertisseurs, et pour chaque section la taille calculée en Haskell égale celle de l'éditeur de liens. Donne la répartition de la ROM par origine.
- `mutation.py` : sur une copie, change un opérande, prédit les octets modifiés (sommes de contrôle comprises), vérifie que la comparaison échoue, annule et retrouve l'identité.
- `reference_equivalence.py` : compare énoncé par énoncé l'assembleur écrit par Haskell à celui de la référence. Contrôle de la migration, pas de la construction.
- `formats.py` : les convertisseurs, comme dans la référence.

Les essais de la référence qui jouent le jeu dans PyBoy (`modifications.py`, `placement.py`, `sequences.py`) ne sont pas repris ici.

Le projet contient le programme et les ressources d'un jeu protégé par le droit d'auteur : il est destiné à l'étude privée et ne doit pas être publié.
