# Journal

## 2026-12-28 · Fiabilisation après contre-expertise (mission 22b)

- `sml check-file` : contrôle de la ROM sur disque, sans construction. `verify` et `compare` jugeaient seulement l'image en mémoire.
- Cartes Tiled : un calque décalé et une valeur de `hard_only` autre que `true` ou `false` sont refusés, au lieu d'être ignorés.
- Documentation : construction hors ligne en trois temps. L'explication précédente de `cabal --offline` (« cinq bibliothèques ») était fausse.
- La ROM ne change pas. Les étiquettes `jalon-1-rom-exacte` et `jalon-2-reference` restent où elles étaient.

## 2026-12-27 · Chaîne tout en Haskell (mission 22)

- Départ : l'étiquette `haskell-m18-delivery` du portage précédent (commit `29dc0caf85a560a7a74dcf6b8efccfcca5c5cd40`), importée telle quelle par le premier commit de ce dépôt.
- Trois paquets Cabal : `hega-sm83`, `hega-gb`, `super-mario-land`. Les modules du jeu sont déplacés sans changement (quatre commentaires qui nommaient les anciens outils).
- Remplacés par du Haskell : l'impression pour RGBDS et `rgbasm` (`SM83.Encode`), `rgblink` et `layout.link` (`GameBoy.Link`, `Game/Layout.hs`), `rgbfix` (`GameBoy.Cartridge`, `Game/Cartridge.hs`), `build.py` (`app/Main.hs`, `build.cmd`), les convertisseurs Python (`Assets.*`, `Formats.*`), les essais Python (suites tasty).
- `assets/music/songs.toml` : ajout de `layout.note_lengths`. Aucun autre asset modifié.
- Supprimés : `tools/`, `tests/`, `build.py`, `SM83/Rgbds.hs`, `layout.link`, `docs2hs.py`. `asm2hs.py` reste ici comme document.
- Jalons : `jalon-1-rom-exacte`, puis `jalon-2-reference` (jeu d'instructions complet, corrections issues d'une relecture contradictoire, documentation).

## 2026-12-27 · Portage en Haskell (mission 18)

- Départ : projet RGBDS `games/super-mario-land`, GBLab `6f2c1f18fd8d` (77 fichiers `.asm`, 11 `.inc`).
- `history/migration/asm2hs.py` a écrit `src/Game/**.hs` en une passe : une instruction par expression, les commentaires en commentaires Haskell, une définition par routine (coupée aux labels globaux précédés d'une ligne vide), les constantes des fichiers `.inc` dans `Game/Include/`, les labels partagés dans `Game/Labels.hs`, les labels des données converties dans `Game/Assets.hs`. `docs2hs.py` a recopié la documentation en remplaçant les chemins.
- Écrits à la main : `src/SM83/` (le langage), `Main.hs`, `Game/Common.hs`, `Game/Include.hs`, `Game/Include/Charmap.hs` (les deux boucles `FOR` deviennent des `mapM_`), `Game/Macros.hs` (les trois macros deviennent des fonctions).
- Corrigés à la main après la migration : quatre commentaires qui nommaient les macros ou `sfx_*.asm`.
- Repris sans changement : `assets/`, `tools/` (sauf le chemin de `objects.inc` dans `preview.py`), `layout.link`, `reference.sha256`, `tests/formats.py`.
- Depuis ce portage, les `.hs` sont les sources. Ne pas rejouer la migration : elle écraserait les modifications.
