{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Level.ColumnDecoder where

import Game.Common

-- Names used only in this module
pattern ColumnPending = Sym "ColumnPending"

source :: Source
source = sourceFile "level/column_decoder"
    [ section "Column Pending" ROM0
        [ columnPending
        , decodeNextColumn
        , decodeColumn
        , copyColumnToTileMap
        ]
    ]

-- SECTION "Column Pending"

-- Scrolling draws the level one 8-px tile column at a time. The main loop decodes the next column from ROM into
-- wColumnBuffer, then VBlank copies the buffer to the tile map. hColumnState passes the work between them:
-- COLUMN_IDLE, COLUMN_READY (decoded), COLUMN_COPIED, COLUMN_HOLD (until the scroll moves), and COLUMN_IDLE again.
-- Level data: a screen is SCREEN_COLUMNS columns; a column is a list of segments ended by LEVEL_COLUMN_END. A segment
-- starts with row << 4 | count (0 = 16), then holds count tile ids, or LEVEL_FILL and one id for all its cells.

-- A column was decoded: nothing more to do until the scroll leaves the value it had then.
columnPending :: Asm ()
columnPending = do
    label ColumnPending
    ld a COLUMN_HOLD
    ldh [hColumnState] a
    ldh a [hScrollX]
    ld b a
    ld a [wColumnDecodeScroll]
    cp a b
    ret z
    xor a a                             -- COLUMN_IDLE
    ldh [hColumnState] a
    ret

-- Decodes one column when the scroll has crossed an 8-px boundary; called once per frame. hScrollPhase holds the value
-- that bit 3 of hScrollX must reach next. Also counts wLevelBlock, every second column.
-- In: the bank of the level mapped. Keeps: C.
decodeNextColumn :: Asm ()
decodeNextColumn = do
    label DecodeNextColumn
    ldh a [hColumnState]
    and a a
    jr nz ColumnPending
    ldh a [hScrollX]
    and a 0x08                          -- which half of a 16-px block
    ld hl hScrollPhase
    cp a [hl]
    ret nz
    ld a [hl]
    xor a 0x08
    ld [hl] a
    and a a
    jr nz DecodeColumn                  -- second half of the block
    ld hl wLevelBlock
    inc [hl]

-- Decodes the next column without looking at the scroll. After the last screen of the level it leaves a blank buffer,
-- does not ask for a copy, and counts the attempt in wPastLevelEnd.
decodeColumn :: Asm ()
decodeColumn = do
    label DecodeColumn
    ld b 0x10                           -- rows
    ld hl wColumnBuffer
    ld a TILE_BLANK
    label ".blank"
    ld [hli] a
    dec b
    jr nz ".blank"
    ldh a [hLevelColumn]
    and a a
    jr z ".newScreen"
    ldh a [hLevelPtrHi]
    ld h a
    ldh a [hLevelPtrLo]
    ld l a
    jr ".segment"                       -- continue after the previous column
    label ".newScreen"
    -- every level bank has its table at the same address, so the label of bank 2 serves for all
    ld hl LevelScreensTable_Bank2
    ldh a [hLevelIndex]
    add a a
    ld e a
    ld d 0x00
    add hl de
    ld e [hl]                           -- screen list of this level
    inc hl
    ld d [hl]
    push de
    pop hl
    ldh a [hLevelScreen]
    add a a
    ld e a
    ld d 0x00
    add hl de
    ld a [hli]                          -- low byte of the screen address: no screen may start at $xxFF
    cp a LEVEL_END
    jr z ".levelEnd"
    ld e a                              -- screen data
    ld d [hl]
    push de
    pop hl
    label ".segment"
    ld a [hli]
    cp a LEVEL_COLUMN_END
    jr z ".done"
    ld de wColumnBuffer
    ld b a
    and a 0xF0                          -- first row
    swap a
    add a e
    ld e a
    ld a b
    and a 0x0F                          -- count
    jr nz ".count"
    ld a 0x10                           -- 0 = a full column
    label ".count"
    ld b a
    label ".tile"
    ld a [hli]
    cp a LEVEL_FILL
    jr z ".fill"
    ld [de] a
    -- four tiles have a content byte in the lists of the level; VBlank stores it with the tile
    cp a TILE_PIPE_ENTRANCE
    jr nz ".tileBlock"
    call PipeEntranceLookup
    jr ".nextTile"
    label ".tileBlock"
    cp a TILE_DISGUISED_BLOCK
    jr nz ".tileHidden"
    call BlockLookup
    jr ".nextTile"
    label ".tileHidden"
    cp a TILE_HIDDEN_BLOCK
    jr nz ".tileMarked"
    call BlockLookup
    jr ".nextTile"
    label ".tileMarked"
    cp a TILE_MARKED_BLOCK
    call z BlockLookup
    label ".nextTile"
    inc e
    dec b
    jr nz ".tile"
    jr ".segment"
    label ".levelEnd"
    ld hl wPastLevelEnd
    inc [hl]
    ret
    label ".done"
    ld a h
    ldh [hLevelPtrHi] a
    ld a l
    ldh [hLevelPtrLo] a
    ldh a [hLevelColumn]
    inc a
    cp a SCREEN_COLUMNS
    jr nz ".store"
    ld hl hLevelScreen
    inc [hl]
    xor a a
    label ".store"
    ldh [hLevelColumn] a
    ldh a [hScrollX]
    ld [wColumnDecodeScroll] a          -- for ColumnPending
    ld a COLUMN_READY
    ldh [hColumnState] a
    ret
    label ".fill"
    ld a [hl]                           -- the four special tiles get no content byte here
    label ".fillLoop"
    ld [de] a
    inc e
    dec b
    jr nz ".fillLoop"
    inc hl
    jp ".segment"

-- Copies a decoded column to the tile map, rows 2-17, and stores the contents of its special blocks in the shadow map.
-- VBlank only, or with the display off: it does not wait for VRAM.
-- Keeps: C.
copyColumnToTileMap :: Asm ()
copyColumnToTileMap = do
    label CopyColumnToTileMap
    ldh a [hColumnState]
    cp a COLUMN_READY
    ret nz
    ldh a [hColumnDest]
    ld l a
    inc a                               -- next column, wrapping in the 32 columns of map row 2
    cp a 0x60
    jr nz ".start"
    ld a 0x40
    label ".start"
    ldh [hColumnDest] a
    ld h (high vBGMap0)                 -- map row 2: the two rows above are the status bar
    ld de wColumnBuffer
    ld b 0x10                           -- rows
    label ".row"
    push hl
    ld a h
    add a SHADOW_PAGES
    ld h a
    ld [hl] 0x00                        -- forget the content of the block that was here
    pop hl
    ld a [de]
    ld [hl] a
    cp a TILE_PIPE_ENTRANCE
    jr nz ".tileBlock"
    call PipeEntranceStore
    jr ".next"
    label ".tileBlock"
    cp a TILE_DISGUISED_BLOCK
    jr nz ".tileHidden"
    call StoreBlockContent
    jr ".next"
    label ".tileHidden"
    cp a TILE_HIDDEN_BLOCK
    jr nz ".tileMarked"
    call StoreBlockContent
    jr ".next"
    label ".tileMarked"
    cp a TILE_MARKED_BLOCK
    call z StoreBlockContent
    label ".next"
    inc e
    push de
    ld de 0x0020
    add hl de
    pop de
    dec b
    jr nz ".row"
    ld a COLUMN_COPIED
    ldh [hColumnState] a
    ret
