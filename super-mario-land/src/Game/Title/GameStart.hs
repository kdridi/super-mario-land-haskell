{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Title.GameStart where

import Game.Common

-- Names used only in this module
pattern InitGameVars = Sym "InitGameVars"
pattern DrawTimeDigits = Sym "DrawTimeDigits"

source :: Source
source = sourceFile "title/game_start"
    [ section "Fill Blank" ROM0
        [ fill20
        , gameStart
        , unusedState10
        ]
    , section "Init Game Vars" ROM0
        [ initGameVars
        , drawTime
        , drawTimeDigits
        ]
    ]

-- SECTION "Fill Blank"

-- Fills one screen row of a tile map.
-- In: HL = first cell, A = tile. Out: HL + 20, B = 0.
fill20 :: Asm ()
fill20 = do
    label Fill20
    ld b SCREEN_COLUMNS
    label ".loop"
    ld [hli] a
    dec b
    jr nz ".loop"
    ret

-- State GS_GAME_START: sets up a new game or a demo (score and coins are kept for a demo), then loads the tiles of its
-- world and goes to GS_RESTART_LEVEL through MapWorldBank, which turns display and interrupts back on.
gameStart :: Asm ()
gameStart = do
    label GameStart
    xor a a
    ldh [rLCDC] a
    di
    ldh a [hAttract]
    and a a
    jr nz ".common"
    xor a a
    ld [wScore] a
    ld [wScore + 1] a
    ld [wScore + 2] a
    ldh [hCoins] a
    label ".common"
    call LoadCommonTiles
    call ClearTileMaps
    ld hl vBGMap1
    ld b 0x5F                           -- cells, almost three rows
    ld a TILE_BLANK
    label ".clearWindow"
    ld [hli] a
    dec b
    jr nz ".clearWindow"
    call DrawStatusBarRows
    ld a LYC_STATUS_BAR
    ldh [rLYC] a
    ld a TAC_ON_16384HZ
    ldh [rTAC] a
    ld hl rWY
    ld [hl] 0x85                        -- window over the last 11 lines, from screen X 89
    inc l
    ld [hl] 0x60
    xor a a
    ldh [rTMA] a
    ldh [rIF] a
    dec a
    ldh [hTimer2] a
    ldh [hScoreDirty] a                 -- redraw the score
    ld a 0x5B                           -- map column after the 27 that LevelStartDraw draws
    ldh [hColumnDest] a
    call LevelObjectsReset
    call InitGameVars
    call DrawCoins
    call DrawLives
    ldh a [hLevel]
    call MapWorldBank

-- State GS_UNUSED_10, never entered. Its handler is just the last ret of GameStart.
unusedState10 :: Asm ()
unusedState10 = do
    label UnusedState10
    ret

-- SECTION "Init Game Vars"

-- Variables of a new game, and the time digits of the status bar.

-- Initialises the time, the score popups, the lives (2) and the variables of the bonus game.
-- Trap: HL runs through the variables from wTimeDivider to wBonusLadderPasses in memory order. Adding a variable among
-- them shifts all the stores that follow.
initGameVars :: Asm ()
initGameVars = do
    label InitGameVars
    ld hl (wOAMBuffer + 4 * 12)
    ld b 0x20                           -- score popups, sprites 12-19
    xor a a
    label ".clearSprites"
    ld [hli] a
    dec b
    jr nz ".clearSprites"
    ld hl wTimeDivider
    ld a TIME_TICK_FRAMES
    ld [hli] a
    xor a a
    ld [hli] a                          -- wTime = 400
    ld a 0x04
    ld [hli] a
    call DrawTimeDigits
    ld a POPUP_FRAMES                   -- wPopupTimer, 4 bytes
    ld [hli] a
    ld [hli] a
    ld [hli] a
    ld [hli] a
    ld a TILE_COIN_SPIN                 -- wPopupTile, 4 bytes
    ld [hli] a
    ld [hli] a
    ld [hli] a
    ld [hli] a
    ld a 0x30                           -- wPopupNext: low address of sprite 12
    ld [hli] a
    xor a a
    ld b 0x09                           -- wPopupMode, wPopupDivider, wBonusAnimIndex
    label ".clear9"
    ld [hli] a
    dec b
    jr nz ".clear9"
    ld a 0x02                           -- wLives
    ld [hli] a
    dec a
    ld [hli] a                          -- wBonusWalkTimer = 1
    xor a a                             -- wBonusPrize, wBonusMapAddr, wBonusUnused1A
    ld [hli] a
    ld [hli] a
    ld [hli] a
    ld [hli] a
    ld a 0x40                           -- wBonusEndWait
    ld [hli] a
    xor a a
    ld [hli] a                          -- wBonusMusicOn, wHurry, wBonusFlashBig
    ld [hli] a
    ld [hli] a
    ld a 0x40                           -- wBonusFlashDivider
    ld [hli] a
    xor a a
    ld b 0x08                           -- wBonusAwardCount to wBonusSelectStep
    label ".clear8"
    ld [hli] a
    dec b
    jr nz ".clear8"
    ld a 0x04
    ld [hli] a                          -- wBonusLadderRows
    ld a 0x11                           -- wBonusLadderPasses: 17 passes for the first ladder of a game, 3 for the others
    ld [hl] a
    ret

-- Draws the time in the status bar; called in VBlank. Only on the frame after a unit was counted, when wTimeDivider
-- has just been reloaded, and not in the bonus game or later states.
drawTime :: Asm ()
drawTime = do
    label DrawTime
    ld a [wTimeHidden]
    and a a
    ret nz
    ldh a [hGameState]
    cp a GS_BONUS_CLEAR
    ret nc
    ld a [wTimeDivider]
    cp a TIME_TICK_FRAMES
    ret nz
    call DrawTimeDigits
    ret

-- Keeps: C, HL (InitGameVars needs it).
drawTimeDigits :: Asm ()
drawTimeDigits = do
    label DrawTimeDigits
    ld de (vBGMap0 + 32 * 1 + 19)
    ld a [wTime]
    ld b a
    and a 0x0F
    ld [de] a
    dec e                               -- tens
    ld a b
    and a 0xF0
    swap a
    ld [de] a
    dec e                               -- hundreds
    ld a [wTime + 1]
    and a 0x0F
    ld [de] a
    ret
