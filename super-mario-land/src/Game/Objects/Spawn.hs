{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Objects.Spawn where

import Game.Common

-- Names used only in this module
pattern Spawn_Common = Sym "Spawn_Common"

source :: Source
source = sourceFile "objects/spawn"
    [ section "Spawn Child" ROM0
        [ spawnChild
        , spawnFromList
        , spawn_Common
        , spawnItem
        ]
    ]

-- SECTION "Spawn Child"

-- Creation of objects: by a script, by the enemy list of the level, or out of a block. The first two use the lowest free
-- slot of 0-8; when all are taken, the object is simply not created. Slot 9 is kept for the item of a block.

-- Creates an object at the place of the object in hObj, with the same picture.
-- In:    wScriptOperand = type, or OBJT_FREE for none; hObj = parent
-- Trap:  hObj then holds the child: the caller must have saved the parent.
spawnChild :: Asm ()
spawnChild = do
    label SpawnChild
    ld a [wScriptOperand]
    ldh [hObj] a
    cp a OBJT_FREE
    ret z
    ld d 0x00
    ld e a
    rlca                                -- DE = 3 * type
    add a e
    rl d
    ld e a
    ld hl ObjTypeTable
    add hl de
    ld a [hli]
    ldh [hObjEdge] a
    jr Spawn_Common

-- Creates an object of the level. The objects marked LIST_HARD_ONLY wait until the game has been completed once.
-- In:    HL = address of the type byte; hObjY, hObjX = position
spawnFromList :: Asm ()
spawnFromList = do
    label SpawnFromList
    ldh a [hCompletions]
    and a a
    jr nz ".type"
    bit 7 [hl]                          -- LIST_HARD_ONLY
    ret nz
    label ".type"
    ld a [hl]
    and a (0xFF .^. LIST_HARD_ONLY)
    ldh [hObj] a
    ld d 0x00
    ld e a
    rlca
    add a e
    rl d
    ld e a
    ld hl ObjTypeTable
    add hl de
    ld a [hl]
    ldh [hObjEdge] a

-- Fills the other fields of hObj from the type table and stores it in a free slot. SONG_BOSS starts with a PTS_5000 object.
spawn_Common :: Asm ()
spawn_Common = do
    label Spawn_Common
    xor a a
    ldh [hObjScriptPos] a
    ldh [hObjDir] a
    ldh [hObjRepeat] a
    ldh [hObjSpeed] a
    ldh [hObjCarry] a
    ldh a [hObj]
    ld d 0x00
    ld e a
    rlca
    add a e
    rl d
    ld e a
    ld hl ObjTypeTable
    add hl de
    inc hl
    ld a [hli]
    ldh [hObjSize] a
    ld a [hl]
    ldh [hObjClass] a
    cp a PTS_5000
    jr c ".findSlot"
    ld a SONG_BOSS
    ld [wSongRequest] a
    label ".findSlot"
    ld de OBJ_SLOT_SIZE
    ld b 0x00
    ld hl wObjSlots
    label ".nextSlot"
    ld a [hl]
    inc a                               -- OBJT_FREE + 1 = 0
    jr z ".store"
    inc b
    add hl de
    ld a l
    cp a (low wItemSlot)
    jr nz ".nextSlot"
    ret
    label ".store"
    ld a b
    call SaveSlot
    ret

-- Puts an item in slot 9, on the row of tiles of its block.
-- In:    A = type; hObjY, hObjX = position
spawnItem :: Asm ()
spawnItem = do
    label SpawnItem
    ld hl wItemSlot
    ld [hl] a
    ldh a [hObjY]
    and a 0xF8
    add a 0x07                          -- last line of the row
    ld [wItemSlot + OBJ_Y] a
    ldh a [hObjX]
    ld [wItemSlot + OBJ_X] a
    call InitObject
    ld a SFX_ITEM_OUT
    ld [wSfxRequest] a
    ret
