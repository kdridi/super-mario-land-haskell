{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Death where

import Game.Common

-- Names used only in this module
pattern DEATH_FALL_END = Sym "DEATH_FALL_END"
pattern DeathFallSteps = Sym "DeathFallSteps"

source :: Source
source = sourceFileWith "player/death" constants
    [ section "Death Figure" ROM0
        [ deathFigure
        , deathFall
        , deathFallSteps
        ]
    ]

constants :: Asm ()
constants = do
    equ DEATH_FALL_END 0x7F             -- end marker of DeathFallSteps

-- SECTION "Death Figure"

-- The death of the player: game states GS_DEATH_FIGURE and GS_DEATH_FALL.

-- Game state GS_DEATH_FIGURE: replaces the player by the death figure, 16 x 16 px in sprite entries 3-6 (two tiles and
-- their mirror image, in the order top left, bottom left, top right, bottom right), then goes on to GS_DEATH_FALL.
deathFigure :: Asm ()
deathFigure = do
    label DeathFigure
    ld hl (wOAMBuffer + 4 * 3)
    ld a [wDeathY]                      -- C = Y of the lower row, D = Y of the upper row
    ld c a
    sub a 0x08
    ld d a
    ld [hl] a
    inc l
    ld a [wPlayerX]                     -- B = X of the current column
    add a (-8)
    ld b a
    ld [hli] a
    ld [hl] TILE_DEATH_TOP
    inc l
    ld [hl] 0x00
    inc l
    ld [hl] c
    inc l
    ld [hl] b
    inc l
    ld [hl] TILE_DEATH_BOTTOM
    inc l
    ld [hl] 0x00
    inc l
    ld [hl] d
    inc l
    ld a b
    add a 0x08
    ld b a
    ld [hli] a
    ld [hl] TILE_DEATH_TOP
    inc l
    ld [hl] OAMF_XFLIP
    inc l
    ld [hl] c
    inc l
    ld [hl] b
    inc l
    ld [hl] TILE_DEATH_BOTTOM
    inc l
    ld [hl] OAMF_XFLIP
    ld a GS_DEATH_FALL
    ldh [hGameState] a
    xor a a
    ld [wDeathFallIndex] a
    ldh [hPower] a
    ldh [hPipeRoomScreen] a             -- no pipe trip in preparation
    call ClearSprites                   -- entries 3-6 are kept
    ret

-- Game state GS_DEATH_FALL: the figure hops up and falls off the screen. Then the time-up message if the clock ran
-- out, otherwise the restart (GS_RESTART_WAIT).
deathFall :: Asm ()
deathFall = do
    label DeathFall
    ld a [wDeathFallIndex]
    ld e a
    inc a
    ld [wDeathFallIndex] a
    ld d 0x00
    ld hl DeathFallSteps
    add hl de
    ld b [hl]
    ld a b
    cp a DEATH_FALL_END
    jr nz ".move"
    ld a [wDeathFallIndex]
    dec a                               -- stay on the marker
    ld [wDeathFallIndex] a
    ld b 0x02
    label ".move"
    ld hl (wOAMBuffer + 4 * 3)
    ld de 4
    ld c 0x04
    label ".sprite"
    ld a b
    add a [hl]
    ld [hl] a
    add hl de
    dec c
    jr nz ".sprite"
    cp a 0xB4                           -- A = Y of the last sprite: off the screen?
    ret c
    label ".end"
    ld a [wHurry]
    cp a HURRY_LIFE_TAKEN
    jr nz ".retry"
    ld a GS_TIME_UP
    jr ".setState"
    label ".retry"
    ld a 0x90                           -- 144 frames before the restart
    ldh [hTimer] a
    ld a GS_RESTART_WAIT
    label ".setState"
    ldh [hGameState] a
    ret

-- Vertical step of the death figure, frame by frame. DEATH_FALL_END: from here on, 2 px down per frame.
deathFallSteps :: Asm ()
deathFallSteps = do
    label DeathFallSteps
    db [-2, -2, -2, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1]
    db [-1, -1, -1, 0, -1, 0, 0, -1, 0, 0, 0, 1, 0]
    db [0, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1]
    db [DEATH_FALL_END]
