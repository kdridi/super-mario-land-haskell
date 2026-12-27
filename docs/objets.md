# Objets et ennemis

Un objet est un ennemi, une plateforme, un tir ou un bonus. Son type est une constante `OBJT_*` (`super-mario-land/src/Game/Include/Objects.hs`). Tout son comportement tient dans des données, sous `super-mario-land/src/Game/Objects/Data/` :

| Table | Contenu |
|---|---|
| `ObjTypeTable` | bords et gravité (`EDGE_*`), taille en tuiles, points et résistance |
| `ObjEventTable` | ce que devient l'objet : écrasé, frappé par un bloc, au contact du joueur, touché par un tir, touché par l'étoile |
| `ObjScriptTable` | adresse de son script |
| `ObjSpriteTable` | image de chaque numéro `OBJF_*`, tourné à droite puis à gauche |

## Scripts

`super-mario-land/src/Game/Objects/ScriptVm.hs` lit une commande après l'autre :

- un octet sous `$E0` est un pas : `vertical << 4 | horizontal`, en pixels ; `SCR_STAY` ne bouge pas ;
- `SCR_REPEAT | n` répète le pas n fois, chacun durant `vitesse + 1` images ;
- `SCR_DIR` choisit la direction, `SCR_FRAME` l'image, `SCR_SPEED` la vitesse ;
- `SCR_SPAWN` crée un autre objet, `SCR_BECOME` transforme celui-ci, `SCR_RESTART` reprend au début.

La liste complète est dans `super-mario-land/src/Game/Include/Objects.hs`.

## Ajouter un type

Une constante, une ligne dans chacune des trois premières tables et un script. Les numéros sont sur sept bits dans les niveaux, le huitième étant `hard_only`. Les tables sont dans la banque 0, presque pleine : il faut construire avec `--free` et souvent raccourcir autre chose.

## Noms

Les noms viennent du manuel de 1989, rapprochés des objets par leur comportement, leurs points, leurs niveaux et leur dessin. Un même type change d'image selon le monde : `FLY` est dessiné en Kumo dans le monde 3, `GAO` en Nyololin dans le monde 4.
