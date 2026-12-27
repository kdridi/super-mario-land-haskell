{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Momentum where

import Game.Common

-- Names used only in this module
pattern MoveRight = Sym "MoveRight"
pattern LeftHeld = Sym "LeftHeld"
pattern StartSkid = Sym "StartSkid"
pattern GoLeft = Sym "GoLeft"
pattern GetWalkStep = Sym "GetWalkStep"
pattern WalkStepTable = Sym "WalkStepTable"

source :: Source
source = sourceFile "player/momentum"
    [ section "Player Momentum" ROM0
        [ playerMomentum
        , moveRight
        , leftHeld
        , startSkid
        , goLeft
        ]
    , section "Walk Step" ROM0
        [ getWalkStep
        , walkStepTable
        ]
    ]

-- SECTION "Player Momentum"

-- The horizontal move of the player: speeding up, coasting, skidding, crouching, and scrolling the level.
-- wPlayerSpeed counts up to SPEED_INDEX_MAX while a direction is held and down again once it is released.
-- wPlayerMoveDir holds the pad bit of the direction, so that coasting is a replay of the last button: the stored bit
-- goes through the same dispatch as a real press. The handlers read hJoyHeld again to tell the two apart: a replay
-- moves the player but does not speed him up.
-- A jump sets wPlayerSpeed to JUMP_AIR_MOMENTUM, so the direction lasts through the jump, even with nothing held.

-- One frame of horizontal movement; the last part of MovePlayer. Clobbers everything.
playerMomentum :: Asm ()
playerMomentum = do
    label PlayerMomentum
    ld hl wPlayerMoveDir
    ld a [hl]
    cp a MOVE_DIR_SKID
    jr nz ".input"
    dec l                               -- wPlayerSpeed: frames of skid left
    ld a [hl]
    and a a
    jr nz ".skidStep"
    inc l
    ld [hl] 0x00                        -- no direction
    jr ".standFrame"
    label ".skidStep"
    dec [hl]
    ret
    label ".input"
    ld hl wPlayerSpeed
    ld a [hli]
    cp a SPEED_INDEX_MAX
    jr nz ".buttons"
    inc l                               -- wPlayerRunMode
    ld a [hl]
    and a a
    jr nz ".buttons"
    ld [hl] RUN_MODE_WALK
    label ".buttons"
    ld de wPlayerJumpState              -- kept for the handlers below
    ldh a [hJoyHeld]
    bit JOY_DOWN a
    jr nz ".down"
    label ".dispatch"
    bit JOY_RIGHT a
    jr nz ".right"
    bit JOY_LEFT a
    jp nz LeftHeld
    label ".released"
    ld hl wPlayerSpeed
    ld a [hl]
    and a a
    jr z ".stopped"
    xor a a                             -- coasting is slow
    ld [wPlayerRunMode] a
    dec [hl]
    inc l
    ld a [hl]                           -- the stored direction, as if it were held
    jr ".dispatch"
    label ".stopped"
    inc l                               -- wPlayerMoveDir
    ld [hl] 0x00
    ld a [de]                           -- in the air: keep the pose
    and a a
    ret nz
    label ".standFrame"
    ld a [wPlayerJumpState]
    and a a
    ret nz
    ld hl wPlayerAnim
    ld a [hl]
    and a 0xF0                          -- standing pose
    ld [hl] a
    ld a 0x01
    ld [wPlayerMoveTimer] a
    xor a a
    ld [wPlayerRunMode] a
    ret
    label ".down"
    push af
    ldh a [hPower]
    cp a POWER_BIG
    jr nz ".keepMoving"
    ld a [de]
    and a a
    jr nz ".keepMoving"                 -- in the air
    ld a ANIM_CROUCH
    ld [wPlayerAnim] a
    ldh a [hJoyHeld]
    and a (PAD_RIGHT .|. PAD_LEFT)      -- a direction held while crouching stops the player at once
    jr nz ".crouchStop"
    ld a [wPlayerSpeed]
    and a a
    jr z ".crouchStop"
    label ".keepMoving"
    pop af                              -- no direction held: he slides until the speed is used up
    jr ".dispatch"
    label ".crouchStop"
    xor a a
    ld [wPlayerSpeed] a
    pop af
    ret
    label ".right"
    ld hl wPlayerMoveDir
    ld a [hl]
    cp a PAD_LEFT
    jr nz ".goRight"
    jp StartSkid
    label ".goRight"
    ld hl wPlayerFlip
    ld [hl] 0x00
    call WallProbe
    and a a
    ret nz                              -- blocked
    ldh a [hJoyHeld]
    bit JOY_RIGHT a
    jr z MoveRight                      -- coasting
    ld a [wPlayerAnim]
    cp a ANIM_CROUCH
    jr nz ".speedUp"
    ld a [wPlayerAnim]
    and a 0xF0
    or a 0x01
    ld [wPlayerAnim] a
    label ".speedUp"
    ld hl wPlayerSpeed
    ld a [hl]
    cp a SPEED_INDEX_MAX
    jr z MoveRight
    inc [hl]
    inc l
    ld [hl] PAD_RIGHT
    -- falls through
    assert (here .==. MoveRight)

-- Moves the player right by one step. The level scrolls instead once he is at CAMERA_LOCK_X, except in a pipe room and
-- after the end of the level data; there he walks on, and leaving the screen on the right ends the level. The level
-- never scrolls back.
-- On a scroll, everything held in screen coordinates is shifted left by the same step.
moveRight :: Asm ()
moveRight = do
    label MoveRight
    ld hl wPlayerX
    ldh a [hInRoom]
    and a a
    jr nz ".player"
    ld a [wPastLevelEnd]
    cp a PAST_END_STOP
    jr c ".camera"
    ldh a [hScrollX]                    -- the scroll goes on until it is 0-3 px past a multiple of 16
    and a 0x0C
    jr z ".player"
    label ".camera"
    ld a CAMERA_LOCK_X
    cp a [hl]
    jr nc ".player"
    call GetWalkStep
    ld b a
    ld hl hScrollX
    add a [hl]
    ld [hl] a
    call ShiftSprites
    call ScrollObjects
    ld hl (wOAMBuffer + 4 * 0 + 1)      -- X of the three shots
    ld de 4
    ld c 0x03
    label ".shift3"
    ld a [hl]
    sub a b
    ld [hl] a
    add hl de
    dec c
    jr nz ".shift3"
    label ".done"
    ld hl wPlayerMoveTimer
    inc [hl]                            -- walk tick
    ret
    label ".player"
    call GetWalkStep
    add a [hl]
    ld [hl] a
    ldh a [hGameState]
    cp a GS_VEHICLE
    jr z ".done"
    ld a [wPastLevelEnd]
    and a a
    jr z ".done"
    ldh a [hScrollX]
    and a 0xFC
    ldh [hScrollX] a
    ld a [hl]
    cp a 0xA0                           -- off the screen on the right
    jr c ".done"
    jp LevelEndTouch

-- Left held, or coasting to the left. Falls into StartSkid when the player was moving right.
leftHeld :: Asm ()
leftHeld = do
    label LeftHeld
    ld hl wPlayerMoveDir
    ld a [hl]
    cp a PAD_RIGHT
    jr nz GoLeft

-- The direction was reversed: starts a skid, during which the player does not move.
-- In: HL = wPlayerMoveDir.
startSkid :: Asm ()
startSkid = do
    label StartSkid
    ld [hl] MOVE_DIR_SKID
    dec l
    ld [hl] 0x08                        -- 8 frames in the air; on the ground FloorLand cuts them to 6 at once
    ld a [wPlayerJumpState]
    and a a
    ret nz                              -- in the air: keep the pose
    ld hl wPlayerAnim
    ld a [hl]
    and a 0xF0
    or a 0x05                           -- skid pose
    ld [hl] a
    ld a 0x01
    ld [wPlayerMoveTimer] a
    ret

-- Moves the player left by one step, down to X = $0F: the level does not scroll back.
goLeft :: Asm ()
goLeft = do
    label GoLeft
    ld hl wPlayerFlip
    ld [hl] OAMF_XFLIP
    call WallProbe
    and a a
    ret nz                              -- blocked
    ld hl wPlayerX
    ld a [hl]
    cp a 0x0F
    jr c ".done"
    push hl
    ldh a [hJoyHeld]
    bit JOY_LEFT a
    jr z ".move"                        -- coasting
    ld a [wPlayerAnim]
    cp a ANIM_CROUCH
    jr nz ".speedUp"
    ld a [wPlayerAnim]
    and a 0xF0
    or a 0x01
    ld [wPlayerAnim] a
    label ".speedUp"
    ld hl wPlayerSpeed
    ld a [hl]
    cp a SPEED_INDEX_MAX
    jr z ".move"
    inc [hl]
    inc l
    ld [hl] PAD_LEFT
    label ".move"
    pop hl
    call GetWalkStep
    cpl
    inc a
    add a [hl]
    ld [hl] a
    label ".done"
    ld hl wPlayerMoveTimer
    dec [hl]                            -- walk tick, backwards
    ret

-- SECTION "Walk Step"

-- Out: A = horizontal step of this frame, in px. Keeps BC, DE, HL.
-- Trap: every call flips the toggle between the two steps of the pace, so a second call in a frame breaks the
-- alternation.
getWalkStep :: Asm ()
getWalkStep = do
    label GetWalkStep
    push de
    push hl
    ld hl WalkStepTable
    ld a [wPlayerRunMode]
    ld e a
    ld d 0x00
    ld a [wPlayerStepToggle]
    xor a 0x01
    ld [wPlayerStepToggle] a
    add a e
    ld e a
    add hl de
    ld a [hl]
    pop hl
    pop de
    ret

-- Two steps per value of wPlayerRunMode, used in turn.
walkStepTable :: Asm ()
walkStepTable = do
    label WalkStepTable
    db [0x00, 0x01]                     -- 0: starting or coasting, 0.5 px per frame
    db [0x01, 0x01]                     -- RUN_MODE_WALK: 1 px per frame
    db [0x01, 0x02]                     -- RUN_MODE_RUN: 1.5 px per frame
