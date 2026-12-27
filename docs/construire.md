# Construire, vérifier, reproduire

## Outils

| Outil | Version utilisée | Rôle |
|---|---|---|
| GHC | 9.6.7 (Windows x86-64) | le compilateur Haskell |
| cabal-install | 3.16.1.0 | télécharge et compile les bibliothèques, construit les trois paquets |

Rien d'autre : ni MSYS2, ni `make`, ni Python, ni RGBDS. Les deux outils sont des archives à décompresser (GHC : `downloads.haskell.org/ghc/9.6.7/`, fichier `ghc-9.6.7-x86_64-unknown-mingw32.tar.xz` ; cabal : `downloads.haskell.org/cabal/cabal-install-3.16.1.0/`, fichier `cabal-install-3.16.1.0-x86_64-windows.zip`, à contrôler avec le fichier `SHA256SUMS` voisin). Mettre leurs dossiers dans le `PATH`, ou les donner au lanceur :

```
set HEGA_GHC_BIN=C:\chemin\vers\ghc-9.6.7\bin
set HEGA_CABAL_BIN=C:\chemin\vers\cabal
```

Pour garder les bibliothèques téléchargées hors du profil utilisateur, la variable `CABAL_DIR` désigne le dossier de cabal.

## Bibliothèques

Prises sur Hackage, épinglées par `cabal.project` (`index-state`) et `cabal.project.freeze` (version exacte de chaque paquet, dépendances indirectes comprises) :

| Bibliothèque | Version | Usage |
|---|---|---|
| JuicyPixels | 3.3.10 | lire les PNG, écrire ceux des jeux de tuiles |
| xml | 1.3.14 | lire les cartes Tiled |
| toml-parser | 2.0.2.0 | lire les réglages des assets |
| binary | celle de GHC | lire les fichiers MIDI (le lecteur lui-même est dans `Formats/Smf.hs`, 130 lignes) |
| cryptohash-sha256 | 0.11.102.1 | l'empreinte de la ROM |
| optparse-applicative | 0.19.0.0 | la ligne de commande |
| tasty, tasty-hunit | 1.5.5, 0.10.2 | les essais |

zlib est compilé depuis ses sources incluses (`zlib +bundled-c-zlib`), avec le compilateur C livré dans GHC : aucune bibliothèque du système n'est requise.

## Première construction, puis hors ligne

```
cabal update
cabal build all --only-download
.\build.cmd
```

Les deux premières commandes demandent le réseau, une fois. Sur une machine neuve, rien ne se construit donc sans une première connexion, ou sans un dossier `CABAL_DIR` déjà rempli. Ensuite, trois temps à ne pas confondre :

| Temps | Commande | Réseau |
|---|---|---|
| 1. Compiler les bibliothèques | `cabal build all --only-dependencies` | pas nécessaire si les archives sont dans le cache, mais **cabal ne le garantit pas** : `--offline` est refusé ici |
| 2. Compiler le projet et ses essais | `cabal build all --offline`, `cabal test all --offline` | exclu par `--offline` |
| 3. Écrire la ROM | `sml.exe --root . build` (son chemin : `cabal list-bin sml --offline`) | ni cabal ni GHC : le programme lit `assets/` et écrit `build/` |

Avec cabal 3.16.1.0, `--offline` refuse **tout** le plan dès qu'une seule bibliothèque de Hackage reste à compiler, même si son archive est dans le cache (« refusing to download the package »). La fonction `rebuildTargets` de `cabal-install` ne regarde que la provenance du paquet, pas le cache. D'où le premier temps, sans l'option ; pour s'assurer qu'il n'utilise pas le réseau, le couper autrement (variables `HTTP_PROXY` et `HTTPS_PROXY` vers un port fermé, ou machine débranchée).

`.\build.cmd` ne fait que ce qu'il faut au programme `sml`, sans `--offline` : il compile ses bibliothèques et le projet, puis écrit la ROM. Il ne compile ni les essais ni leurs bibliothèques (`tasty`…) ; le premier temps reste donc nécessaire avant d'utiliser `--offline` sur tout le dépôt. Une construction complète depuis un clone neuf compile les bibliothèques puis les 114 modules du projet ; les suivantes ne recompilent que ce qui a changé.

## Commandes

