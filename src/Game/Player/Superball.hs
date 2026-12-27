{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Superball where

import Game.Common

-- Names used only in this module
pattern ShotBreaksBlock = Sym "ShotBreaksBlock"

source :: Source
source = sourceFile "player/superball"
    [ section "Move Shot" ROM0
        [ moveShot
        , shotProbe
        , shotHitsObjects
        , shotBreaksBlock
        , restoreRealPad
        ]
    ]

-- SECTION "Move Shot"

-- The player's shots: the bouncing ball of the walking levels, and the tests that the shots of the vehicles share with
-- it (VehicleShots moves those). Shot n has the flag byte hShotFlags + n (0 = free, else SHOT_*) and sprite entry n.

-- Moves the ball: 2 px per frame on each axis, turning round on the axis that is blocked, so it goes along in a
-- 45-degree zigzag. It ends at the edge of the screen, when its time (wShotBudget) is up, or on an object. Clobbers
-- everything.
-- In the loop HL = flag byte and DE = X byte of the sprite, or its Y byte where noted.
moveShot :: Asm ()
moveShot = do
    label MoveShot
    ld b 0x01                           -- one slot
    ld hl hShotFlags
    ld de (wOAMBuffer + 4 * 0 + 1)
    label ".slot"
    ld a [hli]
    and a a
    jr nz ".active"
    label ".next"
    inc e
    inc e
    inc e
    inc e
    dec b
    jr nz ".slot"
    ret
    label ".active"
    push hl
    push de
    push bc
    dec l                               -- the flag byte
    ld a [wShotBudget]
    and a a
    jr z ".end"
    dec a
    ld [wShotBudget] a
    bit 0 [hl]                          -- SHOT_RIGHT
    jr z ".left"
    ld a [de]
    inc a
    inc a
    ld [de] a
    cp a 0xA2                           -- right edge
    jr c ".probeRight"
    label ".end"
    xor a a                             -- the shot ends
    res 0 e                             -- Y byte
    ld [de] a
    ld [hl] a
    jr ".hitObjects"
    label ".probeRight"
    add a 0x03                          -- 3 px ahead
    push af
    dec e                               -- Y byte
    ld a [de]
    ldh [hProbeY] a
    pop af
    call ShotProbe
    jr c ".vertical"
    ld a [hl]                           -- bounce to the left
    and a (0xFF .^. (SHOT_RIGHT .|. SHOT_LEFT))
    or a SHOT_LEFT
    ld [hl] a
    label ".vertical"
    bit 2 [hl]                          -- SHOT_UP; DE = Y byte from here on
    jr z ".down"
    ld a [de]
    dec a
    dec a
    ld [de] a
    cp a 0x10                           -- top edge
    jr c ".end"
    sub a 0x01
    ldh [hProbeY] a
    inc e                               -- X byte
    ld a [de]
    call ShotProbe
    jr c ".hitObjects"
    ld a [hl]                           -- bounce down
    and a (0xFF .^. (SHOT_UP .|. SHOT_DOWN))
    or a SHOT_DOWN
    ld [hl] a
    label ".hitObjects"
    pop bc
    pop de
    pop hl
    call ShotHitsObjects
    jr ".next"
    label ".down"
    ld a [de]
    inc a
    inc a
    ld [de] a
    cp a 0xA8                           -- bottom edge
    jr nc ".end"
    add a 0x04
    ldh [hProbeY] a
    inc e
    ld a [de]
    call ShotProbe
    jr c ".hitObjects"
    ld a [hl]                           -- bounce up
    and a (0xFF .^. (SHOT_UP .|. SHOT_DOWN))
    or a SHOT_UP
    ld [hl] a
    jr ".hitObjects"
    label ".left"
    ld a [de]
    dec a
    dec a
    ld [de] a
    cp a 0x04                           -- left edge
    jr c ".end"
    sub a 0x02                          -- 2 px ahead
    push af
    dec e
    ld a [de]
    ldh [hProbeY] a
    pop af
    call ShotProbe
    jr c ".vertical"
    ld a [hl]                           -- bounce to the right
    and a (0xFF .^. (SHOT_RIGHT .|. SHOT_LEFT))
    or a SHOT_RIGHT
    ld [hl] a
    jr ".vertical"

-- May a shot go on at this point? A coin there is taken on foot, and ignored in a vehicle; blocks may break
-- (ShotBreaksBlock).
-- In: A = screen X, hProbeY = Y. Out: carry set = free. Clobbers A, B.
-- Trap: the last comparison also serves the coin paths, where A is not a tile: a pending BLOCK_REQ_COIN makes the ball
-- bounce off the coin.
shotProbe :: Asm ()
shotProbe = do
    label ShotProbe
    ld b a
    ldh a [hScrollX]
    add a b
    ldh [hProbeX] a
    push de
    push hl
    call ReadTileAtProbe
    cp a TILE_COIN
    jr nz ".testBlocks"
    ldh a [hGameState]
    cp a GS_VEHICLE
    jr z ".done"                        -- A = GS_VEHICLE, below TILE_SOLID_MIN: free
    push hl
    pop de
    ld hl hBlockRequest
    ld a [hl]
    and a a
    jr nz ".done"                       -- A = the pending request
    ld [hl] BLOCK_REQ_COIN
    inc l
    ld [hl] d
    inc l
    ld [hl] e
    ld a SFX_COIN                       -- also below TILE_SOLID_MIN: free
    ld [wSfxRequest] a
    label ".testBlocks"
    cp a TILE_PLAIN_BLOCK
    call z ShotBreaksBlock              -- A is kept: the block still stops the shot
    cp a TILE_DISGUISED_BLOCK
    call z ShotBreaksBlock
    label ".done"
    pop hl
    pop de
    cp a TILE_SOLID_MIN
    ret

-- Tests one shot, 4 px wide and 3 px high, against every object that is not a platform. A hit ends the shot, whether
-- the object is defeated (sound and points) or only loses a hit point; objects that do not react let it through.
-- In: DE = X byte of the shot's sprite entry. Keeps BC, DE, HL.
shotHitsObjects :: Asm ()
shotHitsObjects = do
    label ShotHitsObjects
    push hl
    push de
    push bc
    ld b OBJ_SLOTS
    ld hl wObjSlots
    label ".slot"
    ld a [hl]
    cp a OBJT_FREE
    jr nz ".test"
    label ".next"
    push de
    ld de OBJ_SLOT_SIZE
    add hl de
    pop de
    dec b
    jr nz ".slot"
    pop bc
    pop de
    pop hl
    ret
    label ".skip"
    pop hl
    pop de
    pop bc
    jr ".next"
    label ".test"
    push bc
    push de
    push hl
    ld bc OBJ_SIZE
    add hl bc
    bit 7 [hl]
    jr nz ".skip"
    ld c [hl]                           -- for Overlap
    inc l                               -- OBJ_CLASS
    inc l
    ld a [hl]
    ldh [hContactClass] a
    ld a [de]
    ldh [hBoxLeft] a
    add a 0x04
    ldh [hBoxRight] a
    dec e                               -- Y byte
    ld a [de]
    ldh [hBoxTop] a
    ld a [de]
    add a 0x03
    ldh [hBoxBottom] a
    pop hl                              -- the slot
    push hl
    call Overlap
    and a a
    jr z ".skip"
    dec l                               -- back to the slot start
    dec l
    dec l
    call PointsForObject
    push de
    ldh a [hGameState]
    cp a GS_VEHICLE
    jr nz ".onFoot"
    call ObjectHitByVehicleShot
    jr ".answer"
    label ".onFoot"
    call ObjectHitBySuperball
    label ".answer"
    pop de
    and a a                             -- 0: no reaction, $FE: hit point lost, $FF: defeated
    jr z ".skip"
    push af
    ld a [de]                           -- points 8 px above the shot
    sub a 0x08
    ldh [hPopupY] a
    inc e
    ld a [de]
    ldh [hPopupX] a
    pop af
    cp a 0xFF
    jr nz ".endShot"
    ld a SFX_STOMP
    ld [wSfxRequest] a
    ldh a [hObjPoints]
    ldh [hPopupValue] a
    label ".endShot"
    xor a a
    ld [de] a                           -- X := 0 ...
    dec e
    ld [de] a                           -- ... and Y := 0: off the screen
    ld hl (hShotFlags + 2)              -- sprite entry 2, 1 or 0?
    bit 3 e
    jr nz ".clearFlag"
    dec l
    bit 2 e
    jr nz ".clearFlag"
    dec l
    label ".clearFlag"
    ld [hl] a
    jr ".skip"

-- A vehicle's shot meets a plain or disguised block: the block breaks into four pieces for 50 points and its item, if
-- any, comes out. Nothing happens on foot, or while a request is pending.
-- In: A = tile id, HL = its map address, hProbeY / hBoxBottom = Y and X of the pieces, hObjY / hObjX = place of the
-- item (VehicleShots sets the last three). Keeps every register.
shotBreaksBlock :: Asm ()
shotBreaksBlock = do
    label ShotBreaksBlock
    push hl
    push bc
    push de
    push af
    ldh a [hGameState]
    cp a GS_VEHICLE
    jr nz ".done"
    push hl
    pop de
    ld hl hBlockRequest
    ld a [hl]
    and a a
    jr nz ".done"
    ld [hl] BLOCK_REQ_ERASE
    inc l
    ld [hl] d                           -- the address is stored high byte first
    inc l
    ld [hl] e
    pop af
    push af
    cp a TILE_DISGUISED_BLOCK
    jr nz ".pieces"
    ld a d                              -- its content byte is the item type
    add a SHADOW_PAGES
    ld d a
    ld a [de]
    and a a
    jr z ".pieces"
    call SpawnItem
    label ".pieces"
    ld hl wRecord1                      -- the pieces, as in BreakBlock
    ld de 16
    ld b 0x04
    label ".debris"
    push hl
    ld [hl] 0x00                        -- shown
    inc l
    ldh a [hProbeY]
    add a 0x00                          -- (no offset)
    ld [hl] a
    inc l
    ldh a [hBoxBottom]                  -- the shot's X, left here by VehicleShots
    add a 0x00
    ld [hl] a
    inc l
    inc l
    inc l
    inc l
    inc l
    ld [hl] JUMP_RISING
    inc l
    ld [hl] 0x07
    pop hl
    add hl de
    dec b
    jr nz ".debris"
    ld hl (wRecord2 + REC_X)            -- pieces 2 and 4 fly to the left
    ld a [hl]
    sub a 0x04
    ld [hl] a
    ld hl (wRecord4 + REC_X)
    ld a [hl]
    sub a 0x04
    ld [hl] a
    ld hl (wRecord3 + REC_ARC_INDEX)
    ld [hl] 0x0B                        -- pieces 3 and 4 fall sooner
    ld hl (wRecord4 + REC_ARC_INDEX)
    ld [hl] 0x0B
    ldh a [hScrollX]
    ldh [hRecordsScrollX] a
    ld de 0x0050                        -- 50 points (BCD)
    call AddScore
    ld a NOISE_BREAK
    ld [wNoiseSfxRequest] a
    label ".done"
    pop af
    pop de
    pop bc
    pop hl
    ret

-- During a demo, puts the real pad byte back into hJoyHeld, which DemoPlayback had replaced. InLevel calls it only
-- while the multi-coin timer runs; purpose there unknown.
-- Clobbers A only.
restoreRealPad :: Asm ()
restoreRealPad = do
    label RestoreRealPad
    ldh a [hAttract]
    and a a
    ret z
    ld a [wRealJoyHeld]
    ldh [hJoyHeld] a
    ret
