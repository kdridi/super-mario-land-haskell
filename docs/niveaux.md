# Niveaux

Un fichier `assets/levels/level_M_N.tmx` par niveau, plus l'écran titre et la salle de fin de monde. Hauteur fixe : 16 lignes. Largeur : un multiple de 20 colonnes, soit un écran.

Dans un niveau, les écrans 0 à 2 sont les salles souterraines ; la partie commence à l'écran 3, au pixel x = 480 de la carte.

## Calques

| Calque | Règles |
|---|---|
| `Background` | tuiles `$00` à `$FC`, sans symétrie. Enregistrer en CSV. |
| `Enemies` | un point par ennemi. Classe : un nom `OBJT_*` sans préfixe (`CHIBIBO`, `NOKOBON`…). x multiple de 4, y multiple de 8. `hard_only` : présent seulement une fois le jeu terminé (`true` ou `false` ; absent vaut `false`, toute autre valeur est refusée). |
| `Pipes` | un point sur la tuile gauche de l'entrée. `room_screen` : écran de la salle ; `return_screen`, `return_x`, `return_y` : retour. |
| `Blocks` | un point sur le bloc. Classe : `NONE`, `MULTI_COIN`, ou l'objet qui sort (`MUSHROOM_OUT`, `STAR_OUT`, `HEART_OUT`…). Un seul par colonne. |

Le point d'un ennemi marque le coin supérieur gauche de sa tuile du bas à gauche, à l'endroit où il est créé. Il est créé quand cet endroit se trouve 24 pixels après le bord droit de l'écran, donc hors de vue. Un ennemi qui bouge n'y reste donc pas longtemps.

Le convertisseur (`super-mario-land/src/Assets/Levels.hs`, sur le lecteur `formats/Formats/Tiled.hs`) trie les ennemis, vérifie les règles et désigne l'objet fautif en cas d'erreur : son numéro, sa classe et sa position dans la carte.

## Stockage

Chaque colonne est une suite de segments : un octet `ligne << 4 | longueur`, puis les tuiles, ou `$FD` et une tuile répétée. `$FE` finit la colonne. Les cases `$2C` (ciel) ne sont pas stockées. Deux écrans identiques d'une même banque sont stockés une seule fois.

`levels.toml` indique la banque de chaque niveau. Pour déplacer un niveau dans une autre banque, il faut aussi modifier les tables de `super-mario-land/src/Game/Level/Tables.hs` et le choix de banque de `super-mario-land/src/Game/Level/NextLevel.hs`.

## Limites du jeu

- Neuf objets actifs à la fois ; un dixième emplacement est réservé aux bonus. Au-delà, l'ennemi n'apparaît pas, sans message.
- Vingt sprites pour l'ensemble des objets, dix par ligne d'écran.
- Les points de reprise après une vie perdue sont à des écrans fixes (`super-mario-land/src/Game/Level/Restart.hs`).
- L'image des tuiles 49 à 111 et des sprites 160 à 220 dépend du monde.