Toutes passent par le programme `sml` (`super-mario-land/app/Main.hs`) ; `.\build.cmd ARGUMENTS` équivaut à `cabal run -v0 sml -- ARGUMENTS`, et sans argument à `build`.

| Commande | Effet | Code de sortie |
|---|---|---|
| `build [--out DOSSIER] [--free]` | écrit la ROM et ses quatre rapports | 1 si une erreur empêche de construire |
| `verify` | construit en mémoire, compare taille et SHA-256 à `reference.sha256` | 1 si différent |
| `compare FICHIER` | contrôle que FICHIER est la ROM d'origine (taille et SHA-256), puis compare chaque octet | 1 si FICHIER n'est pas la ROM d'origine, ou si un octet diffère |
| `check-file FICHIER` | contrôle un fichier **sur disque** : 65 536 octets et le SHA-256 de la ROM d'origine ; ne construit rien, n'écrit rien | 1 si le fichier est absent, illisible, d'une autre taille ou altéré |
| `where ADRESSE` | `03:6A12` ou `0xEA12` : section, label, fichier source, ligne | 1 si l'adresse est hors de l'image ou n'est couverte par aucune section |
| `tilesets [--check]` | écrit, ou contrôle, les images des jeux de tuiles pour Tiled | 1 si `--check` trouve une image périmée |

`--root DOSSIER`, avant la commande, désigne le dossier du projet quand on n'y est pas ; `build.cmd` le donne lui-même, et peut donc être lancé depuis n'importe quel dossier (un fichier donné à `compare` est alors cherché depuis le dossier courant).

**`verify` et `compare` ne jugent pas `build/game.gb`.** Ils reconstruisent en mémoire et jugent les sources : `verify`, ou `compare` avec la ROM d'origine, réussit même si le fichier de sortie est altéré ou a été écrit par `build --free`. Pour juger le fichier :

```
.\build.cmd check-file build\game.gb
```

`check-file` ne lit que ce fichier (chemin pris depuis le dossier courant) et n'a pas besoin du dossier du projet. Sa cible est écrite dans `Game/Cartridge.hs` (`referenceSize`, `referenceDigest`) ; aucune option ne la change, et un essai exige qu'elle soit égale à `reference.sha256`. Le lanceur `build.cmd` passe par cabal, qui recompile d'abord le programme `sml` si ses sources ont changé, sans toucher à la ROM ; pour l'éviter aussi, lancer `sml.exe` directement.

Quand `compare` trouve une différence, il donne la première hors sommes de contrôle, avec sa cause :

```
DIFFERENT: first at offset $0C910 (03:4910): built $01, witness $00
  cause:   the statement below gives other bytes than the released image
  section: Resume Cut Arc (module player/jump)
  label:   ApplyArc + 3
  source:  super-mario-land/src/Game/Player/Jump.hs:66
  and 1 byte(s) of the header checksums ($014D-$014F), which follow from the rest
```

## Ce qui garantit que la ROM vient des sources

- **Une seule entrée de fichiers.** Les convertisseurs lisent par `Assets.Input.readInput`, qui refuse tout chemin absolu ou sortant du projet et tient la liste de ce qui est lu : elle est écrite dans `build/game.inputs.txt` (46 fichiers, tous sous `assets/`). Le programme du jeu, lui, est compilé dans `sml`.
- **Aucune ROM n'est lue par `build` ni par `verify`.** `verify` ne connaît que l'empreinte. Seuls `compare` et `check-file` ouvrent une ROM, celle qu'on leur donne : `compare` pour la confronter à l'image construite en mémoire, `check-file` pour n'en calculer que la taille et l'empreinte. Ni l'un ni l'autre n'écrit de fichier.
- **Aucune retouche après l'assemblage.** L'image sort de `GameBoy.Link.link` ; `GameBoy.Cartridge.writeHeader` y écrit le logo, le titre, le type et les sommes de contrôle, à partir des valeurs de `Game/Cartridge.hs`, et refuse une image où le programme aurait déjà écrit à cet endroit.
- **Deux calculs de taille.** `SM83.Size` recalcule à part la taille de chaque instruction ; la construction s'arrête si elle diffère de celle de l'encodeur.

## Ce que contient la ROM

