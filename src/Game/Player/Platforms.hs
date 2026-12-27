{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Platforms where

import Game.Common

source :: Source
source = sourceFile "player/platforms"
    [ section "Stand On Objects" ROM0
        [ standOnObjects
        ]
    ]

-- SECTION "Stand On Objects"

-- Lets the player land on platforms, the objects with SIZE_PLATFORM set. He lands when his feet are 0 to 6 px above
-- the top and he is over the object, with a margin of 3 px on each side. Skipped while a jump rises; at most one
-- landing per frame.
-- A landing is that of FloorLand, plus the `stomped` event, which for a platform means `stood on` (it may start to
-- fall). OBJ_CARRY makes the object take the player along; it lasts one frame and is set again here.
-- Clobbers everything.
standOnObjects :: Asm ()
standOnObjects = do
    label StandOnObjects
    ld a [wPlayerJumpState]
    cp a JUMP_RISING
    ret z
    ld de OBJ_SLOT_SIZE
    ld b OBJ_SLOTS
    ld hl wObjSlots
    label ".slot"
    ld a [hl]
    cp a OBJT_FREE
    jr nz ".test"
    label ".next"
    add hl de
    dec b
    jr nz ".slot"
    ret
    label ".test"
    push bc
    push hl
    ld bc OBJ_SIZE
    add hl bc
    bit 7 [hl]
    jp z ".skip"
    ld a [hl]
    and a 0x0F
    ldh [hBoxTop] a
    ld bc (OBJ_Y - OBJ_SIZE)
    add hl bc                           -- OBJ_Y
    ldh a [hBoxTop]
    ld b a
    ld a [hl]
    label ".top"
    dec b                               -- A = top of the object: Y - 8 * (height - 1)
    jr z ".topDone"
    sub a 0x08
    jr ".top"
    label ".topDone"
    ld c a
    ldh [hBoxTop] a
    ld a [wPlayerY]                     -- his feet
    add a 0x06
    ld b a
    ld a c
    sub a b
    cp a 0x07                           -- 0-6 px above the top
    jr nc ".skip"
    inc l                               -- OBJ_X
    ld a [wPlayerX]
    ld b a
    ld a [hl]
    sub a b
    jr c ".rightSide"                   -- the object starts left of him
    cp a 0x03
    jr nc ".skip"
    label ".rightSide"
    push hl                             -- B = right edge + 1
    inc l                               -- on to OBJ_SIZE
    inc l
    inc l
    inc l
    inc l
    inc l
    inc l
    ld a [hl]
    and a 0x70
    swap a
    ld b a
    pop hl
    ld a [hl]
    label ".width"
    add a 0x08
    dec b
    jr nz ".width"
    ld b a
    ld a [wPlayerX]
    sub a b
    jr c ".land"
    cp a 0x03
    jr nc ".skip"
    label ".land"
    dec l                               -- OBJ_Y
    ldh a [hBoxTop]
    sub a 0x0A                          -- his Y is 10 px above his feet's row
    ld [wPlayerY] a
    push hl
    dec l                               -- slot start
    dec l
    call ObjectStomped
    pop hl
    ld bc (OBJ_CARRY - OBJ_Y)
    add hl bc
    ld [hl] 0x01
    xor a a                             -- as in FloorLand
    ld hl wPlayerJumpState
    ld [hli] a
    ld [hli] a
    ld [hli] a
    ld [hl] 0x01                        -- wPlayerOnGround
    ld hl wPlayerSpeed
    ld a [hl]
    cp a (SPEED_INDEX_MAX + 1)
    jr c ".done"
    ld [hl] SPEED_INDEX_MAX
    label ".done"
    pop hl
    pop bc
    ret
    label ".skip"
    pop hl
    pop bc
    jp ".next"
