# Limites et doutes

## Ce que le projet ne sait pas

- **Octets sans usage.** `super-mario-land/src/Game/UnusedBytes.hs` garde, en neuf sections, les 883 octets auxquels rien ne se réfère. Leur origine est inconnue : données opaques, conservées telles quelles. Ils ne servent qu'à reproduire l'image d'origine ; `--free` les retire.
- **Zones hors section.** 381 octets de la ROM ne sont produits par aucun énoncé : ils valent `$00`, la valeur de remplissage. `build/game.map` les liste (`no section: fill value`).
- **Adresses historiques.** Dans `Game/Layout.hs`, les adresses marquées `Historic` ne sont imposées par rien d'autre que l'image d'origine (un trou, ou des octets sans usage, précède) ; celles marquées `Fixed` le sont par le matériel.
- **Noms.** Les noms des routines, variables et fichiers sont les nôtres. Rien ne dit ceux des auteurs. Les noms d'ennemis viennent du manuel, par rapprochement.
- **Intentions.** Quand un commentaire dit « purpose unknown », le mécanisme est compris, pas sa raison.

## Bizarreries de l'original, conservées

- Plusieurs motifs et listes musicales n'ont pas de marque de fin ; le canal lit la suite jusqu'à l'arrêt du morceau.
- À la fin du jeu, un appel au son suppose la banque 3 déjà visible ; c'est vrai dans l'enchaînement normal seulement.
- Une branche du vibrato ne peut pas être atteinte, et quelques routines ne sont jamais appelées.
- Certaines cases de mémoire sont écrites et jamais lues.

## Ce qui a été vérifié, et jusqu'où

- **Identité de la ROM.** Taille, SHA-256 et comparaison octet par octet avec une copie de la ROM d'origine. C'est la seule preuve que la chaîne Haskell fait ce que faisait l'ancienne ; elle ne dit rien d'une ROM modifiée.
- **Jeu modifié (`--free`).** Sans modification des sources, la ROM de la disposition libre est identique, octet pour octet, à celle que donnait l'ancienne chaîne avec la même option (SHA-256 `e3c543363e17fa0c80f63470673665cecd947b1642be3b52be621d63daedb5f0`, comparaison faite une fois, à la main). Elle n'a pas été rejouée dans un émulateur ici : les essais de jeu ci-dessous datent de l'ancienne chaîne, sur cette même ROM.
- **Convertisseurs.** Ils redonnent, pour les assets du dépôt, exactement les octets de l'ancienne chaîne. Pour d'autres entrées, ils ont été relus contre les anciens outils, pas comparés par essais systématiques ; quelques comportements diffèrent volontairement (voir plus bas).
- **Encodeur.** Les 500 instructions du SM83 sont contrôlées contre une table écrite à part, elle-même confirmée une fois par RGBDS 1.0.4. Le jeu n'en utilise qu'une partie.
- **Construction hors ligne.** cabal 3.16.1.0 refuse `--offline` tant qu'une bibliothèque reste à compiler (voir [construire.md](construire.md)). La compilation du projet et l'écriture de la ROM se font avec `--offline` ou sans cabal ; pour la compilation des bibliothèques, l'absence de réseau n'est montrée que par un essai avec un proxy fermé.
- **Contrôle du fichier (`check-file`).** Il protège contre une erreur (fichier altéré, `--free`, mauvaise copie), pas contre quelqu'un qui modifie le dépôt : sa cible est dans le dépôt, comme `reference.sha256`. Le seul ancrage extérieur est l'empreinte gardée ailleurs, à confronter avec `Get-FileHash`.

- **Déplacement (ancienne chaîne).** Une version dont presque toutes les parties ont changé d'adresse donne les mêmes images que l'original dans les trois démos, un parcours de chaque niveau, les fins de niveau et de monde, le jeu bonus, la fin du jeu et le game over. L'entrée dans les tuyaux n'est pas couverte par cet essai.
- **Placement des ennemis (ancienne chaîne).** Les 463 ennemis rencontrés dans les douze niveaux apparaissent à la position de la carte, à 4 pixels près. Les fins de 2-3 et 4-3 n'ont pas été atteintes par l'essai (13 et 5 ennemis non vus), et les ennemis `hard_only` n'ont pas été mesurés.
- **Émulateur.** Ces essais utilisaient PyBoy, pas une vraie Game Boy. Le son est vérifié par l'état du pilote, pas à l'oreille.
- **Éditeurs.** Les fichiers ont été réécrits par nos propres programmes sous d'autres formes valides, mais pas encore enregistrés par Tiled, un éditeur d'images ou un séquenceur réels.

## Différences voulues avec les anciens outils

Sans effet sur les assets du dépôt ; elles comptent pour qui les modifie.

- Les morceaux que `layout.order` ne cite pas suivent par ordre alphabétique (avant : dans l'ordre du fichier TOML, que le lecteur TOML ne conserve pas). De même, l'ordre des tables de durées est écrit dans `layout.note_lengths`.
- Refusés au lieu d'être ignorés : un calque d'objets dont le nom n'est pas `Enemies`, `Pipes` ou `Blocks` ; deux calques de même nom ; un second calque de tuiles ; un calque de groupe ; un calque décalé (`offsetx` ou `offsety` autre que zéro) ; une propriété `hard_only` d'un ennemi qui ne vaut ni `true` ni `false` ; des objets dans une carte qui n'est pas un niveau ; une entrée de `screen_order` qui ne désigne pas un écran d'une carte de la banque ; un marqueur `pattern` mal écrit ; un marqueur `loop` après le dernier motif ; une table de plus de 16 durées ; un instrument d'onde hors de la piste `wave`, ou l'inverse ; un PNG gris ou en couleurs vraies avec une couleur transparente désignée (chunk `tRNS`).
- Les coordonnées d'objets en notation à exposant (`6.72e2`) ne sont pas lues ; Tiled n'en écrit pas.
- Un pixel gris avec canal alpha presque transparent vaut la couleur 0 (avant : classé selon son gris).

## Limites de l'outillage

- Les lieux des énoncés de `hega-gb/examples/hello` sont donnés sans le préfixe du paquet (`examples/hello/Main.hs`) : GHC nomme `main` l'unité d'un exécutable.
- Les labels locaux gardent leur portée d'une section à la suivante dans un même module, comme dans RGBDS : `.loop` en tête d'une section appartient au dernier label global de la section précédente.
- Cartes Tiled : sont encore ignorés sans message un calque d'images, un calque caché ou transparent, la parallaxe, la rotation et la taille d'un objet, un modèle d'objet (`template`) quand l'objet garde sa classe, une propriété facultative au nom mal écrit (`hard_onli`), et `hard_only` sur un objet qui n'est pas un ennemi.
- Les essais de `sml-test` partagent un dossier temporaire par processus : ne pas les lancer avec l'option `-j` de tasty (sans elle, ils passent l'un après l'autre).
- Les réglages TOML : une clé inconnue est ignorée ; une clé manquante est signalée sans numéro de ligne.
- Aucun bac à sable du système n'a servi aux preuves d'isolement : elles reposent sur un `PATH` réduit, des leurres pour les anciens outils, le réseau coupé et la liste des fichiers lus.
