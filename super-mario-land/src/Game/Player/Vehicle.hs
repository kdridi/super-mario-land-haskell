{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Vehicle where

import Game.Common

-- Names used only in this module
pattern AutoScroll = Sym "AutoScroll"
pattern VehicleMove = Sym "VehicleMove"
pattern VehicleProbeUp = Sym "VehicleProbeUp"
pattern VehicleProbeDown = Sym "VehicleProbeDown"
pattern VehicleWall = Sym "VehicleWall"
pattern VehicleShots = Sym "VehicleShots"
pattern VehicleCrush = Sym "VehicleCrush"

source :: Source
source = sourceFile "player/vehicle"
    [ section "Store Block Content" ROM0
        [ storeBlockContent
        , vehicleFrame
        ]
    , section "Auto Scroll" ROMX
        [ autoScroll
        , vehicleMove
        , vehicleProbeUp
        , vehicleProbeDown
        , vehicleWall
        , vehicleShots
        , vehicleCrush
        ]
    ]

-- SECTION "Store Block Content"

-- The vehicle levels: the frame of GS_VEHICLE. The screen scrolls by itself, the player flies inside it, shoots, and
-- dies when a wall pushes him off the left edge. The first routine of the file belongs to the level decoder.

-- Stores the content byte found by BlockLookup, if any, in the block shadow map.
-- In: HL = map address of the block. Clobbers A only.
storeBlockContent :: Asm ()
storeBlockContent = do
    label StoreBlockContent
    ld a [wBlockContent]
    and a a
    ret z
    push hl
    push af
    ld a h
    add a SHADOW_PAGES
    ld h a
    pop af
    ld [hl] a
    xor a a
    ld [wBlockContent] a
    pop hl
    ret

-- Game state GS_VEHICLE: one frame of a vehicle level; nothing happens while the game is paused. Clobbers everything.
vehicleFrame :: Asm ()
vehicleFrame = do
    label VehicleFrame
    ldh a [hPaused]
    and a a
    ret nz
    call DecodeNextColumn
    call AutoScroll
    ld a [wLevelWon]
    and a a
    call nz LevelEndTouch               -- the last boss is beaten
    call PlayerContact
    call VehicleMove
    call VehicleShots
    label ".bank3"
    bank_enter (bank PlayerButtons)
    call PlayerButtons
    apply_arc wRecord1                  -- the block pieces
    apply_arc wRecord2
    apply_arc wRecord3
    apply_arc wRecord4
    call MoveDebris
    call PowerGrow
    call PowerShrink
    bank_leave
    call ObjectsFrame
    label ".bank2"
    bank_enter (bank LevelTimerAndPopups)
    call LevelTimerAndPopups            -- time, points, rising coins
    bank_leave
    call DrawPlayerRecords
    call VehicleCrush
    call StarTimerTick
    ldh a [hFrameCounter]
    and a 0x03
    ret nz
    ld a [wPlayerAnim]
    xor a 0x01                          -- second picture of the vehicle
    ld [wPlayerAnim] a
    ret

-- SECTION "Auto Scroll"

-- Movement and shots of the vehicles, called by VehicleFrame.

-- Scrolls the level 1 px every second frame, until its end. The vehicle keeps its place on the screen, except in front
-- of a wall, which pushes it to the left.
autoScroll :: Asm ()
autoScroll = do
    label AutoScroll
    ldh a [hFrameCounter]
    and a 0x01
    ret nz
    ld a [wPastLevelEnd]                -- level end: stop on a multiple of 16
    cp a PAST_END_STOP
    jr c ".step"
    ldh a [hScrollX]
    and a 0x0C
    jr nz ".step"
    ldh a [hScrollX]
    and a 0xFC
    ldh [hScrollX] a
    ret
    label ".step"
    ldh a [hScrollX]
    inc a
    ldh [hScrollX] a
    ld b 0x01                           -- 1 px
    call ShiftSprites
    call ScrollObjects
    ld hl wPlayerX                      -- his place on the background is now 1 px further left
    dec [hl]
    ld a [hl]
    and a a
    jr nz ".push"                       -- off the left edge: VehicleCrush ends the life
    ld [hl] 0xF0
    label ".push"
    ld c 0x08
    call VehicleWall
    ld hl wPlayerX                      -- free: back to his place on the screen (skipped when blocked)
    inc [hl]
    ret

-- Moves the vehicle with the pad, up / down first, then right / left. Limits on the screen: X $10-$A0, Y $30-$94.
vehicleMove :: Asm ()
vehicleMove = do
    label VehicleMove
    ldh a [hJoyHeld]
    bit JOY_UP a
    jr nz ".up"
    bit JOY_DOWN a
    jr nz ".down"
    label ".horizontal"
    ldh a [hJoyHeld]
    bit JOY_RIGHT a
    jr nz ".right"
    bit JOY_LEFT a
    ret z
    ld c (-6)
    call VehicleWall
    ld hl wPlayerX
    ld a [hl]
    cp a 0x10
    ret c
    dec [hl]
    ld a [wPastLevelEnd]                -- 2 px while the level scrolls
    cp a PAST_END_STOP
    ret nc
    dec [hl]
    ret
    label ".right"
    ld c 0x08
    call VehicleWall
    ld hl wPlayerX
    ld a [hl]
    cp a 0xA0
    ret nc
    inc [hl]
    ret
    label ".down"
    call VehicleProbeDown
    cp a VEHICLE_BLOCKED
    jr z ".horizontal"
    ld hl wPlayerY
    ld a [hl]
    cp a 0x94
    jr nc ".horizontal"
    inc [hl]
    jr ".horizontal"
    label ".up"
    call VehicleProbeUp
    cp a VEHICLE_BLOCKED
    jr z ".horizontal"
    ld hl wPlayerY
    ld a [hl]
    cp a 0x30
    jr c ".horizontal"
    dec [hl]
    jr ".horizontal"

-- Is the way up free? Two points, X + 2 and X - 4, 3 px above the player's Y when he is small, 4 px otherwise. A coin
-- is taken and does not block; it replaces any request that is still pending.
-- Out: A = VEHICLE_BLOCKED when solid.
vehicleProbeUp :: Asm ()
vehicleProbeUp = do
    label VehicleProbeUp
    ld hl wPlayerY
    ldh a [hPower]
    ld b (-3)
    and a a
    jr z ".read"
    ld b (-4)
    label ".read"
    ld a [hli]
    add a b
    ldh [hProbeY] a
    ldh a [hScrollX]
    ld b [hl]
    add a b
    add a 0x02
    ldh [hProbeX] a
    call ReadTileAtProbe
    cp a TILE_SOLID_MIN
    jr nc ".solid"
    ldh a [hProbeX]
    add a (-6)
    ldh [hProbeX] a
    call ReadTileAtProbe
    cp a TILE_SOLID_MIN
    ret c                               -- A = tile id, never VEHICLE_BLOCKED
    label ".solid"
    cp a TILE_COIN
    jr z ".coin"
    ld a VEHICLE_BLOCKED
    ret
    label ".coin"
    push hl
    pop de
    ld hl hBlockRequest
    ld [hl] BLOCK_REQ_COIN
    inc l
    ld [hl] d
    inc l
    ld [hl] e
    ld a SFX_COIN
    ld [wSfxRequest] a
    ret                                 -- A = SFX_COIN: not blocked

-- Is the way down free? Two points, X - 2 and X + 2, 10 px below the player's Y. Coins as in VehicleProbeUp. The
-- level-end tile acts under the second point only.
-- Out: A = VEHICLE_BLOCKED when solid.
vehicleProbeDown :: Asm ()
vehicleProbeDown = do
    label VehicleProbeDown
    ld hl wPlayerY
    ld a [hli]
    add a 0x0A
    ldh [hProbeY] a
    ldh a [hScrollX]
    ld b a
    ld a [hl]
    add a b
    add a (-2)
    ldh [hProbeX] a
    call ReadTileAtProbe
    cp a TILE_SOLID_MIN
    jr nc ".solid"
    ldh a [hProbeX]
    add a 0x04
    ldh [hProbeX] a
    call ReadTileAtProbe
    cp a 0xE1                           -- level-end tile
    jp z LevelEndTouch
    cp a TILE_SOLID_MIN
    jr nc ".solid"
    ret
    label ".solid"
    cp a TILE_COIN
    jr nz ".blocked"
    push hl
    pop de
    ld hl hBlockRequest
    ld [hl] BLOCK_REQ_COIN
    inc l
    ld [hl] d
    inc l
    ld [hl] e
    ld a SFX_COIN
    ld [wSfxRequest] a
    ret
    label ".blocked"
    ld a VEHICLE_BLOCKED
    ret

-- Is the way free at X + C? One point at Y + 5, and for the big player a second one at Y - 3. Coins as in
-- VehicleProbeUp; tiles $E1 and $83 end the level.
-- Trap: returns normally only when the way is free. When it is blocked, it drops its return address and returns to the
-- caller's caller: what follows the call is skipped.
vehicleWall :: Asm ()
vehicleWall = do
    label VehicleWall
    ld de ((5 .<<. 8) .|. 2)
    ldh a [hPower]
    cp a POWER_BIG
    jr z ".point"
    ld de ((5 .<<. 8) .|. 1)            -- D = Y offset, E = number of points
    label ".point"
    ld hl wPlayerY
    ld a [hli]
    add a d
    ldh [hProbeY] a
    ld b [hl]
    ld a c
    add a b
    ld b a
    ldh a [hScrollX]
    add a b
    ldh [hProbeX] a
    push de
    call ReadTileAtProbe
    pop de
    cp a TILE_SOLID_MIN
    jr c ".nextPoint"
    cp a TILE_COIN
    jr z ".coin"
    cp a 0xE1                           -- level-end tiles
    jp z LevelEndTouch
    cp a 0x83
    jp z LevelEndTouch
    pop hl                              -- blocked: drop the return address
    ret
    label ".nextPoint"
    ld d (-3)                           -- second point: Y - 3
    dec e
    jr nz ".point"
    ret
    label ".coin"
    push hl
    pop de
    ld hl hBlockRequest
    ld [hl] BLOCK_REQ_COIN
    inc l
    ld [hl] d
    inc l
    ld [hl] e
    ld a SFX_COIN
    ld [wSfxRequest] a
    ret

-- Moves the three straight shots: 2 px per frame to the right, until they leave the screen or meet something solid,
-- then tests them against the objects.
vehicleShots :: Asm ()
vehicleShots = do
    label VehicleShots
    ld b 0x03
    ld hl hShotFlags
    ld de (wOAMBuffer + 4 * 0 + 1)      -- X byte of the shot's sprite
    label ".slot"
    ld a [hli]
    and a a
    jr nz ".step"
    label ".next"
    inc e
    inc e
    inc e
    inc e
    dec b
    jr nz ".slot"
    ret
    label ".step"
    push hl
    push de
    push bc
    dec l                               -- the flag byte
    ld a [de]
    inc a
    inc a
    ld [de] a
    ldh [hBoxBottom] a                  -- for ShotBreaksBlock
    ldh [hObjX] a
    cp a 0xA9                           -- past the right edge
    jr c ".probeRight"
    label ".end"
    xor a a
    res 0 e                             -- Y byte: the sprite is hidden
    ld [de] a
    ld [hl] a
    jr ".hits"
    label ".probeRight"
    add a 0x02                          -- 2 px ahead
    push af
    dec e
    ld a [de]
    ldh [hObjY] a
    add a 0x06                          -- the middle of the shot
    ldh [hProbeY] a
    pop af
    call ShotProbe
    jr c ".hits"
    jr ".end"
    label ".hits"
    pop bc
    pop de
    pop hl
    call ShotHitsObjects
    jr ".next"

-- The player was pushed off the left edge by a wall: he loses a life at once, without the death figure. AutoScroll
-- turns X = 0 into $F0, hence the second limit.
vehicleCrush :: Asm ()
vehicleCrush = do
    label VehicleCrush
    ld a [wPlayerX]
    cp a 0x01
    jr c ".die"
    cp a 0xED
    ret c
    label ".die"
    xor a a
    ldh [hPower] a                      -- POWER_SMALL
    ldh [hFirePower] a
    inc a                               -- GS_RESTART_WAIT
    ldh [hGameState] a
    inc a                               -- SONG_DEATH
    ld [wSongRequest] a
    ld a 0x90                           -- 144 frames
    ldh [hTimer] a
    ret
