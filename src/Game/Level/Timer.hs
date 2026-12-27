{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Level.Timer where

import Game.Common

-- Names used only in this module
pattern LevelTimer = Sym "LevelTimer"
pattern TimeUpText = Sym "TimeUpText"

source :: Source
source = sourceFile "level/timer"
    [ section "Level Timer And Popups" ROMX
        [ levelTimerAndPopups
        , levelTimer
        ]
    , section "Time Up Message" ROM0
        [ timeUpMessage
        , timeUpText
        , timeUpWait
        ]
    ]

-- SECTION "Level Timer And Popups"

-- Per-frame work that lives in bank 2: the level time, then the score popups. Bank 2 must be mapped. Clobbers
-- everything.
levelTimerAndPopups :: Asm ()
levelTimerAndPopups = do
    label LevelTimerAndPopups
    call LevelTimer
    call ShowPoints
    ret

-- Counts the level time down, one unit every TIME_TICK_FRAMES frames. wTime is BCD: tens and units, then hundreds. At
-- 100 and at 50 the music speeds up (rTMA drives the sound driver); at 0 MainLoop sees HURRY_TIME_UP and takes the
-- life.
-- Keeps: B, DE.
levelTimer :: Asm ()
levelTimer = do
    label LevelTimer
    ld a [wHurry]
    cp a HURRY_TIME_UP
    ret z
    ld hl wTimeDivider
    ld a [hl]
    dec a
    ld [hl] a
    ret nz
    ld a TIME_TICK_FRAMES
    ld [hl] a
    inc hl
    ld a [hli]                          -- tens and units
    ld c [hl]                           -- hundreds
    dec hl
    sub a 0x01
    daa
    ld [hli] a
    cp a 0x99                           -- 00 became 99: borrow from the hundreds
    jr nz ".marks"
    dec c
    ld a c
    ld [hl] a
    ret
    label ".marks"
    ld hl wHurry
    cp a 0x50
    jr z ".at50"
    and a a
    ret nz
    or a c                              -- x00: is the hundreds digit 0 too?
    jr nz ".at100"
    ld a HURRY_TIME_UP
    ld [hl] a
    ret
    label ".at50"
    ld a c
    and a a
    ret nz
    ld a HURRY_50
    ld [hl] a
    ld a TMA_HURRY_50
    ldh [rTMA] a
    ret
    label ".at100"
    ld a c
    cp a 0x01
    ret nz
    ld a HURRY_100
    ld [hl] a
    ld a TMA_HURRY_100
    ldh [rTMA] a
    ret

-- SECTION "Time Up Message"

-- State GS_TIME_UP: shows TIME UP in the window, where the pause text appears, for 160 frames.
timeUpMessage :: Asm ()
timeUpMessage = do
    label TimeUpMessage
    ld hl vBGMap1
    ld de TimeUpText
    ld c 9                              -- tiles
    label ".tile"
    ld a [de]
    ld b a
    label ".wait"
    ldh a [rSTAT]
    and a STAT_MODE_MASK
    jr nz ".wait"
    ld [hl] b
    inc l
    inc de
    dec c
    jr nz ".tile"
    ld hl rLCDC
    set 5 [hl]                          -- window on
    ld a 0xA0                           -- frames
    ldh [hTimer] a
    ld hl hGameState
    inc [hl]
    ret

-- 9 tiles.
timeUpText :: Asm ()
timeUpText = do
    label TimeUpText
    db [str " TIME UP "]

-- State GS_TIME_UP_WAIT: then the usual restart, which takes the life.
timeUpWait :: Asm ()
timeUpWait = do
    label TimeUpWait
    ldh a [hTimer]
    and a a
    ret nz
    ld a GS_RESTART_WAIT
    ldh [hGameState] a
    ret
