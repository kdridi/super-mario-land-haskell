{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Level.Restart where

import Game.Common

-- Names used only in this module
pattern PauseText = Sym "PauseText"

source :: Source
source = sourceFile "level/restart"
    [ section "Restart Wait" ROM0
        [ restartWait
        , restartLevel
        , pauseText
        ]
    ]

-- SECTION "Restart Wait"

-- Start of a level, after a lost life or coming from the previous level. The level has a checkpoint every 4 screens.

-- State GS_RESTART_WAIT: after hTimer frames, frees the objects, takes a life and restarts the level.
restartWait :: Asm ()
restartWait = do
    label RestartWait
    ld hl hTimer
    ld a [hl]
    and a a
    ret nz
    ld hl wObjSlots
    ld de 0x0010
    ld b OBJ_SLOTS
    label ".freeSlot"
    ld [hl] OBJT_FREE
    add hl de
    dec b
    jr nz ".freeSlot"
    xor a a
    ldh [hPower] a                      -- POWER_SMALL
    dec a                               -- LIVES_LOSE
    ld [wLivesRequest] a
    ld a GS_RESTART_LEVEL
    ldh [hGameState] a
    ret

-- State GS_RESTART_LEVEL: draws the level from the last checkpoint, resets time, music and scroll, and goes to
-- GS_IN_LEVEL or, in 2-3 and 4-3, to GS_VEHICLE. Works with interrupts and display off, and turns both back on.
restartLevel :: Asm ()
restartLevel = do
    label RestartLevel
    di
    ld a 0x00
    ldh [rLCDC] a
    call ClearSprites
    call ClearBlockShadow
    ld hl hLevelScreen
    ldh a [hInRoom]                     -- died in a pipe room: use the screen its pipe returns to
    and a a
    jr z ".fromScreen"
    xor a a
    ldh [hInRoom] a
    ldh a [hPipeReturnScreen]
    inc a
    jr ".screen"
    label ".fromScreen"
    ld a [hl]
    label ".screen"
    -- hLevelScreen is the screen being decoded, one ahead of the player except at the start
    cp a 3
    jr z ".checkpoint"
    dec a
    label ".checkpoint"
    -- checkpoints: B = screen, C = its first block (10 blocks per screen)
    ld bc ((3 .<<. 8) .|. RESTART_FIRST_BLOCK)
    cp a 7
    jr c ".set"
    ld bc ((7 .<<. 8) .|. (RESTART_FIRST_BLOCK + 40))
    cp a 11
    jr c ".set"
    ld bc ((11 .<<. 8) .|. (RESTART_FIRST_BLOCK + 80))
    cp a 15
    jr c ".set"
    ld bc ((15 .<<. 8) .|. (RESTART_FIRST_BLOCK + 120))
    cp a 19
    jr c ".set"
    ld bc ((19 .<<. 8) .|. (RESTART_FIRST_BLOCK + 160))
    cp a 23
    jr c ".set"
    ld bc ((23 .<<. 8) .|. (RESTART_FIRST_BLOCK + 200))
    label ".set"
    ld [hl] b
    inc l
    ld [hl] 0x00                        -- hLevelColumn
    ld a c
    ld [wLevelBlock] a
    call LevelStartDraw
    ld hl (vBGMap0 + 32 * 1 + 11)
    ld [hl] TILE_BLANK
    inc l
    ldh a [hLevel]                      -- level name in the status bar
    ld b a
    and a 0xF0                          -- a digit is its own tile id
    swap a
    ld [hli] a
    ld a b
    and a 0x0F
    inc l                               -- the dash is already there
    ld [hl] a
    ld hl vBGMap1
    ld de PauseText
    ld b 0x09                           -- tiles
    label ".windowText"
    ld a [de]
    ld [hli] a
    inc de
    dec b
    jr nz ".windowText"
    xor a a
    ldh [hGameState] a                  -- GS_IN_LEVEL, unless a vehicle level changes it below
    ld [wStarTimer] a
    ld a LCDC_GAME
    ldh [rLCDC] a
    call LevelMusic
    xor a a
    ldh [rIF] a
    ldh [hScrollX] a
    ld [wPastLevelEnd] a
    ldh [hBlockRequest] a
    ld [wHurry] a
    ldh [rTMA] a                        -- normal music tempo
    ld hl wTime                         -- 400 units, in BCD
    ld [hli] a
    ld [hl] 0x04                        -- hundreds
    ld a TIME_TICK_FRAMES
    ld [wTimeDivider] a
    ld a 0x5B                           -- map column after the 27 that LevelStartDraw drew
    ldh [hColumnDest] a
    ldh a [hLevelIndex]
    ld c 0x0A                           -- vehicle pose of 2-3
    cp a 0x05
    jr z ".vehicle"
    ld c 0x0C                           -- vehicle pose of 4-3
    cp a LEVEL_INDEX_4_3
    jr nz ".done"
    label ".vehicle"
    ld a GS_VEHICLE
    ldh [hGameState] a
    ld a [wPlayerAnim]
    and a 0xF0                          -- keep the size bit
    or a c
    ld [wPlayerAnim] a
    label ".done"
    call EnemyListInit
    ei
    ret

-- Text of the window shown during a pause: 9 tiles.
pauseText :: Asm ()
pauseText = do
    label PauseText
    db [str " @PAUSE@ "]
