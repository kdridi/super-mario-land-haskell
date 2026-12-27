{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.System.Vram where

import Game.Common

-- Names used only in this module
pattern ProbeToTileAddr = Sym "ProbeToTileAddr"

source :: Source
source = sourceFile "system/vram"
    [ section "Read Tile At Probe" ROM0
        [ readTileAtProbe
        ]
    , section "Load Common Tiles" ROM0
        [ loadCommonTiles
        , drawStatusBarRows
        ]
    , section "Probe To Tile Addr" ROM0
        [ probeToTileAddr
        , tileAddrToProbe
        ]
    ]

-- SECTION "Read Tile At Probe"

-- Background tile under a point, the base of every collision test. It is read twice, each time after waiting for
-- HBlank, and the two values are ANDed: a read that comes too late returns $FF and does no harm.
-- In: hProbeY, hProbeX = point in background pixels, with the origin of sprites (8, 16). Out: A = tile id, HL = its
-- map address (also in hTileAddrHi / hTileAddrLo). Clobbers B, DE. Takes up to two scan lines.
readTileAtProbe :: Asm ()
readTileAtProbe = do
    label ReadTileAtProbe
    call ProbeToTileAddr
    label ".wait1"
    ldh a [rSTAT]
    and a STAT_MODE_MASK
    jr nz ".wait1"
    ld b [hl]
    label ".wait2"
    ldh a [rSTAT]
    and a STAT_MODE_MASK
    jr nz ".wait2"
    ld a [hl]
    and a b
    ret

-- SECTION "Load Common Tiles"

-- Load the tiles shared by all the worlds, and save one bit plane of the animated background tile $5D for
-- AnimateTile. Display off, bank 2 mapped. Clobbers everything.
loadCommonTiles :: Asm ()
loadCommonTiles = do
    label LoadCommonTiles
    ld hl Gfx_Background
    ld de vTiles2
    ld bc (16 * 128)                    -- 128 tiles
    call CopyBytes
    ld hl Gfx_Common
    ld de vTiles0
    ld bc (16 * 256)                    -- 256 tiles
    call CopyBytes
    ld hl (Gfx_Background + 16 * 0x5D + 1)
    ld de wAnimTileFrames
    ld b 0x08
    label ".anim"
    ld a [hli]
    ld [de] a
    inc hl                              -- every second byte
    inc de
    dec b
    jr nz ".anim"
    ret

-- Copy the two status bar rows to the tile map. Display off. Clobbers A, B, DE, HL.
drawStatusBarRows :: Asm ()
drawStatusBarRows = do
    label DrawStatusBarRows
    ld hl StatusBarRows
    ld de vBGMap0
    ld b 0x02
    label ".cell"
    ld a [hli]
    ld [de] a
    inc e
    ld a e
    and a 0x1F                          -- column
    cp a SCREEN_COLUMNS
    jr nz ".cell"
    ld e 0x20                           -- map row 1
    dec b
    jr nz ".cell"
    ret

-- SECTION "Probe To Tile Addr"

-- Tile-map address of the point hProbeY / hProbeX: row = (Y - 16) / 8, column = (X - 8) / 8.
-- Out: HL, hTileAddrHi / hTileAddrLo. Clobbers A, B, DE.
probeToTileAddr :: Asm ()
probeToTileAddr = do
    label ProbeToTileAddr
    ldh a [hProbeY]                     -- row
    sub a 0x10
    srl a
    srl a
    srl a
    ld de 0x0000
    ld e a
    ld hl vBGMap0
    ld b 0x20                           -- HL + 32 * row
    label ".row"
    add hl de
    dec b
    jr nz ".row"
    ldh a [hProbeX]                     -- column
    sub a 0x08
    srl a
    srl a
    srl a
    ld de 0x0000
    ld e a
    add hl de
    ld a h
    ldh [hTileAddrHi] a
    ld a l
    ldh [hTileAddrLo] a
    ret

-- Point for a tile-map address. X is that of the cell, but Y is 24 px above the one ProbeToTileAddr would map to
-- this row (8 * row - 8); the only caller that uses Y adds $14 to it. Reason of the offset unknown.
-- In: hTileAddrHi / hTileAddrLo. Out: hProbeY, hProbeX. Clobbers A, B, DE.
tileAddrToProbe :: Asm ()
tileAddrToProbe = do
    label TileAddrToProbe
    ldh a [hTileAddrHi]
    ld d a
    ldh a [hTileAddrLo]
    ld e a
    ld b 0x04                           -- E = $80 + 2 * row + bit 4 of the column
    label ".shift"
    rr d
    rr e
    dec b
    jr nz ".shift"
    ld a e
    sub a 0x84                          -- 2 * row - 4
    and a 0xFE
    rlca
    rlca
    add a 0x08
    ldh [hProbeY] a
    ldh a [hTileAddrLo]
    and a 0x1F                          -- column
    rla                                 -- * 8 (the carry is 0)
    rla
    rla
    add a 0x08
    ldh [hProbeX] a
    ret
