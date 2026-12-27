# Le langage assembleur en Haskell

## Lire un module

Chaque module du jeu (`super-mario-land/src/Game/**.hs`) commence par la liste de ses sections, puis donne une définition par routine ou par table :

```haskell
source :: Source
source = sourceFile "player/jump"
    [ section "Jump Arc Table" ROM0
        [ jumpArcTable
        ]
    , section "Resume Cut Arc" ROMX
        [ resumeCutArc
        , applyArc
        ]
    ]
```

L'ordre dans la liste est l'ordre en mémoire : une routine qui « tombe » dans la suivante doit la précéder. La place des sections dans la cartouche vient de `Game/Layout.hs`.

Une routine est un bloc `do` dont chaque ligne est un énoncé :

| Assembleur | Haskell |
|---|---|
| `ld a, [hl]` | `ld a [hl]` |
| `ld a, [hl+]` | `ld a [hli]` |
| `ldh [hObjY], a` | `ldh [hObjY] a` |
| `and a, $F8` | `and a 0xF8` |
| `cp a, OBJ_SLOTS * OBJ_SLOT_SIZE` | `cp a (OBJ_SLOTS * OBJ_SLOT_SIZE)` |
| `jr nz, .decode` | `jr nz ".decode"` |
| `jp PlayerButtons.edges` | `jp "PlayerButtons.edges"` |
| `call RunScript` / `ret z` / `jp hl` | `call RunScript` / `ret z` / `jp hl` |
| `ld hl, sp + 4` | `ld hl (sp + 4)` |
| `RunScript:` / `.fetch` | `label RunScript` / `label ".fetch"` |
| `db $04, $04` / `dw Song_Ruins` | `db [0x04, 0x04]` / `dw [Song_Ruins]` |
| `db "GAME OVER"` / `ld a, 'B'` | `db [str "GAME OVER"]` / `ld a (char 'B')` |
| `ds 3` / `ds 26, $00` | `ds 3` / `dsFill 26 0x00` |
| `db` / `dw` sans valeur (réserver 1 ou 2 octets) | `db []` / `dw []` |
| `A \| B`, `A ^ B`, `1 << 4` | `A .\|. B`, `A .^. B`, `1 .<<. 4` |
| `HIGH(x)`, `LOW(x)`, `BANK(x)` | `high x`, `low x`, `bank x` |
| `ASSERT @ == JumpTable` | `assert (here .==. JumpTable)`, ou `assertMsg condition "raison"` |
| `DEF OBJ_SLOTS EQU $0A` | `equ OBJ_SLOTS 0x0A` |
| `BANK_ENTER n` (macro) | `bank_enter n` (fonction de `Game/Macros.hs`) |

Les opérations arithmétiques et logiques s'écrivent avec leurs deux opérandes (`and a a`). La condition « retenue » s'écrit `c`, comme le registre. `ldh` n'est jamais choisi à la place de `ld` : on écrit celui qu'on veut.

## Les noms

- Un nom qui commence par une majuscule (label ou constante) est déclaré une fois : `pattern RunScript = Sym "RunScript"`. Dans le module qui le définit s'il n'est utilisé que là ; dans `Game/Labels.hs` si d'autres modules l'utilisent ; dans `Game/Include/*.hs` pour les constantes ; dans `Game/Assets.hs` pour les labels des données converties depuis `assets/`.
- Un nom qui commence par une minuscule (variables `wScore`, `hObjY`, registres matériels `rROMB`) est une valeur ordinaire : `wScore = Sym "wScore"` dans `Game/Ram.hs`.
- Les labels locaux (`".fetch"`) sont des chaînes ; ils valent jusqu'au label global suivant du même module.
- Les constantes de `Game/Include/` sont lues dans l'ordre : une constante peut utiliser celles qui la précèdent, pas un label.

Une faute de frappe dans un nom déclaré est une erreur de compilation Haskell. Un nom déclaré mais jamais défini, un label local inconnu, un label défini deux fois sont des erreurs de l'éditeur de liens, données avec le fichier et la ligne Haskell de l'énoncé.

