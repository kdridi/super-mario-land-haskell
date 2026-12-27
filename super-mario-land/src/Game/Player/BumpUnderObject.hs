{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.BumpUnderObject where

import Game.Common

source :: Source
source = sourceFile "player/bump_under_object"
    [ section "Bump Under Objects" ROM0
        [ bumpUnderObjects
        ]
    ]

-- SECTION "Bump Under Objects"

-- Knocks the objects that stand on the block the player has just bumped, and shows their points. Called every frame;
-- acts during the whole bounce (or break) of a block.
-- The test uses the player's position, not the block's: the object must be 14 to 20 px above his Y and overlap him
-- within 6 px on each side. Platforms are left alone. Clobbers everything.
-- Trap: an object width of 0 would run .width 256 times.
bumpUnderObjects :: Asm ()
bumpUnderObjects = do
    label BumpUnderObjects
    ldh a [hBlockRequest]
    and a a
    ret z
    cp a BLOCK_REQ_COIN                 -- no block was bumped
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
    bit 7 [hl]                          -- a platform
    jr nz ".skip"
    ld c [hl]
    inc l
    inc l
    ld a [hl]
    ldh [hContactClass] a
    pop hl
    push hl
    inc l                               -- OBJ_Y
    inc l
    ld b [hl]
    ld a [wPlayerY]
    sub a b
    jr c ".skip"                        -- the object is below
    ld b a
    ld a 0x14
    sub a b
    jr c ".skip"                        -- more than 20 px above: no
    cp a 0x07
    jr nc ".skip"                       -- less than 14 px above: no
    inc l                               -- on to OBJ_X
    ld a c                              -- width in tiles
    and a 0x70
    swap a
    ld c a
    ld a [hl]
    label ".width"
    add a 0x08
    dec c
    jr nz ".width"
    ld c a                              -- C = right edge + 1, B = left edge
    ld b [hl]
    ld a [wPlayerX]                     -- the player's left side
    sub a 0x06
    sub a c
    jr nc ".skip"
    ld a [wPlayerX]                     -- his right side
    add a 0x06
    sub a b
    jr c ".skip"
    dec l                               -- back to the slot start
    dec l
    dec l
    push de
    call PointsForObject
    call ObjectBumped
    pop de
    and a a
    jr z ".skip"                        -- the type does not react (EV_NONE)
    ld a [wPlayerX]                     -- points above the player
    add a (-4)
    ldh [hPopupX] a
    ld a [wPlayerY]
    sub a 0x10
    ldh [hPopupY] a
    ldh a [hObjPoints]
    ldh [hPopupValue] a
    label ".skip"
    pop hl
    pop bc
    jp ".next"
