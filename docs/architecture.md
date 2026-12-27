# Architecture

## Le matériel visé

Cartouche MBC1 de 64 Kio, quatre banques de 16 Kio, pas de RAM de cartouche. La banque 0 reste toujours visible à `$0000` ; une des banques 1 à 3 est visible à `$4000`.

| Banque | Contenu |
|---|---|
| 0 | interruptions, boucle principale, états de jeu, joueur (contacts, blocs, tuyaux), objets et leurs données |
| 1 | niveaux et images des mondes 2 et 4, défilement automatique |
| 2 | niveaux du monde 1, images communes, écran titre, jeu bonus, minuterie |
| 3 | niveaux et images du monde 3, manette, dessin des objets, commandes et saut, démos, tout le son |

Un appel vers une autre banque s'écrit avec `bank_enter (bank Routine)` puis `bank_leave`. La banque du niveau joué doit être rétablie ensuite : le décodeur de décor et la liste d'ennemis lisent à travers elle.

## Une image du jeu

1. L'interruption VBlank (`super-mario-land/src/Game/System/Interrupts.hs`) fait tout ce qui écrit en mémoire vidéo : colonne de décor, bloc touché, vies, sprites, score, temps, tuile animée. Tout doit tenir dans la durée du VBlank ; c'est pourquoi le score attend quand une colonne est copiée.
2. L'interruption STAT règle le défilement sous la barre d'état. Au game over, elle affiche aussi le bandeau.
3. L'interruption du timer joue le son, 64 fois par seconde ; quand le temps presse, le timer accélère et la musique avec lui.
4. `MainLoop` lit la manette, traite la pause, décompte deux minuteries, puis appelle la routine de l'état courant (`hGameState`) par une table de sauts.

## Les états

`hGameState` vaut une des constantes `GS_*` de `super-mario-land/src/Game/Include/States.hs`. Changer d'état revient à écrire cette variable. Enchaînements principaux :

- **Partie** : `TITLE_SETUP` → `TITLE_MENU` → `GAME_START` → `RESTART_LEVEL` → `IN_LEVEL` (ou `VEHICLE` pour 2-3 et 4-3).
- **Vie perdue** : `DEATH_FIGURE` → `DEATH_FALL` → `RESTART_WAIT` → `RESTART_LEVEL`, ou `GAME_OVER`.
- **Fin de niveau** : `LEVEL_END_WAIT` → `TIME_BONUS` → `LEVEL_END_CHOICE` → jeu bonus, niveau suivant ou fin de monde.
- **Tuyau** : `PIPE_DOWN` → `PIPE_ENTER_ROOM` → jeu normal dans la salle → `PIPE_WALK_OUT` → `PIPE_RISE_OUT`.

## Mémoire vive

Toutes les variables sont nommées dans `super-mario-land/src/Game/Ram.hs`. Les grands ensembles :

| Adresse | Contenu |
|---|---|
| `$C000` | tampon des 40 sprites, copié par DMA |
| `$C0A0` | variables de partie |
| `$C200` | fiches de sprites : joueur, tirs, débris, objets sortant des blocs (16 octets chacune) |
| `$C800` | copie du décor consultée pour les blocs |
| `$D100` | dix objets (ennemis, plateformes, bonus) de 16 octets |
| `$DA00` | minuterie, points affichés, jeu bonus |
| `$DF00` | séquenceur et bruitages |
| `$FF80` | variables rapides et routine DMA |

Les adresses sont fixes : quelques routines effacent des plages entières ou supposent qu'un bloc ne franchit pas une page de 256 octets.

## Le joueur

`super-mario-land/src/Game/Player/` : `Buttons.hs` transforme la manette en intentions, `Momentum.hs` donne l'inertie, `Jump.hs` suit la table du saut, `Floor.hs`, `Walls.hs` et `HeadBump.hs` sondent le décor, `Contact.hs` règle les rencontres avec les objets. Le joueur ne dépasse pas X = 80 à l'écran : au-delà, c'est le décor qui défile. Le jeu ne revient jamais en arrière.
