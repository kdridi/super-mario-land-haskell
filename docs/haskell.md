# Le langage assembleur en Haskell

## Lire un module

Chaque module du jeu (`src/Game/**.hs`) commence par la liste de ses sections, puis donne une définition par routine ou par table :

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

L'ordre dans la liste est l'ordre en mémoire : une routine qui « tombe » dans la suivante doit la précéder. L'adresse des sections vient de `layout.link`.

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
| `RunScript:` / `.fetch` | `label RunScript` / `label ".fetch"` |
| `db $04, $04` / `dw Song_Ruins` | `db [0x04, 0x04]` / `dw [Song_Ruins]` |
| `db "GAME OVER"` / `ld a, 'B'` | `db [str "GAME OVER"]` / `ld a (char 'B')` |
| `ds 3` / `ds 26, $00` | `ds 3` / `dsFill 26 0x00` |
| `A \| B`, `A ^ B`, `1 << 4` | `A .\|. B`, `A .^. B`, `1 .<<. 4` |
| `HIGH(x)`, `LOW(x)`, `BANK(x)` | `high x`, `low x`, `bank x` |
| `ASSERT @ == JumpTable` | `assert (here .==. JumpTable)` |
| `DEF OBJ_SLOTS EQU $0A` | `equ OBJ_SLOTS 0x0A` |
| `BANK_ENTER n` (macro) | `bank_enter n` (fonction de `Game/Macros.hs`) |

Les opérations arithmétiques et logiques s'écrivent toujours avec leurs deux opérandes (`and a a`). La condition « retenue » s'écrit `c`, comme le registre.

## Les noms

- Un nom qui commence par une majuscule (label ou constante) est déclaré une fois : `pattern RunScript = Sym "RunScript"`. Dans le module qui le définit s'il n'est utilisé que là ; dans `Game/Labels.hs` si d'autres modules l'utilisent ; dans `Game/Include/*.hs` pour les constantes ; dans `Game/Assets.hs` pour les labels des données produites par les convertisseurs.
- Un nom qui commence par une minuscule (variables `wScore`, `hObjY`, registres matériels `rROMB`) est une valeur ordinaire : `wScore = Sym "wScore"` dans `Game/Ram.hs`.
- Les labels locaux (`".fetch"`) sont des chaînes ; ils valent jusqu'au label global suivant.

Une faute de frappe dans un nom déclaré est une erreur de compilation Haskell. Un nom déclaré mais jamais défini, ou un label local inconnu, est une erreur de `rgbasm` ou `rgblink` ; chaque ligne de l'assembleur intermédiaire se termine par le fichier et la ligne Haskell d'où elle vient.

## Ce que sont les énoncés

`ld a [hl]` ajoute à la routine la valeur `Stmt … (Op (Instr LD [Reg8 RegA, Mem (Reg16 RegHL)]))`. Une routine est donc une liste de données (`statements routine :: [Stmt]`) qu'un programme Haskell peut parcourir, compter ou transformer avant l'impression ; `src/Main.hs` le fait pour écrire `sections.tsv`, et `SM83/Size.hs` pour calculer la taille de chaque instruction.

Trois extensions de GHC rendent l'écriture proche de l'assembleur : `OverloadedLists` (`[hl]` est un accès mémoire), `OverloadedStrings` (`".fetch"` est un nom de label), `PatternSynonyms` (noms en majuscules). `NoImplicitPrelude` laisse `and`, `or` et `init` au jeu.

## Limites du langage

- Il n'encode pas les instructions : il les écrit pour `rgbasm`. `SM83/Size.hs` connaît la forme et la taille de chaque instruction et refuse une combinaison d'opérandes qui n'existe pas, mais les octets viennent de RGBDS.
- Les expressions se limitent à ce que le jeu utilise : `+ - *`, `.|.`, `.^.`, `.<<.`, `.==.`, `high`, `low`, `bank`, `here`.
- Pas d'abstraction au-dessus de l'instruction, hormis les trois anciennes macros. Structures de contrôle, labels locaux vérifiés par Haskell, quasi-citations, outils d'assets en Haskell : pour la suite.
