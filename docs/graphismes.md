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

`graphics.toml` donne le nombre de tuiles stockées. Le programme copie des longueurs fixes : agrandir une image demande aussi de changer la copie dans `src/Game/System/Vram.hs` ou `src/Game/Level/NextLevel.hs`.

L'assemblage des tuiles en personnages se trouve dans `src/Game/Sprites/Metasprites.hs` (joueur, Daisy, fusée) et `src/Game/Objects/Data/Sprites.hs` (ennemis). Les images des tilesets Tiled sont refaites à chaque construction : ne pas les modifier.

`python tools/preview.py` dessine dans `build/preview/` les niveaux avec leurs ennemis, les objets de chaque monde et les poses du joueur.
