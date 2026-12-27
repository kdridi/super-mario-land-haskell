{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Floor where

import Game.Common

-- Names used only in this module
pattern TILE_HARMFUL = Sym "TILE_HARMFUL"
pattern EnterPipeDown = Sym "EnterPipeDown"
pattern FloorFall = Sym "FloorFall"
pattern FloorLand = Sym "FloorLand"

source :: Source
source = sourceFileWith "player/floor" constants
    [ section "Enter Pipe Down" ROM0
        [ enterPipeDown
        , floorProbe
        , floorFall
        , floorSolid
        , floorLand
        ]
    ]

constants :: Asm ()
constants = do
    equ TILE_HARMFUL 0xED               -- ground that hurts

-- SECTION "Enter Pipe Down"

-- The ground under the player: standing, falling, going down a pipe, harmful ground, coins under the feet.

-- The player stands on a pipe mouth (from FloorProbe). With Down held, and if the pipe leads somewhere, starts the
-- trip to its room; in every case he stands on the pipe (FloorLand).
-- In: HL = map address of the mouth. The four bytes of the entrance record are in the block shadow map, one map row
-- above the other from the mouth upwards (PipeEntranceStore wrote them).
enterPipeDown :: Asm ()
enterPipeDown = do
    label EnterPipeDown
    ldh a [hJoyHeld]
    bit JOY_DOWN a
    jp z FloorLand
    ld bc (-32)
    ld a h                              -- for TileAddrToProbe
    ldh [hTileAddrHi] a
    ld a l
    ldh [hTileAddrLo] a
    ld a h
    add a SHADOW_PAGES
    ld h a
    ld de hPipeRoomScreen
    ld a [hl]
    and a a
    jp z FloorLand                      -- this pipe leads nowhere
    ld [de] a
    inc e
    add hl bc
    ld a [hl]
    ld [de] a                           -- then hPipeReturnScreen, hPipeReturnX, hPipeReturnY
    inc e
    add hl bc
    ld a [hl]
    ld [de] a
    inc e
    add hl bc
    ld a [hl]
    ld [de] a
    inc e
    push de                             -- hPipeTarget
    call TileAddrToProbe
    pop de
    ld hl wPlayerY
    ld a [hli]
    add a 0x10                          -- he sinks 16 px
    ld [de] a
    ldh a [hScrollX]
    ld b a
    ldh a [hProbeX]
    sub a b
    add a 0x08                          -- screen X of the middle of the pipe
    ld [hli] a
    inc l                               -- wPlayerPriority
    ld [hl] OAMF_PRIORITY               -- behind the background, so that the pipe hides him
    ld a GS_PIPE_DOWN
    ldh [hGameState] a
    ld a [wStarTimer]                   -- the star song goes on
    and a a
    jr nz ".clearSprites"
    ld a SONG_PIPE_ROOM
    ld [wSongRequest] a
    label ".clearSprites"
    call ClearSprites
    jp FloorLand

-- Looks at the ground under the player: he lands on it, or falls 3 px. It may also start a pipe trip, the level end, a
-- hit or a death, or take a coin. Skipped while a jump rises.
-- There are two probes, so that he can stand with one foot over an edge: X - 2, then 4 px to the right of it, or 8 px
-- when he runs, which carries him over one-tile gaps. Pipe mouths and level-end tiles only count under the first
-- probe.
-- Clobbers everything.
floorProbe :: Asm ()
floorProbe = do
    label FloorProbe
    ld hl wPlayerJumpState
    ld a [hl]
    cp a JUMP_RISING
    ret z
    ld hl wPlayerY
    ld a [hli]
    add a 0x0B                          -- just under the feet
    ldh [hProbeY] a
    ldh a [hScrollX]
    ld b a
    ld a [hl]
    add a b
    add a (-2)
    ldh [hProbeX] a
    call ReadTileAtProbe
    cp a TILE_PIPE_ENTRANCE
    jr z EnterPipeDown
    cp a 0xE1                           -- level-end tile
    jp z LandOnLevelEndTile
    cp a TILE_SOLID_MIN
    jr nc FloorSolid
    ld a [wPlayerRunMode]
    ld b 0x04
    cp a RUN_MODE_RUN
    jr nz ".secondProbe"
    ld a [wPlayerJumpState]
    and a a
    jr nz ".secondProbe"
    ld b 0x08                           -- running on the ground
    label ".secondProbe"
    ldh a [hProbeX]
    add a b
    ldh [hProbeX] a
    call ReadTileAtProbe
    cp a TILE_SOLID_MIN
    jr nc FloorSolid

-- No ground: falls 3 px, unless a jump arc is already moving the player down.
-- Clobbers A, HL.
floorFall :: Asm ()
floorFall = do
    label FloorFall
    ld hl wPlayerJumpState
    ld a [hl]
    cp a JUMP_FALLING
    ret z
    ld hl wPlayerY
    inc [hl]
    inc [hl]
    inc [hl]
    ld hl wPlayerOnGround
    ld [hl] 0x00
    ld a [wPlayerRunMode]
    and a a
    ret nz
    ld a RUN_MODE_WALK
    ld [wPlayerRunMode] a
    ret

-- The player stands on tile A (HL = its map address): harmful ground, a coin, or plain ground. Under the star, and
-- while the power changes or the player blinks, harmful ground is plain ground.
floorSolid :: Asm ()
floorSolid = do
    label FloorSolid
    cp a TILE_HARMFUL
    push af
    jr nz ".coinTest"
    ld a [wStarTimer]
    and a a
    jr nz ".coinTest"
    ldh a [hPower]
    and a a
    jr z ".dies"
    cp a POWER_BLINK
    jr z ".coinTest"
    cp a POWER_BIG
    jr nz ".coinTest"                   -- growing or just hit
    pop af
    call LosePower
    jr FloorLand
    label ".dies"
    pop af
    call PlayerDies
    jr FloorLand
    label ".coinTest"
    pop af
    cp a TILE_COIN
    jr nz FloorLand
    push hl
    pop de
    ld hl hBlockRequest
    ld a [hl]
    and a a
    jr nz FloorFall                     -- a request is pending: the coin stays for now
    ld [hl] BLOCK_REQ_COIN
    inc l
    ld [hl] d
    inc l
    ld [hl] e
    ld a SFX_COIN
    ld [wSfxRequest] a
    jr FloorFall

-- The player stands: puts his feet on the tile row and ends the jump.
-- Clobbers A, HL.
floorLand :: Asm ()
floorLand = do
    label FloorLand
    ld hl wPlayerY                      -- Y + 10, his feet, becomes a multiple of 8
    ld a [hl]
    dec a
    dec a
    and a 0xFC
    or a 0x06
    ld [hl] a
    xor a a                             -- jump state, arc index and arc resume index
    ld hl wPlayerJumpState
    ld [hli] a
    ld [hli] a
    ld [hli] a
    ld [hl] 0x01                        -- wPlayerOnGround
    ld hl wPlayerSpeed
    ld a [hl]
    cp a (SPEED_INDEX_MAX + 1)          -- the high speed counter of a jump ends here
    ret c
    ld [hl] SPEED_INDEX_MAX
    ret
