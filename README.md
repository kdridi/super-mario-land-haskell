# Super Mario Land (World, Rev A) · construit en Haskell

Le jeu complet, écrit en Haskell : le programme dans un assembleur SM83 embarqué (une instruction par expression), les images en PNG, les niveaux en cartes Tiled, les musiques en MIDI. Un seul programme Haskell lit ces sources, encode les instructions, place les sections, écrit l'en-tête de cartouche et produit la ROM. Sans modification, elle est identique à l'originale, octet pour octet :

| | |
|---|---|
| Taille | 65 536 octets |
| SHA-256 | `49fbd2f61f953d5ef28cab73e357e524c3009ad19fcf30f6a9ee0ae273be41dc` |

Aucune ROM n'est lue pendant la construction, et aucun autre outil n'intervient : ni Python, ni RGBDS, ni fichier assembleur intermédiaire, ni convertisseur externe.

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

## Construire

Il faut, sous Windows, **GHC 9.6.7** et **cabal-install 3.16** (voir [docs/construire.md](docs/construire.md) pour les installer sans rien d'autre). À la racine du dépôt :

```
.\build.cmd
```

La première fois, cabal télécharge et compile les bibliothèques (il faut le réseau, une fois : `cabal update` puis `cabal build all --only-download` ; la suite n'en a plus besoin, voir [les trois temps](docs/construire.md#première-construction-puis-hors-ligne)). Résultat dans `build/` :

| Fichier | Contenu |
|---|---|
| `game.gb` | la ROM |
| `game.sym` | chaque label avec sa banque et son adresse |
| `game.map` | chaque section : banque, adresses, taille, module ; et les zones hors section |
| `game.addresses.tsv` | chaque énoncé : adresse, taille, section, fichier source et ligne |
| `game.inputs.txt` | chaque fichier d'assets lu |

`.\build.cmd` ne contient aucune logique de construction : il trouve `cabal` et `ghc` (dans le `PATH`, ou par les variables `HEGA_CABAL_BIN` et `HEGA_GHC_BIN`) et lance le programme Haskell `sml`. Les mêmes commandes, sans le lanceur : `cabal run -v0 sml -- build`.

## Vérifier

| Commande | Usage |
|---|---|
| `.\build.cmd verify` | construit en mémoire et compare taille et SHA-256 à `reference.sha256` ; code de sortie 1 si différent |
| `.\build.cmd compare CHEMIN.gb` | vérifie d'abord que le fichier donné est bien la ROM d'origine, puis compare octet par octet ; à la première différence : adresse, section, label, fichier et ligne |
| `.\build.cmd check-file build\game.gb` | contrôle le **fichier sur disque** (taille et SHA-256) sans rien construire ; `verify` et `compare`, eux, jugent les sources |
| `.\build.cmd where 03:6A12` | de l'adresse à la source : section, label, fichier Haskell et ligne (ou fichier d'asset) |
| `.\build.cmd build --free` | jeu modifié : sans les trous ni les octets sans usage de l'original, les parties peuvent grandir et se déplacer |
| `.\build.cmd tilesets` | réécrit les images de jeux de tuiles que Tiled affiche (`--check` pour seulement contrôler) |
| `cabal test all` | les trois suites de tests |
| `cabal run -v0 hega-hello -- hello.gb` | un petit programme original, sans rien du jeu, assemblé par les mêmes bibliothèques |

Toute erreur (label inconnu, saut trop long, banque pleine, couleur inattendue dans une image, objet mal placé dans une carte, note hors table…) arrête la construction avec le fichier, la ligne quand il y en a une, et un code de sortie non nul.

## Où se trouve quoi

Trois paquets Cabal, du plus général au plus particulier :

| Paquet | Rôle | Ne connaît pas |
|---|---|---|
| `hega-sm83/` | l'assembleur : énoncés et expressions comme données (`SM83.Types`), vocabulaire (`SM83.Asm`), évaluation (`SM83.Expr`), encodage de toutes les instructions SM83 (`SM83.Encode`) | la Game Boy, les banques, le jeu |
| `hega-gb/` | la cartouche : placement des sections, symboles, banques, contrôles (`GameBoy.Link`), en-tête et sommes de contrôle (`GameBoy.Cartridge`), fichiers de symboles, carte et adresses (`GameBoy.Report`) ; un exemple original dans `examples/hello` | le jeu |
| `super-mario-land/` | le jeu : programme (`src/Game/`), disposition historique (`Game/Layout.hs`), paramètres de cartouche (`Game/Cartridge.hs`), lecteurs de formats (`formats/` : PNG, tuiles, Tiled, MIDI), convertisseurs d'assets (`src/Assets/`), commande `sml` (`app/`) | — |

Et à la racine : `assets/` (images, cartes, musiques et leurs réglages TOML), `docs/`, `reference.sha256` (l'empreinte attendue), `history/` (journal et script de la migration d'origine, qui ne sert plus).

HEGA est le nom des deux bibliothèques générales : ce projet est leur premier utilisateur. Elles restent dans ce dépôt tant qu'un second jeu ne les réclame pas.

## Documentation

- [Construire, vérifier, reproduire](docs/construire.md) : outils, versions, construction hors ligne, preuves.
- [De la ROM aux sources Haskell](docs/migration.md) : le chemin suivi, avec une routine et un asset réels ; ce qu'il faut refaire pour un autre jeu.
- [Le langage assembleur en Haskell](docs/haskell.md).
- Le jeu : [architecture](docs/architecture.md), [niveaux](docs/niveaux.md), [graphismes](docs/graphismes.md), [objets et ennemis](docs/objets.md), [musique et sons](docs/musique.md).
- [Limites et doutes](docs/limites.md).

## Premières modifications

- **La hauteur du saut.** `JumpArcTable` dans `super-mario-land/src/Game/Player/Jump.hs` : pixels montés à chaque image.
- **Une constante.** `super-mario-land/src/Game/Include/*.hs` : la ligne `equ NOM valeur`.
- **Une instruction.** Changer l'opérande, puis `.\build.cmd` ; si la routine grandit, `.\build.cmd build --free`.
- **Un niveau, une image, une musique.** Modifier le fichier dans `assets/` avec Tiled, un éditeur d'images ou un séquenceur, puis `.\build.cmd build --free`.

Après une modification, `.\build.cmd verify` échoue : c'est attendu, il ne reconnaît que l'original.

Le projet contient le programme et les ressources d'un jeu protégé par le droit d'auteur : il est destiné à l'étude privée et ne doit pas être publié.
