{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Level.SideTables where

import Game.Common

source :: Source
source = sourceFile "level/side_tables"
    [ section "Pipe Entrance Lookup" ROM0
        [ pipeEntranceLookup
        , pipeEntranceStore
        , blockLookup
        ]
    ]

-- SECTION "Pipe Entrance Lookup"

-- Some tiles of a level carry extra data: a pipe entrance leads to a room, a block holds an item. The data is in lists
-- in bank 3, keyed by screen and column. The column decoder looks it up while it decodes the tile; the VBlank copy
-- then stores it in the shadow map, at the address of the tile + SHADOW_PAGES * $100, where the player code reads it.

-- Finds the record of a pipe entrance and copies it to hPipeRoomScreen, hPipeReturnScreen, hPipeReturnX and
-- hPipeReturnY. Does nothing inside a pipe room, whose pipes only lead out.
-- Record: screen, column, room screen, return screen, return X, return Y.
-- In: hLevelIndex, hLevelScreen, hLevelColumn. Keeps: BC, DE, HL.
pipeEntranceLookup :: Asm ()
pipeEntranceLookup = do
    label PipeEntranceLookup
    push hl
    push de
    push bc
    ldh a [hInRoom]
    and a a
    jr nz ".lookupReturn"
    ldh a [hCurBank]
    ldh [hSavedBank] a
    ld a (bank PipeTable)
    ldh [hCurBank] a
    ld [rROMB] a
    ldh a [hLevelIndex]
    add a a
    ld e a
    ld d 0x00
    ld hl PipeTable
    add hl de
    ld e [hl]
    inc hl
    ld d [hl]
    push de
    pop hl
    label ".lookupRecord"
    ldh a [hLevelScreen]
    cp a [hl]
    jr z ".lookupColumn"
    ld a [hl]
    cp a LIST_END
    jr z ".lookupDone"
    inc hl                              -- next record
    label ".lookupNext"
    inc hl
    inc hl
    inc hl
    inc hl
    inc hl
    jr ".lookupRecord"
    label ".lookupColumn"
    ldh a [hLevelColumn]
    inc hl
    cp a [hl]
    jr nz ".lookupNext"
    inc hl
    ld de hPipeRoomScreen
    ld a [hli]
    ld [de] a
    inc e
    ld a [hli]
    ld [de] a
    inc e
    ld a [hli]
    ld [de] a
    inc e
    ld a [hl]
    ld [de] a
    label ".lookupDone"
    ldh a [hSavedBank]
    ldh [hCurBank] a
    ld [rROMB] a
    label ".lookupReturn"
    pop bc
    pop de
    pop hl
    ret

-- Stores the four bytes found by PipeEntranceLookup in the shadow map, one per row, going up from the cell of the
-- entrance. hPipeRoomScreen = 0 means that nothing is waiting, so no room can use screen 0.
-- In: HL = map address of the entrance. Keeps: BC, DE, HL.
pipeEntranceStore :: Asm ()
pipeEntranceStore = do
    label PipeEntranceStore
    ldh a [hPipeRoomScreen]
    and a a
    ret z
    push hl
    push de
    ld de (-32)                         -- one map row up
    push af
    ld a h                              -- shadow map
    add a SHADOW_PAGES
    ld h a
    pop af
    ld [hl] a                           -- room screen, in the cell of the pipe itself
    ldh a [hPipeReturnScreen]
    add hl de
    ld [hl] a
    ldh a [hPipeReturnX]
    add hl de
    ld [hl] a
    ldh a [hPipeReturnY]
    add hl de
    ld [hl] a
    xor a a
    ldh [hPipeRoomScreen] a
    ldh [hPipeReturnScreen] a
    pop de
    pop hl
    ret

-- Finds the content byte of a special block and leaves it in wBlockContent for StoreBlockContent.
-- Record: screen, column, content. The row is not in it, so a column can hold only one block with contents.
-- In: hLevelIndex, hLevelScreen, hLevelColumn. Keeps: BC, DE, HL.
blockLookup :: Asm ()
blockLookup = do
    label BlockLookup
    push hl
    push de
    push bc
    ldh a [hCurBank]
    ldh [hSavedBank] a
    ld a (bank BlockTable)
    ldh [hCurBank] a
    ld [rROMB] a
    ldh a [hLevelIndex]
    add a a
    ld e a
    ld d 0x00
    ld hl BlockTable
    add hl de
    ld e [hl]
    inc hl
    ld d [hl]
    push de
    pop hl
    label ".next"
    ldh a [hLevelScreen]
    cp a [hl]
    jr z ".screenMatches"
    ld a [hl]
    cp a LIST_END
    jr z ".done"
    inc hl
    label ".skip"
    inc hl
    inc hl
    jr ".next"
    label ".screenMatches"
    ldh a [hLevelColumn]
    inc hl
    cp a [hl]
    jr nz ".skip"
    inc hl
    ld a [hl]
    ld [wBlockContent] a                -- an object type, CONTENT_MULTI_COIN or CONTENT_NONE
    label ".done"
    ldh a [hSavedBank]
    ldh [hCurBank] a
    ld [rROMB] a
    pop bc
    pop de
    pop hl
    ret
