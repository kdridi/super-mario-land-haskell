# Journal

## 2026-12-27 · Portage en Haskell (mission 18)

- Départ : projet RGBDS `games/super-mario-land`, GBLab `6f2c1f18fd8d` (77 fichiers `.asm`, 11 `.inc`).
- `history/migration/asm2hs.py` a écrit `src/Game/**.hs` en une passe : une instruction par expression, les commentaires en commentaires Haskell, une définition par routine (coupée aux labels globaux précédés d'une ligne vide), les constantes des fichiers `.inc` dans `Game/Include/`, les labels partagés dans `Game/Labels.hs`, les labels des données converties dans `Game/Assets.hs`. `docs2hs.py` a recopié la documentation en remplaçant les chemins.
- Écrits à la main : `src/SM83/` (le langage), `Main.hs`, `Game/Common.hs`, `Game/Include.hs`, `Game/Include/Charmap.hs` (les deux boucles `FOR` deviennent des `mapM_`), `Game/Macros.hs` (les trois macros deviennent des fonctions).
- Corrigés à la main après la migration : quatre commentaires qui nommaient les macros ou `sfx_*.asm`.
- Repris sans changement : `assets/`, `tools/` (sauf le chemin de `objects.inc` dans `preview.py`), `layout.link`, `reference.sha256`, `tests/formats.py`.
- Depuis ce commit, les `.hs` sont les sources. Ne pas rejouer la migration : elle écraserait les modifications.
