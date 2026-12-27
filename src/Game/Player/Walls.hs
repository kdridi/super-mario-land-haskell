{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Walls where

import Game.Common

-- Names used only in this module
pattern WallBlocked = Sym "WallBlocked"
pattern TakeCoinAhead = Sym "TakeCoinAhead"
pattern EnterSidePipe = Sym "EnterSidePipe"

source :: Source
source = sourceFile "player/walls"
    [ section "Wall Probe" ROM0
        [ wallProbe
        , wallBlocked
        , takeCoinAhead
        , enterSidePipe
        ]
    ]

-- SECTION "Wall Probe"

-- The wall in front of the player.

-- Tests the tile 6 px in front of the player, on the side he faces: at Y + 7, and for the standing big player also at
-- Y - 4.
-- Out: A = 0 when the way is free, otherwise not 0. Hitting a wall sets the pace back to walking. Coins are taken, the
-- side pipe of a room starts the way out, and the $F2 tile ends the level.
-- Nothing is solid in the title and sequence states. Clobbers everything.
wallProbe :: Asm ()
wallProbe = do
    label WallProbe
    ldh a [hGameState]
    cp a GS_TITLE_SETUP
    jr nc "WallBlocked.free"
    ld de ((7 .<<. 8) .|. 1)            -- D = Y offset, E = number of probes
    ldh a [hPower]
    cp a POWER_BIG
    jr nz ".probe"
    ld a [wPlayerAnim]
    cp a ANIM_CROUCH
    jr z ".probe"
    ld de ((7 .<<. 8) .|. 2)            -- the standing big player
    label ".probe"
    ld hl wPlayerY
    ld a [hli]
    add a d
    ldh [hProbeY] a
    ld a [wPlayerFlip]
    ld b [hl]
    ld c (-6)                           -- facing left
    and a a
    jr nz ".x"
    ld c 0x06                           -- facing right
    label ".x"
    ld a c
    add a b
    ld b a
    ldh a [hScrollX]
    add a b
    ldh [hProbeX] a
    push de
    call ReadTileAtProbe
    call PassThroughTile
    pop de
    and a a
    jr z "WallBlocked.nextProbe"
    cp a TILE_SOLID_MIN
    jr c "WallBlocked.nextProbe"
    cp a TILE_COIN
    jr z TakeCoinAhead
    cp a TILE_SIDE_PIPE
    jr z EnterSidePipe
    cp a 0xF2                           -- no level screen contains this tile
    jr z LevelEndTouch

-- The end of WallProbe: a wall, the next probe, or a free way.
wallBlocked :: Asm ()
wallBlocked = do
    label WallBlocked
    ld hl wPlayerMoveTimer
    inc [hl]
    ld a RUN_MODE_WALK
    ld [wPlayerRunMode] a
    ld a 0xFF
    ret
    label ".nextProbe"
    ld d (-4)                           -- second probe: Y - 4
    dec e
    jr nz "WallProbe.probe"
    label ".free"
    xor a a
    ret

-- A coin met from the side is taken and does not block. Trap: while a request is pending A is that request, so the
-- coin stops the player for this frame.
takeCoinAhead :: Asm ()
takeCoinAhead = do
    label TakeCoinAhead
    push hl
    pop de
    ld hl hBlockRequest
    ld a [hl]
    and a a
    ret nz                              -- a request is pending
    ld [hl] BLOCK_REQ_COIN
    inc l
    ld [hl] d
    inc l
    ld [hl] e
    ld a SFX_COIN
    ld [wSfxRequest] a
    xor a a
    ret

-- The mouth of a side pipe: in a pipe room the player walks into it (GS_PIPE_WALK_OUT); in the level it is a wall.
enterSidePipe :: Asm ()
enterSidePipe = do
    label EnterSidePipe
    ldh a [hInRoom]
    and a a
    jr z WallBlocked
    ld a GS_PIPE_WALK_OUT
    ldh [hGameState] a
    ld a OAMF_PRIORITY                  -- the pipe hides him
    ld [wPlayerPriority] a
    ld hl wPlayerX
    ld a [hld]
    add a 0x18                          -- he walks 24 px
    ldh [hPipeTarget] a
    ld a [hl]                           -- his feet go to the floor of the pipe
    and a 0xF8
    add a 0x06
    ld [hl] a
    call ClearSprites
    ld a 0xFF
    ret
