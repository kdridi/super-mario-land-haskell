{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Objects.Movement where

import Game.Common

source :: Source
source = sourceFile "objects/movement"
    [ section "Move Object" ROM0
        [ moveObject
        ]
    ]

-- SECTION "Move Object"

-- Makes one step of the object in hObj, horizontally then vertically, as told by its move byte (hObjMove) and its
-- directions (hObjDir). On each side the object first looks for an obstacle. If there is one, two bits of hObjEdge decide:
-- go through, turn, stay, or restart the script. The player moves along with an object he stands on.
--
-- The four directions are copies of the same block: .left is commented, the others differ by the probe, the sign and the
-- bits tested. Only .right can scroll the screen, with the rule of MoveRight (Game/Player/Momentum.hs).
--
-- Out:   hObjX, hObjY, hObjDir, hObjScriptPos, hObjRepeat; hObjCarry = 0, StandOnObjects sets it again in each frame
moveObject :: Asm ()
moveObject = do
    label MoveObject
    ldh a [hObjMove]
    and a 0x0F
    jp z ".y"
    ldh a [hObjDir]
    bit 0 a                             -- DIR_RIGHT
    jr nz ".right"
    call ObjProbeLeft
    jr nc ".leftBlocked"
    ldh a [hObjEdge]
    bit 0 a                             -- EDGE_LEDGE_TURN
    jr z ".leftStep"
    call ObjProbeBelowLeft
    jr c ".leftTurn"                    -- no ground there
    label ".leftStep"
    ldh a [hObjMove]
    and a 0x0F
    ld b a                              -- B = X step
    ldh a [hObjX]
    sub a b
    ldh [hObjX] a
    ldh a [hObjCarry]
    and a a
    jp z ".y"
    ld a [wPlayerFlip]
    ld c a                              -- C = facing of the player
    push bc
    ld a OAMF_XFLIP                     -- WallProbe looks where the player faces: make him face left
    ld [wPlayerFlip] a
    call WallProbe
    pop bc
    and a a                             -- a wall next to the player: he does not move
    jr nz ".leftCarryDone"
    ld a [wPlayerX]
    sub a b
    ld [wPlayerX] a
    cp a 0x0F                           -- left edge of the screen
    jr nc ".leftCarryDone"
    ld a 0x0F
    ld [wPlayerX] a
    label ".leftCarryDone"
    ld a c
    ld [wPlayerFlip] a
    jp ".y"
    label ".leftBlocked"
    ldh a [hObjEdge]
    and a (EDGE_SIDE_TURN .|. EDGE_SIDE_STOP)
    cp a 0x00
    jr z ".leftStep"                    -- no flag: walls do not stop it
    cp a EDGE_SIDE_TURN
    jr nz ".leftRestart"
    label ".leftTurn"
    ldh a [hObjDir]
    set 0 a
    ldh [hObjDir] a
    jp ".y"
    label ".leftRestart"
    cp a EDGE_SIDE_RESTART
    jp nz ".y"                          -- EDGE_SIDE_STOP
    xor a a
    ldh [hObjScriptPos] a
    ldh [hObjRepeat] a
    jp ".y"
    label ".right"
    call ObjProbeRight
    jr nc ".rightBlocked"
    ldh a [hObjEdge]
    bit 0 a
    jr z ".rightStep"
    call ObjProbeBelowRight
    jr c ".rightTurn"
    label ".rightStep"
    ldh a [hObjMove]
    and a 0x0F
    ld b a
    ldh a [hObjX]
    add a b
    ldh [hObjX] a
    ldh a [hObjCarry]
    and a a
    jr z ".y"
    ld a [wPlayerFlip]
    ld c a
    push bc
    xor a a                             -- face right
    ld [wPlayerFlip] a
    call WallProbe
    pop bc
    and a a
    jr nz ".rightCarryDone"             -- a wall next to the player: he does not move
    ld a [wPlayerX]
    add a b
    ld [wPlayerX] a
    cp a (CAMERA_LOCK_X + 1)            -- past the middle of the screen:
    jr c ".rightCarryDone"
    -- the screen scrolls instead, unless the end of the level is reached
    ld a [wPastLevelEnd]
    cp a PAST_END_STOP
    jr nc ".rightScrollEnd"
    label ".rightScroll"
    ld a [wPlayerX]                     -- the player stays in the middle, the rest goes to the scroll
    sub a CAMERA_LOCK_X
    ld b a
    ld a CAMERA_LOCK_X
    ld [wPlayerX] a
    ldh a [hScrollX]
    add a b
    ldh [hScrollX] a
    call ScrollObjects
    label ".rightCarryDone"
    ld a c
    ld [wPlayerFlip] a
    jr ".y"
    label ".rightScrollEnd"
    ldh a [hScrollX]                    -- scroll on only until bits 2 and 3 are clear
    and a 0x0C
    jr nz ".rightScroll"
    ldh a [hScrollX]
    and a 0xFC                          -- end of the scroll: the player walks on to the right
    ldh [hScrollX] a
    jr ".rightCarryDone"
    label ".rightBlocked"
    ldh a [hObjEdge]
    and a (EDGE_SIDE_TURN .|. EDGE_SIDE_STOP)
    cp a 0x00
    jr z ".rightStep"
    cp a EDGE_SIDE_TURN
    jr nz ".rightRestart"
    label ".rightTurn"
    ldh a [hObjDir]
    res 0 a
    ldh [hObjDir] a
    jr ".y"
    label ".rightRestart"
    cp a EDGE_SIDE_RESTART
    jr nz ".y"
    xor a a
    ldh [hObjScriptPos] a
    ldh [hObjRepeat] a
    label ".y"
    ldh a [hObjMove]
    and a 0xF0
    jp z ".end"
    ldh a [hObjDir]
    bit 1 a                             -- DIR_DOWN
    jr nz ".down"
    call ObjProbeAbove
    jr nc ".upBlocked"
    label ".upStep"
    ldh a [hObjMove]
    and a 0xF0
    swap a
    ld b a
    ldh a [hObjY]
    sub a b
    ldh [hObjY] a
    ldh a [hObjCarry]
    and a a
    jr z ".end"
    ld a [wPlayerY]
    sub a b                             -- no test for a ceiling above the player
    ld [wPlayerY] a
    jr ".end"
    label ".upBlocked"
    ldh a [hObjEdge]
    and a (EDGE_UP_TURN .|. EDGE_UP_STOP)
    cp a 0x00
    jr z ".upStep"
    cp a EDGE_UP_TURN
    jp nz ".upRestart"
    ldh a [hObjDir]
    set 1 a
    ldh [hObjDir] a
    jr ".end"
    label ".upRestart"
    cp a EDGE_UP_RESTART
    jr nz ".end"
    xor a a
    ldh [hObjScriptPos] a
    ldh [hObjRepeat] a
    jr ".end"
    label ".down"
    call ObjProbeBelow
    jr nc ".downBlocked"
    label ".downStep"
    ldh a [hObjMove]
    and a 0xF0
    swap a
    ld b a
    ldh a [hObjY]
    add a b
    ldh [hObjY] a
    ldh a [hObjCarry]
    and a a
    jr z ".end"
    ld a [wPlayerY]
    add a b
    ld [wPlayerY] a
    jr ".end"
    label ".downBlocked"
    ldh a [hObjEdge]
    and a (EDGE_DOWN_TURN .|. EDGE_DOWN_STOP)
    cp a 0x00
    jr z ".downStep"
    cp a EDGE_DOWN_TURN
    jr nz ".downRestart"
    ldh a [hObjDir]
    res 1 a
    ldh [hObjDir] a
    jr ".end"
    label ".downRestart"
    cp a EDGE_DOWN_RESTART
    jr nz ".end"
    xor a a
    ldh [hObjScriptPos] a
    ldh [hObjRepeat] a
    label ".end"
    xor a a
    ldh [hObjCarry] a
    ret
