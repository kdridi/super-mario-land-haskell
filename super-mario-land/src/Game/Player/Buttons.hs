{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Buttons where

import Game.Common

-- Names used only in this module
pattern CutJump = Sym "CutJump"
pattern ChooseRunMode = Sym "ChooseRunMode"
pattern FireShot = Sym "FireShot"
pattern DownPressed = Sym "DownPressed"
pattern VehicleButtons = Sym "VehicleButtons"

source :: Source
source = sourceFile "player/buttons"
    [ section "Player Buttons" ROMX
        [ cutJump
        , chooseRunMode
        , playerButtons
        , fireShot
        , downPressed
        , vehicleButtons
        ]
    ]

-- SECTION "Player Buttons"

-- Buttons A and B: jumping, running pace and shooting; also the shots of the vehicles. PlayerButtons is the entry
-- point; the two fragments placed before it belong to it and jump back into it. Everywhere in these three pieces A =
-- hJoyHeld, B = hJoyPressed and DE = wPlayerJumpState on entry.

-- A released while rising: the jump index moves on to the small steps near the top of the arc, so a short press gives
-- a low jump. The index is saved for ResumeCutArc, which makes the fall as short as the rise. Too late from
-- ARC_CUT_INDEX on.
cutJump :: Asm ()
cutJump = do
    label CutJump
    inc e                               -- REC_ARC_INDEX
    ld a [de]
    cp a ARC_CUT_INDEX
    jr nc "PlayerButtons.edges"
    inc e                               -- REC_ARC_RESUME
    dec a
    ld [de] a
    dec e                               -- REC_ARC_INDEX
    ld a ARC_CUT_INDEX
    ld [de] a
    jr "PlayerButtons.edges"

-- B held: on the ground, choose the pace from the speed. In the air the pace does not change.
chooseRunMode :: Asm ()
chooseRunMode = do
    label ChooseRunMode
    push af
    ld a [de]
    and a a
    jr nz ".bDone"                      -- in the air
    ld a [wPlayerSpeed]
    cp a 0x03                           -- fast enough to run
    ld a RUN_MODE_WALK
    jr c ".setRunMode"
    ld a RUN_MODE_RUN
    label ".setRunMode"
    ld [wPlayerRunMode] a
    label ".bDone"
    pop af
    jr "PlayerButtons.testA"

-- Reads the buttons of the frame (real or demo pad) and starts jumps and shots. Vehicle levels: see VehicleButtons.
-- Clobbers everything.
playerButtons :: Asm ()
playerButtons = do
    label PlayerButtons
    ldh a [hGameState]
    cp a GS_VEHICLE
    jp z VehicleButtons
    ld de wPlayerJumpState
    ldh a [hJoyPressed]
    ld b a
    ldh a [hJoyHeld]
    bit JOY_B a
    jr nz ChooseRunMode
    push af
    ld a [wPlayerRunMode]
    cp a RUN_MODE_RUN
    jr nz ".noB"
    ld a RUN_MODE_WALK
    ld [wPlayerRunMode] a
    label ".noB"
    pop af
    label ".testA"
    bit JOY_A a
    jr nz ".aHeld"
    ld a [de]
    cp a JUMP_RISING
    jr z CutJump
    label ".edges"
    bit JOY_DOWN b
    jp nz DownPressed
    label ".testFire"
    bit JOY_B b
    jr nz ".fire"
    ret
    label ".aHeld"
    ld a [de]
    and a a
    jr nz ".edges"                      -- already in the air
    ld hl wPlayerOnGround
    ld a [hl]
    and a a
    jr z ".edges"                       -- falling
    bit JOY_A b
    jr z ".edges"                       -- A must be a new press
    ld [hl] 0x00
    ld hl wPlayerAnim
    push hl                             -- (popped below without being used)
    ld a [hl]
    cp a ANIM_CROUCH                    -- crouching: keep the pose and the pace
    jr z ".jumpSound"
    and a 0xF0
    or a 0x04                           -- pose 4 = jump
    ld [hl] a
    ld a [wPlayerRunMode]
    cp a RUN_MODE_RUN                   -- running: the arc starts at index 0, higher
    jr z ".jumpMomentum"
    ld a RUN_MODE_WALK
    ld [wPlayerRunMode] a
    ld [wPlayerArcIndex] a              -- the same value 2 is also the start of the arc
    label ".jumpMomentum"
    ld hl wPlayerSpeed
    ld [hl] JUMP_AIR_MOMENTUM
    label ".jumpSound"
    ld hl wSfxRequest
    ld [hl] SFX_JUMP
    ld a JUMP_RISING
    ld [de] a
    pop hl
    jr ".edges"
    label ".fire"
    ld hl wPlayerSpeed                  -- firing at full speed stops the run (not in a demo)
    ld a [hl]
    cp a SPEED_INDEX_MAX
    jr nz FireShot
    ldh a [hAttract]
    and a a
    jr nz FireShot
    ld [hl] 0x00

-- Fires a shot when a slot is free: three slots in a vehicle, one on foot, and there only with the fire power.
fireShot :: Asm ()
fireShot = do
    label FireShot
    ldh a [hGameState]
    cp a GS_VEHICLE
    ld b 0x03
    jr z ".findSlot"
    ldh a [hFirePower]
    and a a
    ret z
    ld b 0x01
    label ".findSlot"
    ld hl hShotFlags                    -- sprite entries 0-2 go with the three flag bytes
    ld de wOAMBuffer
    label ".nextSlot"
    ld a [hli]
    and a a
    jr z ".place"
    inc e
    inc e
    inc e
    inc e
    dec b
    jr nz ".nextSlot"
    ret                                 -- all slots busy
    label ".place"
    -- the shot starts 2 px above the player, 2 px to the right of his X, or 8 px to the left when he faces left
    push hl
    ld hl wPlayerFlip
    ld b [hl]
    ld hl wPlayerY
    ld a [hli]
    add a (-2)
    ld [de] a
    inc e
    ld c 0x02
    bit 5 b
    jr z ".setX"
    ld c (-8)
    label ".setX"
    ld a [hli]
    add a c
    ld [de] a
    ld c 0x60                           -- shot on foot
    inc e
    ldh a [hGameState]
    cp a GS_VEHICLE
    jr nz ".setTile"
    ld c 0x7A                           -- shot of the submarine
    ldh a [hLevelIndex]
    cp a LEVEL_INDEX_4_3
    jr nz ".setTile"
    ld c 0x6E                           -- shot of the plane
    label ".setTile"
    ld a c
    ld [de] a
    inc e
    xor a a
    ld [de] a
    pop hl
    dec l                               -- the free flag byte
    ld c (SHOT_LEFT .|. SHOT_DOWN)      -- it always starts downwards
    bit 5 b
    jr nz ".setFlags"
    ld c (SHOT_RIGHT .|. SHOT_DOWN)
    label ".setFlags"
    ld [hl] c
    ld hl wSfxRequest
    ld [hl] SFX_FIRE
    ld a AUTO_FIRE_DELAY
    ld [wAutoFireDelay] a
    ld a 0xFF                           -- about 4 seconds of flight
    ld [wShotBudget] a
    ret

-- Down newly pressed: refreshes the speed counter. The ground code brings $20 back to SPEED_INDEX_MAX in the same
-- frame, so nothing is seen on the ground; purpose unknown.
downPressed :: Asm ()
downPressed = do
    label DownPressed
    ld hl wPlayerSpeed
    ld [hl] 0x20
    jp "PlayerButtons.testFire"

-- Vehicle levels: a new press of A or B fires; A held fires again every AUTO_FIRE_DELAY + 1 frames.
vehicleButtons :: Asm ()
vehicleButtons = do
    label VehicleButtons
    ldh a [hJoyPressed]
    and a (PAD_A .|. PAD_B)
    jr nz FireShot
    ldh a [hJoyHeld]
    bit JOY_A a
    ret z
    ld hl wAutoFireDelay
    ld a [hl]
    and a a
    jp z FireShot
    dec [hl]
    ret