| Origine | Octets |
|---|---|
| 9 357 instructions écrites dans les modules Haskell | 16 367 |
| données écrites dans les modules Haskell (`db`, `dw`, `ds`), dont 883 octets sans usage connu (`Game/UnusedBytes.hs`) | 7 672 |
| données converties depuis `assets/` (images, niveaux, musiques) | 41 116 |
| hors de toute section : valeur de remplissage `$00` | 381 |
| **Total** | **65 536** |

L'en-tête de cartouche (`$0104`–`$014F`, 76 octets) est compté dans les données des modules : la section `Header` le réserve, `GameBoy.Cartridge` le remplit.

## Essais

`cabal test all` lance trois suites :

- `hega-sm83-test` : les 500 instructions du SM83 contre une table écrite à part de l'encodeur (`test/Opcodes.hs`, qui part de l'octet et décode comme le processeur), les formes d'écriture équivalentes, les valeurs aux limites, les combinaisons refusées.
- `hega-gb-test` : placement, labels, banques, trous, RAM, en-tête et sommes de contrôle, rapports, et trente-deux programmes ou dispositions fautifs qui doivent être refusés avec le bon message.
- `sml-test` : lecteurs PNG, Tiled et MIDI (cas valides et fichiers abîmés), tous les assets du jeu, règles des convertisseurs, ROM égale à la référence, deux constructions égales, un pixel modifié qui ne change que les octets de son image, décalages de calque et `hard_only` invalides refusés, la ligne de commande avec ses codes de sortie, et `check-file` sur des fichiers absents, tronqués, allongés ou altérés.

**La table des instructions a elle-même un témoin extérieur.** Avec la variable `HEGA_DUMP_OPCODES=DOSSIER`, le programme d'essai `hega-sm83-test` écrit `opcodes.asm` (les 500 instructions en syntaxe RGBDS) et `opcodes.hex` (les octets attendus). Assemblé par RGBDS 1.0.4 (`rgbasm`, puis `rgblink -x`), le premier donne exactement les octets du second : 0 différence sur 500. Ce contrôle a été fait à la main ; il n'appartient ni à la construction ni aux essais, qui n'ont pas besoin de RGBDS.

## Reproduire les preuves

Les résultats mesurés pour la révision de référence sont dans l'archive de contre-expertise, pas dans le dépôt. Pour les refaire :

1. **Clone propre, isolé.** Cloner dans un dossier vide ; réduire le `PATH` à Windows, GHC et cabal ; donner à cabal un dossier (`CABAL_DIR`) qui ne contient que les archives téléchargées ; couper le réseau (`HTTP_PROXY` et `HTTPS_PROXY` vers un port fermé). Puis `cabal build all --only-dependencies`, `cabal build all --offline`, `cabal test all --offline`, `.\build.cmd`, `.\build.cmd verify`, `.\build.cmd check-file build\game.gb`. `git status` doit rester vide : tout ce qui est produit va dans `build/` et `dist-newstyle/`, ignorés.
2. **Reproductibilité.** Supprimer `build/` et `dist-newstyle/`, reconstruire, comparer les cinq fichiers de `build/` : ils doivent être identiques.
3. **Comparaison au témoin.** `.\build.cmd compare CHEMIN` avec une copie locale de la ROM d'origine ; `.\build.cmd check-file build\game.gb` pour le fichier écrit.
4. **Mutations.** Sur une copie, changer un seul élément, prédire les octets touchés, reconstruire, constater que `verify` échoue, annuler (`git checkout`), constater que `verify` réussit. Les quatre essais faits : un opérande (`ld d 0x00` → `ld d 0x01` dans `ApplyArc`), un pixel de `title.png`, la position d'un ennemi de `level_1_1.tmx`, la première note de `02_life_lost.mid`.

## La révision de référence

L'étiquette Git **`jalon-2-reference`** désigne la révision qui sert de départ aux abstractions futures : ROM exacte, jeu d'instructions complet, essais, documentation. `jalon-1-rom-exacte` désigne la première révision où la chaîne Haskell seule donne la ROM exacte. Le premier commit du dépôt est l'import, sans changement, du portage précédent (assembleur écrit par Haskell, assemblé par RGBDS, assets convertis par Python) ; `git diff` entre ce commit et une étiquette montre tout ce qui a été fait ici.
