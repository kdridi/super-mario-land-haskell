{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Objects.Placement where

import Game.Common

-- Names used only in this module
pattern EnemyListScan = Sym "EnemyListScan"

source :: Source
source = sourceFile "objects/placement"
    [ section "Level Objects Reset" ROM0
        [ levelObjectsReset
        , enemyListInit
        , objectsFrame
        , enemyListScan
        ]
    ]

-- SECTION "Level Objects Reset"

-- Appearance of the objects placed in the level. The enemy list of a level is generated from its Tiled map: records of 3
-- bytes sorted by position, ended by LIST_END.
--   byte 0  position in the level, in 16-pixel blocks
--   byte 1  bits 0-4 row, in tiles; bits 6-7 X inside the block, in units of 4 pixels
--   byte 2  type, plus LIST_HARD_ONLY
-- An object is created when the decoding of the level (wLevelBlock) passes its block, just right of the screen.

-- Prepares the objects at the start of a level: list, slots, animated background tile.
-- In:    hLevelIndex; the bank of the level is mapped
levelObjectsReset :: Asm ()
levelObjectsReset = do
    label LevelObjectsReset
    ld a RESTART_FIRST_BLOCK
    ld [wLevelBlock] a
    call EnemyListInit
    xor a a
    ld [wLevelWon] a
    ld hl AnimTileLevelFlags
    ldh a [hLevelIndex]
    ld d 0x00
    ld e a
    add hl de
    ld a [hl]
    ld [wAnimTileOn] a
    ret

-- Frees every slot and finds the first record of the enemy list from wLevelBlock on.
-- In:    hLevelIndex, wLevelBlock; the bank of the level is mapped
enemyListInit :: Asm ()
enemyListInit = do
    label EnemyListInit
    ld hl EnemyListTable_Bank2          -- the banks 1 and 3 have their table at the same address
    ldh a [hLevelIndex]
    rlca                                -- word index
    ld d 0x00
    ld e a
    add hl de
    ld a [hli]
    ld e a
    ld a [hl]
    ld d a
    ld h d
    ld l e
    ld a [wLevelBlock]
    ld b a
    label ".findFirst"
    ld a [hl]
    cp a b
    jr nc ".found"                      -- LIST_END stops here too
    inc hl
    inc hl
    inc hl
    jr ".findFirst"
    label ".found"
    ld a l
    ld [wEnemyListPtr] a
    ld a h
    ld [wEnemyListPtr + 1] a
    ld hl wObjSlots
    ld de OBJ_SLOT_SIZE
    label ".nextSlot"
    ld [hl] OBJT_FREE
    add hl de
    ld a l
    cp a (OBJ_SLOTS * OBJ_SLOT_SIZE)
    jp nz ".nextSlot"
    ret

-- All the work on the objects in one frame. The states that show objects outside normal play set wLevelBlock to 0 first, so
-- that no new object is created.
objectsFrame :: Asm ()
objectsFrame = do
    label ObjectsFrame
    call EnemyListScan
    call RunObjects
    call DrawSlots
    ret

-- Creates the objects whose block has just been passed.
enemyListScan :: Asm ()
enemyListScan = do
    label EnemyListScan
    ld a [wEnemyListPtr]
    ld l a
    ld a [wEnemyListPtr + 1]
    ld h a
    ld a [hl]
    ld b a
    ld a [wLevelBlock]
    sub a b
    ret z
    ret c
    ld c a                              -- C = distance in pixels: 16 per block
    swap c
    push hl
    inc hl
    ld a [hl]
    and a 0x1F
    rlca                                -- * 8 pixels
    rlca
    rlca
    add a 0x10                          -- sprite Y of the top line of the screen
    ldh [hObjY] a
    ld a [hli]
    and a 0xC0
    swap a                              -- 0, 4, 8 or 12
    add a 0xD0                          -- right of the screen
    sub a c
    ldh [hObjX] a
    call SpawnFromList                  -- HL = address of the type
    pop hl
    ld de 0x0003                        -- next record
    add hl de
    ld a l
    ld [wEnemyListPtr] a
    ld a h
    ld [wEnemyListPtr + 1] a
    jr EnemyListScan                    -- several objects can share a block
