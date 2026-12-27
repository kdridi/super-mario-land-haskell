{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Objects.Overlap where

import Game.Common

source :: Source
source = sourceFile "objects/overlap"
    [ section "Overlap" ROM0
        [ overlap
        ]
    ]

-- SECTION "Overlap"

-- Does the box hBoxTop, hBoxBottom, hBoxLeft, hBoxRight touch an object? The object extends to the right of its X, and
-- upwards from the row of tiles that starts at its Y.
-- In:    HL = object slot, C = its OBJ_SIZE
-- Out:   A = 1 they touch: HL = slot + OBJ_X and B = right edge of the object + 1, which PlayerContact uses
--        A = 0 they do not: HL = slot + OBJ_Y or OBJ_X
overlap :: Asm ()
overlap = do
    label Overlap
    inc l
    inc l
    ld a [hl]                           -- OBJ_Y
    add a 0x08
    ld b a
    ldh a [hBoxTop]
    sub a b                             -- the box is below the object
    jr nc ".no"
    ld a c                              -- height in tiles
    and a 0x0F
    ld b a
    ld a [hl]
    label ".height"
    dec b                               -- A = top row of the object
    jr z ".bottom"
    sub a 0x08
    jr ".height"
    label ".bottom"
    ld b a
    ldh a [hBoxBottom]
    sub a b
    jr c ".no"                          -- above it
    inc l
    ldh a [hBoxRight]
    ld b [hl]                           -- OBJ_X
    sub a b
    jr c ".no"                          -- left of it
    ld a c                              -- width in tiles
    and a 0x70
    swap a
    ld b a
    ld a [hl]
    label ".width"
    add a 0x08
    dec b
    jr nz ".width"
    ld b a
    ldh a [hBoxLeft]
    sub a b
    jr nc ".no"                         -- right of it
    ld a 0x01
    ret
    label ".no"
    xor a a
    ret
