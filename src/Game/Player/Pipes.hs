{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Pipes where

import Game.Common

source :: Source
source = sourceFile "player/pipes"
    [ section "Pipe Go Down" ROM0
        [ pipeGoDown
        , pipeEnterRoom
        , clearBlockShadow
        , pipeWalkOut
        , pipeRiseOut
        ]
    ]

-- SECTION "Pipe Go Down"

-- A pipe trip, as four game states: sinking into the pipe, drawing the room, walking out through the side pipe, rising
-- from the return pipe. The room itself is played in GS_IN_LEVEL with hInRoom set. hPipeTarget is the coordinate at
-- which the current move ends. EnterPipeDown and EnterSidePipe start the two halves of the trip.

-- Game state GS_PIPE_DOWN: the player sinks 1 px per frame to Y = hPipeTarget.
pipeGoDown :: Asm ()
pipeGoDown = do
    label PipeGoDown
    ld hl wPlayerY
    ldh a [hPipeTarget]
    cp a [hl]
    jr z ".arrived"
    inc [hl]
    call MovePlayer
    ret
    label ".arrived"
    ld a GS_PIPE_ENTER_ROOM
    ldh [hGameState] a
    ldh [hInRoom] a                     -- any value but 0 means `in a room`
    ret

-- Game state GS_PIPE_ENTER_ROOM: draws the room with the display off and drops the player in at its top left.
pipeEnterRoom :: Asm ()
pipeEnterRoom = do
    label PipeEnterRoom
    di
    xor a a
    ldh [rLCDC] a
    ldh [hLevelColumn] a
    call ClearSprites
    call ClearBlockShadow               -- the room has its own blocks
    ldh a [hPipeRoomScreen]
    ldh [hLevelScreen] a
    call LevelStartDraw
    call EnemyListInit
    ld hl wPlayerY
    ld [hl] 0x20
    inc l
    ld [hl] 0x1D
    inc l                               -- wPlayerPriority
    inc l
    ld [hl] 0x00                        -- in front of the background
    xor a a
    ldh [rIF] a
    ldh [hGameState] a                  -- GS_IN_LEVEL
    ldh [hScrollX] a
    ld a LCDC_GAME
    ldh [rLCDC] a
    ei
    ret

-- Forgets the contents of all blocks: clears the 18 visible rows of wBlockShadow.
-- Out: A = 0. Clobbers BC, HL.
clearBlockShadow :: Asm ()
clearBlockShadow = do
    label ClearBlockShadow
    ld hl (wBlockShadow + 0x23F)
    ld bc 0x0240                        -- 18 map rows
    label ".loop"
    xor a a
    ld [hld] a
    dec bc
    ld a b
    or a c
    jr nz ".loop"
    ret

-- Game state GS_PIPE_WALK_OUT: the player walks into the side pipe up to X = hPipeTarget, then the level is drawn
-- again at the return screen, with the player inside the return pipe.
pipeWalkOut :: Asm ()
pipeWalkOut = do
    label PipeWalkOut
    ldh a [hFrameCounter]               -- every second frame
    and a 0x01
    ret z
    ld hl wPlayerX
    ldh a [hPipeTarget]
    cp a [hl]
    jr c ".returnToLevel"
    inc [hl]
    ld hl wPlayerMoveTimer              -- keeps the walk animation going
    inc [hl]
    call MovePlayer
    ret
    label ".returnToLevel"
    di
    ldh a [hPipeReturnScreen]
    ldh [hLevelScreen] a
    xor a a
    ldh [rLCDC] a
    ldh [hLevelColumn] a
    call ClearBlockShadow
    ld hl hPipeRoomScreen
    ld [hli] a                          -- hPipeRoomScreen and hPipeReturnScreen: no trip in preparation
    ld [hli] a
    ldh a [hPipeReturnY]
    ld d a
    ldh a [hPipeReturnX]
    ld e a
    push de
    call LevelStartDraw
    pop de
    ld a OAMF_PRIORITY
    ld [wPlayerPriority] a              -- the pipe hides him while he rises
    ld hl wPlayerY
    ld a d
    ld [hli] a
    sub a 0x12                          -- he rises 18 px
    ldh [hPipeTarget] a
    ld a e
    ld [hl] a
    -- wLevelBlock := RESTART_FIRST_BLOCK + 10 * (hLevelScreen - 4), 10 blocks per screen; LevelStartDraw has moved
    -- hLevelScreen on
    ldh a [hLevelScreen]
    sub a 0x04
    ld b a
    rlca
    rlca
    rlca
    add a b
    add a b
    add a RESTART_FIRST_BLOCK
    ld [wLevelBlock] a
    xor a a
    ldh [rIF] a
    ldh [hScrollX] a
    ld a 0x5B                           -- map column of the next decoded column
    ldh [hColumnDest] a
    call EnemyListInit
    call ClearSprites
    ld a LCDC_GAME
    ldh [rLCDC] a
    ld a GS_PIPE_RISE_OUT
    ldh [hGameState] a
    call LevelMusic
    ei
    ret

-- Game state GS_PIPE_RISE_OUT: the player rises to Y = hPipeTarget, then the level goes on.
pipeRiseOut :: Asm ()
pipeRiseOut = do
    label PipeRiseOut
    ldh a [hFrameCounter]
    and a 0x01                          -- every second frame
    ret z
    ld hl wPlayerY
    ldh a [hPipeTarget]
    cp a [hl]
    jr z ".arrived"
    dec [hl]
    call MovePlayer
    ret
    label ".arrived"
    xor a a                             -- GS_IN_LEVEL
    ldh [hGameState] a
    ld [wPlayerPriority] a              -- in front of the background again
    ldh [hInRoom] a
    ret
