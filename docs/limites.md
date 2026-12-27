# Limites et doutes

## Ce que le projet ne sait pas

- **Octets sans usage.** `src/Game/UnusedBytes.hs` garde les octets auxquels rien ne se réfère. Leur origine est inconnue. Ils ne servent qu'à reproduire l'image d'origine ; `--free` les retire.
- **Noms.** Les noms des routines, variables et fichiers sont les nôtres. Rien ne dit ceux des auteurs. Les noms d'ennemis viennent du manuel, par rapprochement.
- **Intentions.** Quand un commentaire dit « purpose unknown », le mécanisme est compris, pas sa raison.

## Bizarreries de l'original, conservées

- Plusieurs motifs et listes musicales n'ont pas de marque de fin ; le canal lit la suite jusqu'à l'arrêt du morceau.
- À la fin du jeu, un appel au son suppose la banque 3 déjà visible ; c'est vrai dans l'enchaînement normal seulement.
- Une branche du vibrato ne peut pas être atteinte, et quelques routines ne sont jamais appelées.
- Certaines cases de mémoire sont écrites et jamais lues.

## Ce qui a été vérifié, et jusqu'où

- **Déplacement.** Une version dont presque toutes les parties ont changé d'adresse donne les mêmes images que l'original dans les trois démos, un parcours de chaque niveau, les fins de niveau et de monde, le jeu bonus, la fin du jeu et le game over. L'entrée dans les tuyaux n'est pas couverte par cet essai.
- **Placement des ennemis.** Les 463 ennemis rencontrés dans les douze niveaux apparaissent à la position de la carte, à 4 pixels près. Les fins de 2-3 et 4-3 n'ont pas été atteintes par l'essai (13 et 5 ennemis non vus), et les ennemis `hard_only` n'ont pas été mesurés.
- **Émulateur.** Les essais utilisent PyBoy, pas une vraie Game Boy. Le son est vérifié par l'état du pilote, pas à l'oreille.
- **Éditeurs.** Les fichiers ont été réécrits par nos propres programmes sous d'autres formes valides, mais pas encore enregistrés par Tiled, un éditeur d'images ou un séquenceur réels.
