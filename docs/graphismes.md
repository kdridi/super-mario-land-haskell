# Graphismes

Images PNG à quatre teintes : blanc, gris clair `#AAAAAA`, gris foncé `#555555`, noir. Elles donnent les numéros de couleur 0 à 3 ; la palette du jeu décide de la teinte affichée. Pour les sprites, la couleur 0 (blanc) est transparente.

Tout format PNG non entrelacé convient : indexé, gris, RVB, avec ou sans alpha. Un pixel transparent devient la couleur 0. Une autre couleur arrête la construction avec sa position.

| Fichier | Rôle |
|---|---|
| `common.png` | 256 tuiles de sprites ; les 128 dernières servent aussi au décor |
| `background.png` | tuiles de décor 0 à 127 du monde 1, avec les lettres |
| `worldN_background.png` | remplace les tuiles de décor `$31` à `$6F` dans le monde N |
| `worldN_sprites.png` | remplace les sprites `$A0` à `$DC` dans le monde N |
| `title.png`, `title_menu.png` | écran titre |

`graphics.toml` donne le nombre de tuiles stockées. Le programme copie des longueurs fixes : agrandir une image demande aussi de changer la copie dans `super-mario-land/src/Game/System/Vram.hs` ou `super-mario-land/src/Game/Level/NextLevel.hs`.

L'assemblage des tuiles en personnages se trouve dans `super-mario-land/src/Game/Sprites/Metasprites.hs` (joueur, Daisy, fusée) et `super-mario-land/src/Game/Objects/Data/Sprites.hs` (ennemis). Les images des tilesets que Tiled affiche (`assets/levels/tilesets/*.png`) sont composées à partir de ces images par `.\build.cmd tilesets` : ne pas les modifier à la main, et relancer cette commande après avoir changé une image. La construction de la ROM ne les lit pas.

## Conversion

`super-mario-land/formats/Formats/Png.hs` lit le PNG (indexé, gris ou couleurs, avec ou sans transparence), `Formats/Tiles.hs` ramène chaque pixel à l'une des quatre teintes et découpe en tuiles de 8 × 8, `src/Assets/Graphics.hs` en fait une section `Graphics <nom>` avec le label `Gfx_<nom>`. Un pixel qui n'est proche d'aucune des quatre teintes, une image dont la taille n'est pas multiple de 8, moins de tuiles que le programme n'en copie, ou un dessin après la dernière tuile stockée arrêtent la construction en nommant le fichier.

Les aperçus de niveaux et d'objets de l'ancien projet (`preview.py`) ne sont pas repris.
