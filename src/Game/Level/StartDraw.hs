{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Level.StartDraw where

import Game.Common

source :: Source
source = sourceFile "level/start_draw"
    [ section "Draw Level Start" ROM0
        [ levelStartDraw
        , drawLevelStart
        ]
    , section "Player Template" ROM0
        [ playerTemplate
        ]
    ]

-- SECTION "Draw Level Start"

-- Puts the player at the start position and draws the first columns of a level, a pipe room or the title: all of the
-- screen at once, 20 columns, and for a scrolling level the 7 more kept ready beyond the right edge.
-- In: hLevelIndex, hLevelScreen, hPower, hGameState; display off. Clobbers everything.
levelStartDraw :: Asm ()
levelStartDraw = do
    label LevelStartDraw
    ld hl PlayerTemplate
    ld de wPlayer
    ld b 0x51                           -- one byte more than the five records
    label ".copyTemplate"
    ld a [hli]
    ld [de] a
    inc de
    dec b
    jr nz ".copyTemplate"
    ldh a [hPower]
    and a a
    jr z DrawLevelStart
    ld a 0x10                           -- standing, big
    ld [wPlayerAnim] a

-- The same without the player.
drawLevelStart :: Asm ()
drawLevelStart = do
    label DrawLevelStart
    ld hl hLevelColumn                  -- hLevelColumn, hLevelPtrHi/Lo, hColumnDest, hColumnState and hPopupX
    xor a a
    ld b 0x06
    label ".loop"
    ld [hli] a
    dec b
    jr nz ".loop"
    ldh [hScrollPhase] a
    ld [wColumnDecodeScroll] a
    ld a 0x40                           -- leftmost map column
    ldh [hColumnDest] a
    ld b SCREEN_COLUMNS
    ldh a [hGameState]
    cp a GS_PIPE_ENTER_ROOM
    jr z ".column"
    ldh a [hLevelIndex]
    cp a LEVEL_INDEX_TITLE
    jr z ".column"
    ld b 0x1B                           -- columns
    label ".column"
    push bc
    call DecodeColumn
    call CopyColumnToTileMap
    pop bc
    dec b
    jr nz ".column"
    ret

-- SECTION "Player Template"

-- Start values of the five sprite records: the player, then wRecord1-4, which are used later for debris and other
-- small sprites.
playerTemplate :: Asm ()
playerTemplate = do
    label PlayerTemplate
    db [0x00, 0x86, 0x32, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00] -- player: Y $86, X $32, standing
    db [0x01, 0x00, 0x00, 0x0F, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00] -- wRecord1
    db [0x01, 0x00, 0x00, 0x0F, 0x00, 0x20, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00] -- wRecord2
    db [0x01, 0x00, 0x00, 0x0F, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00] -- wRecord3
    db [0x01, 0x00, 0x00, 0x0F, 0x00, 0x20, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00] -- wRecord4
