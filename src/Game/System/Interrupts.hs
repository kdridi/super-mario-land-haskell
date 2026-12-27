{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.System.Interrupts where

import Game.Common

-- Names used only in this module
pattern BANNER_TOP = Sym "BANNER_TOP"

source :: Source
source = sourceFileWith "system/interrupts" constants
    [ section "Interrupt Handlers" ROM0
        [ vBlankHandler
        , statHandler
        ]
    ]

constants :: Asm ()
constants = do
    equ BANNER_TOP 0x40                 -- final WY of the game-over banner

-- SECTION "Interrupt Handlers"

-- VBlank: everything that writes video RAM or OAM while the display is on, in a fixed order, because the total must
-- fit in VBlank. The order matters to ShowScore, which gives way to the column and the coins. The scroll is then
-- reset for the status bar; StatHandler sets the one of the playfield further down.
vBlankHandler :: Asm ()
vBlankHandler = do
    label VBlankHandler
    push af
    push bc
    push de
    push hl
    call CopyColumnToTileMap            -- level column prepared by the decoder
    call ApplyBlockRequest              -- block erased or bouncing, coin
    call UpdateLives
    call hDMARoutine                    -- OAM copy
    call ShowScore
    call DrawTime
    call AnimateTile
    ld hl hFrameCounter
    inc [hl]
    ldh a [hGameState]
    cp a GS_GAME_OVER_WAIT
    jr nz ".scroll"
    ld hl rLCDC
    set 5 [hl]                          -- window on: the game-over banner
    label ".scroll"
    xor a a
    ldh [rSCX] a
    ldh [rSCY] a
    inc a
    ldh [hVBlankDone] a                 -- the main loop waits for it
    pop hl
    pop de
    pop bc
    pop af
    reti

-- LYC interrupt. Normally one per frame, at the last line of the status bar: load the scroll of the playfield, and
-- during the ending SCY too.
-- In GS_GAME_OVER_WAIT the same interrupt raises the GAME OVER banner, a strip of the window layer: the window moves
-- up one line per frame to WY BANNER_TOP, and a second interrupt just below it (wBannerLYC) turns the window off
-- again; VBlankHandler turns it on for the next frame. Once the banner is up hWork counts the frames it stays, then
-- wBannerDone is set.
statHandler :: Asm ()
statHandler = do
    label StatHandler
    push af
    push hl
    label ".waitHBlank"
    ldh a [rSTAT]                       -- so that the change falls between two lines
    and a STAT_MODE_MASK
    jr nz ".waitHBlank"
    ld a [wBannerLYC]
    and a a
    jr nz ".windowOff"                  -- this is the lower edge of the banner
    ldh a [hScrollX]
    ldh [rSCX] a
    ld a [wEndingFlag]
    and a a
    jr z ".window"
    ld a [wScrollYOffset]
    ldh [rSCY] a
    label ".window"
    ldh a [hGameState]
    cp a GS_GAME_OVER_WAIT
    jr nz ".done"
    ld hl rWY
    ld a [hl]
    cp a BANNER_TOP
    jr z ".bannerUp"
    dec [hl]
    cp a 0x87                           -- window still below the screen: no second interrupt
    jr nc ".done"
    label ".armBannerLine"
    add a 0x08                          -- 8 lines under the window top
    ldh [rLYC] a
    ld [wBannerLYC] a
    label ".done"
    pop hl
    pop af
    reti
    label ".windowOff"
    ld hl rLCDC                         -- window off
    res 5 [hl]
    ld a LYC_STATUS_BAR
    ldh [rLYC] a
    xor a a
    ld [wBannerLYC] a
    jr ".done"
    label ".bannerUp"
    push af
    ldh a [hWork]
    and a a
    jr z ".bannerDone"
    dec a
    ldh [hWork] a
    label ".lyc"
    pop af
    jr ".armBannerLine"
    label ".bannerDone"
    ld a 0xFF
    ld [wBannerDone] a
    jr ".lyc"
