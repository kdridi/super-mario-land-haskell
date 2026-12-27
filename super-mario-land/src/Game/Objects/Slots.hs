{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Objects.Slots where

import Game.Common

source :: Source
source = sourceFile "objects/slots"
    [ section "Scroll Objects" ROM0
        [ scrollObjects
        , initObject
        , loadSlot
        , loadSlot_fromHL
        , saveSlot
        , saveSlot_toHL
        ]
    ]

-- SECTION "Scroll Objects"

-- Object slots: ten records of 16 bytes at wObjSlots. The code works on hObj, a copy of bytes 0-12 of a slot. The positions
-- are positions on the screen, so every scroll moves the objects.

-- Moves every object to the left when the screen scrolls. The free slots move too, which does no harm.
-- In:    B = pixels scrolled
-- Keeps: BC, DE, HL
scrollObjects :: Asm ()
scrollObjects = do
    label ScrollObjects
    ld a b
    and a a
    ret z
    ldh a [hObjX]
    sub a b
    ldh [hObjX] a
    push hl
    push de
    ld hl (wObjSlots + OBJ_X)
    ld de OBJ_SLOT_SIZE
    label ".slot"
    ld a [hl]
    sub a b
    ld [hl] a
    add hl de
    ld a l
    cp a (OBJ_SLOTS * OBJ_SLOT_SIZE)
    jr c ".slot"
    pop de
    pop hl
    ret

-- Gives an object the start values of its type: OBJ_EDGE, OBJ_SIZE and OBJ_CLASS from ObjTypeTable, script at the start, no
-- speed. Position, direction and picture are kept.
-- In:    HL = slot or hObj, with the type in byte 0
-- Out:   HL = slot + OBJ_CLASS
initObject :: Asm ()
initObject = do
    label InitObject
    push hl
    ld a [hl]
    ld d 0x00
    ld e a
    rlca                                -- DE = 3 * type
    add a e
    rl d
    ld e a
    ld hl ObjTypeTable
    add hl de
    ld a [hli]                          -- OBJ_EDGE
    ld b a
    ld a [hli]                          -- OBJ_SIZE
    ld d a
    ld a [hl]                           -- OBJ_CLASS
    pop hl
    inc hl
    inc hl
    inc hl
    inc hl
    ld [hl] 0x00                        -- OBJ_SCRIPT_POS
    inc hl
    inc hl
    inc hl
    ld [hl] b                           -- OBJ_EDGE
    inc hl
    ld [hl] 0x00                        -- OBJ_REPEAT
    inc hl
    ld [hl] 0x00                        -- OBJ_SPEED
    inc hl
    ld [hl] d                           -- OBJ_SIZE
    inc hl
    inc hl
    ld [hl] a                           -- OBJ_CLASS
    ret

-- Copies a slot to hObj.
-- In:    A = slot number; OBJ_SLOTS is the spare record behind the ten slots
loadSlot :: Asm ()
loadSlot = do
    label LoadSlot
    swap a                              -- * OBJ_SLOT_SIZE
    ld hl wObjSlots
    ld l a

-- The same with the address of the slot.
-- In:    HL = slot
-- Keeps: C
loadSlot_fromHL :: Asm ()
loadSlot_fromHL = do
    label LoadSlot_fromHL
    ld de hObj
    ld b (OBJ_CLASS + 1)
    label ".loop"
    ld a [hli]
    ld [de] a
    inc de
    dec b
    jr nz ".loop"
    ret

-- Copies hObj back to a slot.
-- In:    A = slot number, as for LoadSlot
saveSlot :: Asm ()
saveSlot = do
    label SaveSlot
    swap a
    ld hl wObjSlots
    ld l a

-- The same with the address of the slot.
-- In:    HL = slot
-- Keeps: C
saveSlot_toHL :: Asm ()
saveSlot_toHL = do
    label SaveSlot_toHL
    ld de hObj
    ld b (OBJ_CLASS + 1)
    label ".loop"
    ld a [de]
    ld [hli] a
    inc de
    dec b
    jr nz ".loop"
    ret