## Ce que sont les énoncés

`ld a [hl]` ajoute à la routine la valeur `Stmt lieu appelants (Op (Instr LD [Reg8 RegA, Mem (Reg16 RegHL)]))`, où `lieu` est le fichier et la ligne où elle est écrite (pris de la pile d'appels de GHC, sans rien écrire). Une routine est donc une liste de données (`statements routine :: [Stmt]`) qu'un programme Haskell peut parcourir, compter ou transformer avant l'assemblage. C'est la **frontière** du projet : tout ce qui est en amont (désassembler une ROM, convertir un projet RGBDS) doit seulement produire ces valeurs, ou le texte Haskell qui les produit ; tout ce qui est en aval ne connaît qu'elles.

```
SM83.Types      Operand, Instr, Item, Stmt, Section, Source, Include      les données
SM83.Asm        ld, jr, label, db, equ, section, sourceFile…              le vocabulaire qui les écrit
SM83.Expr       eval, qualify, encodeText                                 la valeur d'une expression
SM83.Encode     encode : Instr → octets fixes et emplacements à remplir   toutes les instructions SM83
SM83.Size       instrSize                                                 la taille, calculée à part (contrôle)
GameBoy.Link    link : Program → image, sections, symboles, énoncés       ou la liste des erreurs
GameBoy.Cartridge  writeHeader                                            logo, titre, sommes de contrôle
GameBoy.Report  symbolFile, mapFile, addressTable, findAddress            de l'adresse à la source
```

Trois extensions de GHC rendent l'écriture proche de l'assembleur : `OverloadedLists` (`[hl]` est un accès mémoire), `OverloadedStrings` (`".fetch"` est un nom de label), `PatternSynonyms` (noms en majuscules). `NoImplicitPrelude` laisse `and`, `or` et `init` au jeu.

## L'assemblage

`GameBoy.Link.link` travaille en trois passes :

1. **Constantes et tailles.** Les constantes sont évaluées dans l'ordre. Chaque instruction est encodée en morceaux : octets fixes, et emplacements (octet, mot, saut relatif, adresse de page haute) dont la valeur viendra plus tard. La taille d'une instruction ne dépend jamais d'une valeur, donc toutes les tailles sont connues ici.
2. **Placement.** Pour chaque banque, `Game/Layout.hs` donne la liste des sections dans l'ordre des adresses. Une section commence où finit la précédente, sauf adresse imposée (`Org`).
3. **Symboles et octets.** Les labels reçoivent leur adresse, les expressions sont évaluées, les emplacements remplis et contrôlés.

Toutes les erreurs trouvées sont rendues ensemble, chacune avec son lieu. Sont refusés, entre autres : une combinaison d'opérandes qui n'est pas une instruction ; une valeur hors de l'octet (−128 à 255) ou du mot (−32768 à 65535) ; un `jr` à plus de −128/+127 octets ; un `ldh` hors de `$FF00`–`$FFFF` ; un nom inconnu ou défini deux fois ; une assertion fausse ; une banque pleine ; une section qui dépasse l'adresse imposée à la suivante ; une section sans place, placée deux fois ou placée dans une région qui n'est pas la sienne ; des sections de RAM qui se chevauchent ou sortent de leur région ; des octets de programme à la place de l'en-tête.

## Limites du langage

- Les expressions se limitent à ce que le jeu utilise : `+ - *`, `.|.`, `.^.`, `.<<.`, `.==.`, `.!=.`, `high`, `low`, `bank`, `here`. Pas de division, de `&`, de décalage à droite.
- Une seule cible : cartouche à banques de 16 Kio (ROM seule ou MBC1 simple). Pas de RAM de cartouche à banques, pas de sections « flottantes » : chaque section de ROM est nommée dans la disposition.
- Pas d'abstraction au-dessus de l'instruction, hormis les trois anciennes macros. Structures de contrôle, labels locaux vérifiés par Haskell, types pour les registres : pour la suite, à partir de la révision de référence (voir [construire.md](construire.md)).
