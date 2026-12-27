{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Sprites.Metasprites where

import Game.Common

-- Names used only in this module
pattern FrameTable = Sym "FrameTable"
pattern Frame_SmallStand = Sym "Frame_SmallStand"
pattern Frame_SmallWalk1 = Sym "Frame_SmallWalk1"
pattern Frame_SmallWalk2 = Sym "Frame_SmallWalk2"
pattern Frame_SmallWalk3 = Sym "Frame_SmallWalk3"
pattern Frame_SmallJump = Sym "Frame_SmallJump"
pattern Frame_SmallSkid = Sym "Frame_SmallSkid"
pattern Frame_06 = Sym "Frame_06"
pattern Frame_07 = Sym "Frame_07"
pattern Frame_Debris = Sym "Frame_Debris"
pattern Frame_SmallSubmarine1 = Sym "Frame_SmallSubmarine1"
pattern Frame_SmallSubmarine2 = Sym "Frame_SmallSubmarine2"
pattern Frame_SmallPlane1 = Sym "Frame_SmallPlane1"
pattern Frame_SmallPlane2 = Sym "Frame_SmallPlane2"
pattern Frame_BigStand = Sym "Frame_BigStand"
pattern Frame_BigWalk1 = Sym "Frame_BigWalk1"
pattern Frame_BigWalk2 = Sym "Frame_BigWalk2"
pattern Frame_BigWalk3 = Sym "Frame_BigWalk3"
pattern Frame_BigJump = Sym "Frame_BigJump"
pattern Frame_BigSkid = Sym "Frame_BigSkid"
pattern Frame_16 = Sym "Frame_16"
pattern Frame_17 = Sym "Frame_17"
pattern Frame_BigCrouch = Sym "Frame_BigCrouch"
pattern Frame_19 = Sym "Frame_19"
pattern Frame_BigSubmarine1 = Sym "Frame_BigSubmarine1"
pattern Frame_BigSubmarine2 = Sym "Frame_BigSubmarine2"
pattern Frame_BigPlane1 = Sym "Frame_BigPlane1"
pattern Frame_BigPlane2 = Sym "Frame_BigPlane2"
pattern Frame_ImpostorFly1 = Sym "Frame_ImpostorFly1"
pattern Frame_ImpostorFly2 = Sym "Frame_ImpostorFly2"
pattern Frame_Daisy1 = Sym "Frame_Daisy1"
pattern Frame_Daisy2 = Sym "Frame_Daisy2"
pattern Frame_Daisy3 = Sym "Frame_Daisy3"
pattern Frame_Daisy4 = Sym "Frame_Daisy4"
pattern Frame_RocketStill = Sym "Frame_RocketStill"
pattern Frame_Rocket2 = Sym "Frame_Rocket2"
pattern Frame_Rocket1 = Sym "Frame_Rocket1"
pattern Frame_CloudSmall = Sym "Frame_CloudSmall"
pattern Frame_CloudLarge = Sym "Frame_CloudLarge"
pattern Tiles_SmallStand = Sym "Tiles_SmallStand"
pattern Tiles_SmallWalk1 = Sym "Tiles_SmallWalk1"
pattern Tiles_SmallWalk2 = Sym "Tiles_SmallWalk2"
pattern Tiles_SmallWalk3 = Sym "Tiles_SmallWalk3"
pattern Tiles_SmallJump = Sym "Tiles_SmallJump"
pattern Tiles_SmallSkid = Sym "Tiles_SmallSkid"
pattern Tiles_06 = Sym "Tiles_06"
pattern Tiles_07 = Sym "Tiles_07"
pattern Tiles_Debris = Sym "Tiles_Debris"
pattern Tiles_SmallSubmarine1 = Sym "Tiles_SmallSubmarine1"
pattern Tiles_SmallSubmarine2 = Sym "Tiles_SmallSubmarine2"
pattern Tiles_SmallPlane1 = Sym "Tiles_SmallPlane1"
pattern Tiles_SmallPlane2 = Sym "Tiles_SmallPlane2"
pattern Tiles_BigStand = Sym "Tiles_BigStand"
pattern Tiles_BigWalk1 = Sym "Tiles_BigWalk1"
pattern Tiles_BigWalk2 = Sym "Tiles_BigWalk2"
pattern Tiles_BigWalk3 = Sym "Tiles_BigWalk3"
pattern Tiles_BigJump = Sym "Tiles_BigJump"
pattern Tiles_BigSkid = Sym "Tiles_BigSkid"
pattern Tiles_16 = Sym "Tiles_16"
pattern Tiles_17 = Sym "Tiles_17"
pattern Tiles_BigCrouch = Sym "Tiles_BigCrouch"
pattern Tiles_19 = Sym "Tiles_19"
pattern Tiles_BigSubmarine1 = Sym "Tiles_BigSubmarine1"
pattern Tiles_BigSubmarine2 = Sym "Tiles_BigSubmarine2"
pattern Tiles_BigPlane1 = Sym "Tiles_BigPlane1"
pattern Tiles_BigPlane2 = Sym "Tiles_BigPlane2"
pattern Tiles_ImpostorFly1 = Sym "Tiles_ImpostorFly1"
pattern Tiles_ImpostorFly2 = Sym "Tiles_ImpostorFly2"
pattern Tiles_Daisy1 = Sym "Tiles_Daisy1"
pattern Tiles_Daisy2 = Sym "Tiles_Daisy2"
pattern Tiles_Daisy3 = Sym "Tiles_Daisy3"
pattern Tiles_Daisy4 = Sym "Tiles_Daisy4"
pattern Tiles_RocketStill = Sym "Tiles_RocketStill"
pattern Tiles_Rocket2 = Sym "Tiles_Rocket2"
pattern Tiles_Rocket1 = Sym "Tiles_Rocket1"
pattern Tiles_CloudSmall = Sym "Tiles_CloudSmall"
pattern Tiles_CloudLarge = Sym "Tiles_CloudLarge"
pattern Offsets_2x2 = Sym "Offsets_2x2"
pattern Offsets_Rocket2 = Sym "Offsets_Rocket2"
pattern Offsets_Columns = Sym "Offsets_Columns"

source :: Source
source = sourceFile "sprites/metasprites"
    [ section "Draw Objects" ROMX
        [ drawObjects
        ]
    , section "Frame Table" ROMX
        [ frameTable
        , frame_SmallStand
        , frame_SmallWalk1
        , frame_SmallWalk2
        , frame_SmallWalk3
        , frame_SmallJump
        , frame_SmallSkid
        , frame_06
        , frame_07
        , frame_Debris
        , frame_SmallSubmarine1
        , frame_SmallSubmarine2
        , frame_SmallPlane1
        , frame_SmallPlane2
        , frame_BigStand
        , frame_BigWalk1
        , frame_BigWalk2
        , frame_BigWalk3
        , frame_BigJump
        , frame_BigSkid
        , frame_16
        , frame_17
        , frame_BigCrouch
        , frame_19
        , frame_BigSubmarine1
        , frame_BigSubmarine2
        , frame_BigPlane1
        , frame_BigPlane2
        , frame_ImpostorFly1
        , frame_ImpostorFly2
        , frame_Daisy1
        , frame_Daisy2
        , frame_Daisy3
        , frame_Daisy4
        , frame_RocketStill
        , frame_Rocket2
        , frame_Rocket1
        , frame_CloudSmall
        , frame_CloudLarge
        , tiles_SmallStand
        , tiles_SmallWalk1
        , tiles_SmallWalk2
        , tiles_SmallWalk3
        , tiles_SmallJump
        , tiles_SmallSkid
        , tiles_06
        , tiles_07
        , tiles_Debris
        , tiles_SmallSubmarine1
        , tiles_SmallSubmarine2
        , tiles_SmallPlane1
        , tiles_SmallPlane2
        , tiles_BigStand
        , tiles_BigWalk1
        , tiles_BigWalk2
        , tiles_BigWalk3
        , tiles_BigJump
        , tiles_BigSkid
        , tiles_16
        , tiles_17
        , tiles_BigCrouch
        , tiles_19
        , tiles_BigSubmarine1
        , tiles_BigSubmarine2
        , tiles_BigPlane1
        , tiles_BigPlane2
        , tiles_ImpostorFly1
        , tiles_ImpostorFly2
        , tiles_Daisy1
        , tiles_Daisy2
        , tiles_Daisy3
        , tiles_Daisy4
        , tiles_RocketStill
        , tiles_Rocket2
        , tiles_Rocket1
        , tiles_CloudSmall
        , tiles_CloudLarge
        , offsets_2x2
        , offsets_Rocket2
        , offsets_Columns
        ]
    ]

-- SECTION "Draw Objects"

-- Player, actors, debris: each is a 16-byte sprite record (REC_*) that shows one frame, a group of 8 x 8 sprites
-- described in the tables below. (The enemies are drawn by other code, from ObjSpriteTable.)

-- Turn records into sprites. Reached through DrawPlayerRecords.
-- In: HL = first record, hDrawCount = number of records, hOAMCursor = first free entry of wOAMBuffer (left past the
-- last one written). Clobbers everything.
-- Byte 0 of a record: 0 = drawn; REC_HIDDEN = its entries are used up but placed off screen; anything else =
-- skipped.
-- The flips mirror the positions as well as the tiles. Two oddities of the original: the carry of one addition leaks
-- into the next, without effect while the sums stay below 256; and FRAME_LIST_TOGGLE never acts, because the
-- attribute is reloaded right after it is changed.
drawObjects :: Asm ()
drawObjects = do
    label DrawObjects
    ld a h
    ldh [hDrawRecordPtr] a
    ld a l
    ldh [hDrawRecordPtr + 1] a
    ld a [hl]
    and a a
    jr z ".draw"
    cp a REC_HIDDEN
    jr z ".hidden"
    label ".nextObject"
    ldh a [hDrawRecordPtr]              -- next record
    ld h a
    ldh a [hDrawRecordPtr + 1]
    ld l a
    ld de 0x0010
    add hl de
    ldh a [hDrawCount]
    dec a
    ldh [hDrawCount] a
    ret z
    jr DrawObjects
    label ".endOfList"
    xor a a                             -- for this record only
    ldh [hDrawHidden] a
    jr ".nextObject"
    label ".hidden"
    ldh [hDrawHidden] a
    label ".draw"
    -- record bytes 0-6 to hDrawRecord ... hDrawAttrBase
    ld b 0x07
    ld de hDrawRecord
    label ".copy"
    ld a [hli]
    ld [de] a
    inc de
    dec b
    jr nz ".copy"
    ldh a [hDrawFrame]
    ld hl FrameTable
    rlca                                -- frames 0-127
    ld e a
    ld d 0x00
    add hl de
    ld e [hl]                           -- DE = Frame_*
    inc hl
    ld d [hl]
    ld a [de]                           -- HL = Tiles_*
    ld l a
    inc de
    ld a [de]
    ld h a
    inc de
    ld a [de]
    ldh [hDrawOriginY] a
    inc de
    ld a [de]
    ldh [hDrawOriginX] a
    ld e [hl]                           -- DE = Offsets_*
    inc hl
    ld d [hl]
    label ".nextTile"
    inc hl                              -- next tile id; the first time, past the offset pointer
    ldh a [hDrawAttrBase]
    ldh [hDrawAttr] a
    ld a [hl]
    cp a FRAME_LIST_END
    jr z ".endOfList"
    cp a FRAME_LIST_TOGGLE
    jr nz ".notToggle"
    ldh a [hDrawAttrBase]
    xor a 0x10                          -- palette bit
    ldh [hDrawAttr] a
    jr ".nextTile"                      -- lost: the attribute is reloaded there
    label ".skip"
    inc de                              -- pass over one (dY, dX) pair
    inc de
    jr ".nextTile"
    label ".notToggle"
    cp a FRAME_LIST_SKIP
    jr z ".skip"
    -- the frame number is no longer needed: hDrawFrame now holds the tile id
    ldh [hDrawFrame] a
    ldh a [hDrawY]
    ld b a
    ld a [de]                           -- dY
    ld c a
    ldh a [hDrawFlip]
    bit 6 a                             -- vertical flip
    jr nz ".tileFlipY"
    ldh a [hDrawOriginY]                -- Y + origin Y + dY
    add a b
    adc a c
    jr ".tileYDone"
    label ".tileFlipY"
    ld a b                              -- Y - origin Y - dY - 8
    push af
    ldh a [hDrawOriginY]
    ld b a
    pop af
    sub a b
    sbc a c
    sbc a 0x08
    label ".tileYDone"
    ldh [hDrawOutY] a
    ldh a [hDrawX]
    ld b a
    inc de
    ld a [de]                           -- dX
    inc de
    ld c a
    ldh a [hDrawFlip]
    bit 5 a                             -- horizontal flip
    jr nz ".tileFlipX"
    ldh a [hDrawOriginX]
    add a b
    adc a c
    jr ".tileXDone"
    label ".tileFlipX"
    ld a b                              -- X - origin X - dX - 8
    push af
    ldh a [hDrawOriginX]
    ld b a
    pop af
    sub a b
    sbc a c
    sbc a 0x08
    label ".tileXDone"
    ldh [hDrawOutX] a
    push hl                             -- tile list
    ldh a [hOAMCursor]
    ld h a
    ldh a [hOAMCursor + 1]
    ld l a
    ldh a [hDrawHidden]
    and a a
    jr z ".tileShown"
    ld a 0xFF                           -- off screen
    jr ".tileStore"
    label ".tileShown"
    ldh a [hDrawOutY]
    label ".tileStore"
    ld [hli] a
    ldh a [hDrawOutX]
    ld [hli] a
    ldh a [hDrawFrame]
    ld [hli] a
    ldh a [hDrawAttr]                   -- attribute, flip and priority together
    ld b a
    ldh a [hDrawFlip]
    or a b
    ld b a
    ldh a [hDrawPriority]
    or a b
    ld [hli] a
    ld a h
    ldh [hOAMCursor] a
    ld a l
    ldh [hOAMCursor + 1] a
    pop hl
    jp ".nextTile"

-- SECTION "Frame Table"

-- Frames, by number: 0-$0F small player (the number is the pose, see wPlayerAnim), $10-$1F the same poses for the
-- big player, from $20 the actors of the world end and the ending.
-- Frame_*: address of the tile list, then origin Y and X, added to the position of the record.
-- Tiles_*: address of the position list, then tile ids up to FRAME_LIST_END. FRAME_LIST_SKIP leaves a position
-- empty.
-- Offsets_*: one (dY, dX) pair per tile.
-- Frames $06, $07, $0E, $16 and $17 show tiles that now belong to Daisy and the rocket: apparently poses that were
-- dropped.
frameTable :: Asm ()
frameTable = do
    label FrameTable
    dw [Frame_SmallStand]               -- $00
    dw [Frame_SmallWalk1]               -- $01
    dw [Frame_SmallWalk2]               -- $02
    dw [Frame_SmallWalk3]               -- $03
    dw [Frame_SmallJump]                -- $04
    dw [Frame_SmallSkid]                -- $05
    dw [Frame_06]                       -- $06
    dw [Frame_07]                       -- $07
    dw [Frame_SmallStand]               -- $08
    dw [Frame_SmallWalk1]               -- $09
    dw [Frame_SmallSubmarine1]          -- $0A
    dw [Frame_SmallSubmarine2]          -- $0B
    dw [Frame_SmallPlane1]              -- $0C
    dw [Frame_SmallPlane2]              -- $0D
    dw [Frame_06]                       -- $0E
    dw [Frame_Debris]                   -- $0F
    dw [Frame_BigStand]                 -- $10
    dw [Frame_BigWalk1]                 -- $11
    dw [Frame_BigWalk2]                 -- $12
    dw [Frame_BigWalk3]                 -- $13
    dw [Frame_BigJump]                  -- $14
    dw [Frame_BigSkid]                  -- $15
    dw [Frame_16]                       -- $16
    dw [Frame_17]                       -- $17
    dw [Frame_BigCrouch]                -- $18
    dw [Frame_19]                       -- $19
    dw [Frame_BigSubmarine1]            -- $1A
    dw [Frame_BigSubmarine2]            -- $1B
    dw [Frame_BigPlane1]                -- $1C
    dw [Frame_BigPlane2]                -- $1D
    dw [Frame_BigPlane2]                -- $1E
    dw [Frame_BigPlane2]                -- $1F
    dw [Frame_ImpostorFly1]             -- $20
    dw [Frame_ImpostorFly2]             -- $21
    dw [Frame_Daisy1]                   -- $22
    dw [Frame_Daisy2]                   -- $23
    dw [Frame_Daisy3]                   -- $24
    dw [Frame_Daisy4]                   -- $25
    dw [Frame_Rocket1]                  -- $26
    dw [Frame_Rocket2]                  -- $27
    dw [Frame_RocketStill]              -- $28
    dw [Frame_CloudSmall]               -- $29
    dw [Frame_CloudLarge]               -- $2A

frame_SmallStand :: Asm ()
frame_SmallStand = do
    label Frame_SmallStand
    dw [Tiles_SmallStand]
    db [0xF9, 0xF8]

frame_SmallWalk1 :: Asm ()
frame_SmallWalk1 = do
    label Frame_SmallWalk1
    dw [Tiles_SmallWalk1]
    db [0xF9, 0xF8]

frame_SmallWalk2 :: Asm ()
frame_SmallWalk2 = do
    label Frame_SmallWalk2
    dw [Tiles_SmallWalk2]
    db [0xF9, 0xF8]

frame_SmallWalk3 :: Asm ()
frame_SmallWalk3 = do
    label Frame_SmallWalk3
    dw [Tiles_SmallWalk3]
    db [0xF9, 0xF8]

frame_SmallJump :: Asm ()
frame_SmallJump = do
    label Frame_SmallJump
    dw [Tiles_SmallJump]
    db [0xF9, 0xF8]

frame_SmallSkid :: Asm ()
frame_SmallSkid = do
    label Frame_SmallSkid
    dw [Tiles_SmallSkid]
    db [0xF9, 0xF8]

frame_06 :: Asm ()
frame_06 = do
    label Frame_06
    dw [Tiles_06]
    db [0xF9, 0xFB]

frame_07 :: Asm ()
frame_07 = do
    label Frame_07
    dw [Tiles_07]
    db [0xF9, 0xFB]

frame_Debris :: Asm ()
frame_Debris = do
    label Frame_Debris
    dw [Tiles_Debris]
    db [0xFC, 0xFC]

frame_SmallSubmarine1 :: Asm ()
frame_SmallSubmarine1 = do
    label Frame_SmallSubmarine1
    dw [Tiles_SmallSubmarine1]
    db [0xF9, 0xF8]

frame_SmallSubmarine2 :: Asm ()
frame_SmallSubmarine2 = do
    label Frame_SmallSubmarine2
    dw [Tiles_SmallSubmarine2]
    db [0xF9, 0xF8]

frame_SmallPlane1 :: Asm ()
frame_SmallPlane1 = do
    label Frame_SmallPlane1
    dw [Tiles_SmallPlane1]
    db [0xF9, 0xF8]

frame_SmallPlane2 :: Asm ()
frame_SmallPlane2 = do
    label Frame_SmallPlane2
    dw [Tiles_SmallPlane2]
    db [0xF9, 0xF8]

frame_BigStand :: Asm ()
frame_BigStand = do
    label Frame_BigStand
    dw [Tiles_BigStand]
    db [0xF9, 0xF8]

frame_BigWalk1 :: Asm ()
frame_BigWalk1 = do
    label Frame_BigWalk1
    dw [Tiles_BigWalk1]
    db [0xF9, 0xF8]

frame_BigWalk2 :: Asm ()
frame_BigWalk2 = do
    label Frame_BigWalk2
    dw [Tiles_BigWalk2]
    db [0xF9, 0xF8]

frame_BigWalk3 :: Asm ()
frame_BigWalk3 = do
    label Frame_BigWalk3
    dw [Tiles_BigWalk3]
    db [0xF9, 0xF8]

frame_BigJump :: Asm ()
frame_BigJump = do
    label Frame_BigJump
    dw [Tiles_BigJump]
    db [0xF9, 0xF8]

frame_BigSkid :: Asm ()
frame_BigSkid = do
    label Frame_BigSkid
    dw [Tiles_BigSkid]
    db [0xF9, 0xF8]

frame_16 :: Asm ()
frame_16 = do
    label Frame_16
    dw [Tiles_16]
    db [0xF9, 0xFB]

frame_17 :: Asm ()
frame_17 = do
    label Frame_17
    dw [Tiles_17]
    db [0xF9, 0xFB]

frame_BigCrouch :: Asm ()
frame_BigCrouch = do
    label Frame_BigCrouch
    dw [Tiles_BigCrouch]
    db [0xF9, 0xF8]

frame_19 :: Asm ()
frame_19 = do
    label Frame_19
    dw [Tiles_19]
    db [0xF9, 0xF8]

frame_BigSubmarine1 :: Asm ()
frame_BigSubmarine1 = do
    label Frame_BigSubmarine1
    dw [Tiles_BigSubmarine1]
    db [0xF9, 0xF8]

frame_BigSubmarine2 :: Asm ()
frame_BigSubmarine2 = do
    label Frame_BigSubmarine2
    dw [Tiles_BigSubmarine2]
    db [0xF9, 0xF8]

frame_BigPlane1 :: Asm ()
frame_BigPlane1 = do
    label Frame_BigPlane1
    dw [Tiles_BigPlane1]
    db [0xF9, 0xF8]

frame_BigPlane2 :: Asm ()
frame_BigPlane2 = do
    label Frame_BigPlane2
    dw [Tiles_BigPlane2]
    db [0xF9, 0xF8]

frame_ImpostorFly1 :: Asm ()
frame_ImpostorFly1 = do
    label Frame_ImpostorFly1
    dw [Tiles_ImpostorFly1]
    db [0xF9, 0xF8]

frame_ImpostorFly2 :: Asm ()
frame_ImpostorFly2 = do
    label Frame_ImpostorFly2
    dw [Tiles_ImpostorFly2]
    db [0xF9, 0xF8]

frame_Daisy1 :: Asm ()
frame_Daisy1 = do
    label Frame_Daisy1
    dw [Tiles_Daisy1]
    db [0xF9, 0xF8]

frame_Daisy2 :: Asm ()
frame_Daisy2 = do
    label Frame_Daisy2
    dw [Tiles_Daisy2]
    db [0xF9, 0xF8]

frame_Daisy3 :: Asm ()
frame_Daisy3 = do
    label Frame_Daisy3
    dw [Tiles_Daisy3]
    db [0xF9, 0xF8]

frame_Daisy4 :: Asm ()
frame_Daisy4 = do
    label Frame_Daisy4
    dw [Tiles_Daisy4]
    db [0xF9, 0xF8]

frame_RocketStill :: Asm ()
frame_RocketStill = do
    label Frame_RocketStill
    dw [Tiles_RocketStill]
    db [0xF9, 0xF8]

frame_Rocket2 :: Asm ()
frame_Rocket2 = do
    label Frame_Rocket2
    dw [Tiles_Rocket2]
    db [0xF9, 0xF7]

frame_Rocket1 :: Asm ()
frame_Rocket1 = do
    label Frame_Rocket1
    dw [Tiles_Rocket1]
    db [0xF9, 0xF8]

frame_CloudSmall :: Asm ()
frame_CloudSmall = do
    label Frame_CloudSmall
    dw [Tiles_CloudSmall]
    db [0xF9, 0xF8]

frame_CloudLarge :: Asm ()
frame_CloudLarge = do
    label Frame_CloudLarge
    dw [Tiles_CloudLarge]
    db [0xF9, 0xF8]

tiles_SmallStand :: Asm ()
tiles_SmallStand = do
    label Tiles_SmallStand
    dw [Offsets_2x2]
    db [0x00, 0x01, 0x10, 0x11, FRAME_LIST_END]

tiles_SmallWalk1 :: Asm ()
tiles_SmallWalk1 = do
    label Tiles_SmallWalk1
    dw [Offsets_2x2]
    db [0x02, 0x03, 0x12, 0x13, FRAME_LIST_END]

tiles_SmallWalk2 :: Asm ()
tiles_SmallWalk2 = do
    label Tiles_SmallWalk2
    dw [Offsets_2x2]
    db [0x04, 0x05, 0x14, 0x15, FRAME_LIST_END]

tiles_SmallWalk3 :: Asm ()
tiles_SmallWalk3 = do
    label Tiles_SmallWalk3
    dw [Offsets_2x2]
    db [0x00, 0x01, 0x16, 0x17, FRAME_LIST_END]

tiles_SmallJump :: Asm ()
tiles_SmallJump = do
    label Tiles_SmallJump
    dw [Offsets_2x2]
    db [0x08, 0x09, 0x18, 0x19, FRAME_LIST_END]

tiles_SmallSkid :: Asm ()
tiles_SmallSkid = do
    label Tiles_SmallSkid
    dw [Offsets_2x2]
    db [0x0A, 0x0B, 0x1A, 0x1B, FRAME_LIST_END]

tiles_06 :: Asm ()
tiles_06 = do
    label Tiles_06
    dw [Offsets_2x2]
    db [0x00, 0x01, 0x0C, 0x0D, FRAME_LIST_END]

tiles_07 :: Asm ()
tiles_07 = do
    label Tiles_07
    dw [Offsets_2x2]
    db [0x00, 0x01, 0x1C, 0x1D, FRAME_LIST_END]

tiles_Debris :: Asm ()
tiles_Debris = do
    label Tiles_Debris
    dw [Offsets_2x2]
    db [0x62, FRAME_LIST_END]

tiles_SmallSubmarine1 :: Asm ()
tiles_SmallSubmarine1 = do
    label Tiles_SmallSubmarine1
    dw [Offsets_2x2]
    db [0x70, 0x71, 0x72, 0x73, FRAME_LIST_END]

tiles_SmallSubmarine2 :: Asm ()
tiles_SmallSubmarine2 = do
    label Tiles_SmallSubmarine2
    dw [Offsets_2x2]
    db [0x70, 0x71, 0x74, 0x73, FRAME_LIST_END]

tiles_SmallPlane1 :: Asm ()
tiles_SmallPlane1 = do
    label Tiles_SmallPlane1
    dw [Offsets_2x2]
    db [0x63, 0x64, 0x65, 0x66, FRAME_LIST_END]

tiles_SmallPlane2 :: Asm ()
tiles_SmallPlane2 = do
    label Tiles_SmallPlane2
    dw [Offsets_2x2]
    db [0x63, 0x64, 0x65, 0x67, FRAME_LIST_END]

tiles_BigStand :: Asm ()
tiles_BigStand = do
    label Tiles_BigStand
    dw [Offsets_2x2]
    db [0x20, 0x21, 0x30, 0x31, FRAME_LIST_END]

tiles_BigWalk1 :: Asm ()
tiles_BigWalk1 = do
    label Tiles_BigWalk1
    dw [Offsets_2x2]
    db [0x22, 0x23, 0x32, 0x33, FRAME_LIST_END]

tiles_BigWalk2 :: Asm ()
tiles_BigWalk2 = do
    label Tiles_BigWalk2
    dw [Offsets_2x2]
    db [0x24, 0x25, 0x34, 0x35, FRAME_LIST_END]

tiles_BigWalk3 :: Asm ()
tiles_BigWalk3 = do
    label Tiles_BigWalk3
    dw [Offsets_2x2]
    db [0x22, 0x23, 0x36, 0x37, FRAME_LIST_END]

tiles_BigJump :: Asm ()
tiles_BigJump = do
    label Tiles_BigJump
    dw [Offsets_2x2]
    db [0x28, 0x29, 0x38, 0x39, FRAME_LIST_END]

tiles_BigSkid :: Asm ()
tiles_BigSkid = do
    label Tiles_BigSkid
    dw [Offsets_2x2]
    db [0x2A, 0x2B, 0x3A, 0x3B, FRAME_LIST_END]

tiles_16 :: Asm ()
tiles_16 = do
    label Tiles_16
    dw [Offsets_2x2]
    db [0x2C, 0x2D, 0x3C, 0x3D, FRAME_LIST_END]

tiles_17 :: Asm ()
tiles_17 = do
    label Tiles_17
    dw [Offsets_2x2]
    db [0x2E, 0x2F, 0x3E, 0x3F, FRAME_LIST_END]

tiles_BigCrouch :: Asm ()
tiles_BigCrouch = do
    label Tiles_BigCrouch
    dw [Offsets_2x2]
    db [0x40, 0x41, 0x42, 0x43, FRAME_LIST_END]

tiles_19 :: Asm ()
tiles_19 = do
    label Tiles_19
    dw [Offsets_2x2]
    db [0x44, 0x45, 0x46, 0x47, FRAME_LIST_END]

tiles_BigSubmarine1 :: Asm ()
tiles_BigSubmarine1 = do
    label Tiles_BigSubmarine1
    dw [Offsets_2x2]
    db [0x75, 0x76, 0x77, 0x78, FRAME_LIST_END]

tiles_BigSubmarine2 :: Asm ()
tiles_BigSubmarine2 = do
    label Tiles_BigSubmarine2
    dw [Offsets_2x2]
    db [0x75, 0x76, 0x79, 0x78, FRAME_LIST_END]

tiles_BigPlane1 :: Asm ()
tiles_BigPlane1 = do
    label Tiles_BigPlane1
    dw [Offsets_2x2]
    db [0x68, 0x69, 0x6A, 0x6B, FRAME_LIST_END]

tiles_BigPlane2 :: Asm ()
tiles_BigPlane2 = do
    label Tiles_BigPlane2
    dw [Offsets_2x2]
    db [0x68, 0x6C, 0x6A, 0x6D, FRAME_LIST_END]

tiles_ImpostorFly1 :: Asm ()
tiles_ImpostorFly1 = do
    label Tiles_ImpostorFly1
    dw [Offsets_2x2]
    db [0xA0, 0xA1, 0xB0, 0xB1, FRAME_LIST_END]

tiles_ImpostorFly2 :: Asm ()
tiles_ImpostorFly2 = do
    label Tiles_ImpostorFly2
    dw [Offsets_2x2]
    db [0xA2, 0xA3, 0xB2, 0xB3, FRAME_LIST_END]

tiles_Daisy1 :: Asm ()
tiles_Daisy1 = do
    label Tiles_Daisy1
    dw [Offsets_2x2]
    db [0x4E, 0x49, 0x50, 0x51, FRAME_LIST_END]

tiles_Daisy2 :: Asm ()
tiles_Daisy2 = do
    label Tiles_Daisy2
    dw [Offsets_2x2]
    db [0x48, 0x49, 0x4A, 0x4B, FRAME_LIST_END]

tiles_Daisy3 :: Asm ()
tiles_Daisy3 = do
    label Tiles_Daisy3
    dw [Offsets_2x2]
    db [0x0C, 0x0D, 0x1C, 0x1D, FRAME_LIST_END]

tiles_Daisy4 :: Asm ()
tiles_Daisy4 = do
    label Tiles_Daisy4
    dw [Offsets_2x2]
    db [0x2E, 0x2F, 0x3E, 0x3F, FRAME_LIST_END]

tiles_RocketStill :: Asm ()
tiles_RocketStill = do
    label Tiles_RocketStill
    dw [Offsets_Columns]
    db [0x2C, 0x2C, 0x4F, 0x3C, 0x2D, 0x3D, 0x4C, 0x4D, FRAME_LIST_END]

tiles_Rocket2 :: Asm ()
tiles_Rocket2 = do
    label Tiles_Rocket2
    dw [Offsets_Rocket2]
    db [0x0E, 0x4F, 0x2D, 0x4C, 0x1E, 0x3C, 0x3D, 0x4D, FRAME_LIST_END]

tiles_Rocket1 :: Asm ()
tiles_Rocket1 = do
    label Tiles_Rocket1
    dw [Offsets_Columns]
    db [0x26, 0x27, 0x4F, 0x3C, 0x2D, 0x3D, 0x4C, 0x4D, FRAME_LIST_END]

tiles_CloudSmall :: Asm ()
tiles_CloudSmall = do
    label Tiles_CloudSmall
    dw [Offsets_Columns]
    db [FRAME_LIST_SKIP, 0x7C, 0x61, 0x7D, 0x6F, 0x7E, 0x7B, 0x7F, FRAME_LIST_END]

tiles_CloudLarge :: Asm ()
tiles_CloudLarge = do
    label Tiles_CloudLarge
    dw [Offsets_Columns]
    db [FRAME_LIST_SKIP, 0x7C, 0x61, 0x7D, 0x6F, 0x7E, 0x61, 0x7D, 0x6F, 0x7E, 0x7B, 0x7F, FRAME_LIST_END]

offsets_2x2 :: Asm ()
offsets_2x2 = do
    label Offsets_2x2
    db [0x00, 0x00, 0x00, 0x08, 0x08, 0x00, 0x08, 0x08]

offsets_Rocket2 :: Asm ()
offsets_Rocket2 = do
    label Offsets_Rocket2
    db [0x00, 0x00, 0x00, 0x09, 0x00, 0x11, 0x00, 0x19] -- upper row; the flame stands 1 px apart
    db [0x08, 0x00, 0x08, 0x09, 0x08, 0x11, 0x08, 0x19] -- lower row

offsets_Columns :: Asm ()
offsets_Columns = do
    label Offsets_Columns
    -- 2 x 2 to 2 x 6 tiles, column by column
    db [0x00, 0x00, 0x08, 0x00]
    db [0x00, 0x08, 0x08, 0x08]
    db [0x00, 0x10, 0x08, 0x10]
    db [0x00, 0x18, 0x08, 0x18]
    db [0x00, 0x20, 0x08, 0x20]
    db [0x00, 0x28, 0x08, 0x28]
