{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Level.TileAnimation where

import Game.Common

source :: Source
source = sourceFile "level/tile_animation"
    [ section "Animate Tile" ROM0
        [ animateTile
        , animTileLevelFlags
        ]
    ]

-- SECTION "Animate Tile"

-- Animates background tile $5D in the levels that ask for it: every 8 frames one of its two bit planes is replaced, by
-- the plane of the tile set or by the one in WorldTilePatch. All the cells that show the tile change at once.
-- VBlank only. Keeps: C.
animateTile :: Asm ()
animateTile = do
    label AnimateTile
    ld a [wAnimTileOn]
    and a a
    ret z
    ldh a [hGameState]
    cp a GS_VEHICLE
    ret nc                              -- not in vehicle levels and sequences
    ldh a [hFrameCounter]
    and a 0x07
    ret nz
    ldh a [hFrameCounter]               -- which of the two
    bit 3 a
    jr z ".fromTable"
    ld hl wAnimTileFrames
    jr ".copy"
    label ".fromTable"
    ld hl WorldTilePatch
    ldh a [hLevel]
    and a 0xF0
    sub a 0x10
    rrca                                -- 8 bytes per world
    ld d 0x00
    ld e a
    add hl de
    label ".copy"
    ld de (vTiles2 + 16 * 0x5D + 1)     -- second bit plane of the tile
    ld b 0x08
    label ".loop"
    ld a [hli]
    ld [de] a
    inc de                              -- skip the other plane
    inc de
    dec b
    jr nz ".loop"
    ret

-- 1 = tile $5D is animated in this level.
animTileLevelFlags :: Asm ()
animTileLevelFlags = do
    label AnimTileLevelFlags
    db [0x00, 0x00, 0x01]               -- 1-1, 1-2, 1-3
    db [0x01, 0x01, 0x00]               -- 2-1, 2-2, 2-3
    db [0x00, 0x01, 0x01]               -- 3-1, 3-2, 3-3
    db [0x00, 0x01, 0x00]               -- 4-1, 4-2, 4-3
