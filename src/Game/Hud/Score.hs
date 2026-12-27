{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Hud.Score where

import Game.Common

source :: Source
source = sourceFile "hud/score"
    [ section "Add Score" ROM0
        [ addScore
        ]
    , section "Show Score" ROM0
        [ showScore
        , printBCD6
        ]
    ]

-- SECTION "Add Score"

-- Add DE points (BCD: $0100 = 100 points) to the score, up to 999999. Does nothing during a demo.
-- Clobbers A, HL.
addScore :: Asm ()
addScore = do
    label AddScore
    ldh a [hAttract]
    and a a
    ret nz
    ld a e
    ld hl wScore
    add a [hl]
    daa
    ld [hli] a
    ld a d
    adc a [hl]
    daa
    ld [hli] a
    ld a 0x00
    adc a [hl]
    daa
    ld [hl] a
    ld a 0x01                           -- does not touch the carry of the last DAA
    ldh [hScoreDirty] a
    ret nc
    ld a 0x99                           -- overflow
    ld [hld] a
    ld [hld] a
    ld [hl] a
    ret

-- SECTION "Show Score"

-- Draw the score in the status bar when it has changed, unless this VBlank has already drawn the coins or copied a
-- level column: there would not be enough time left.
-- VBlank only. Clobbers everything.
showScore :: Asm ()
showScore = do
    label ShowScore
    ldh a [hScoreDirty]
    and a a
    ret z
    ld a [wCoinDrawn]
    and a a
    ret nz
    ldh a [hColumnState]
    cp a COLUMN_COPIED
    ret z
    ld de (wScore + 2)                  -- most significant byte
    ld hl (vBGMap0 + 32 * 1 + 0)

-- Print a 3-byte BCD number as six digits, leading zeros blank, the last digit always shown.
-- In: DE = most significant byte (the others are below it in memory), HL = tile-map cell. Out: HL + 6. Keeps D.
-- hScoreDirty is borrowed as "a digit was printed" and ends at 0, which also marks the score as drawn.
printBCD6 :: Asm ()
printBCD6 = do
    label PrintBCD6
    xor a a
    ldh [hScoreDirty] a
    ld c 0x03
    label ".byte"
    ld a [de]
    ld b a
    swap a
    and a 0x0F
    jr nz ".highNonZero"
    ldh a [hScoreDirty]
    and a a
    ld a 0x00
    jr nz ".putHigh"
    ld a TILE_BLANK                     -- leading zero
    label ".putHigh"
    ld [hli] a
    ld a b
    and a 0x0F
    jr nz ".lowNonZero"
    ldh a [hScoreDirty]
    and a a
    ld a 0x00
    jr nz ".putLow"
    ld a 0x01                           -- last digit?
    cp a c
    ld a 0x00
    jr z ".putLow"
    ld a TILE_BLANK
    label ".putLow"
    ld [hli] a
    dec e
    dec c
    jr nz ".byte"
    xor a a
    ldh [hScoreDirty] a
    ret
    label ".highNonZero"
    push af
    ld a 0x01
    ldh [hScoreDirty] a
    pop af
    jr ".putHigh"
    label ".lowNonZero"
    push af
    ld a 0x01
    ldh [hScoreDirty] a
    pop af
    jr ".putLow"
