{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.System.Memory where

import Game.Common

-- Names used only in this module
pattern FillBlankMap = Sym "FillBlankMap"

source :: Source
source = sourceFile "system/memory"
    [ section "Clear Tile Maps" ROM0
        [ clearTileMaps
        , fillBlankMap
        , fillBlank
        , copyBytes
        ]
    ]

-- SECTION "Clear Tile Maps"

-- Fill the first tile map with blank cells. Display off. Clobbers A, BC, HL.
clearTileMaps :: Asm ()
clearTileMaps = do
    label ClearTileMaps
    ld hl (vBGMap0 + 32 * 31 + 31)

-- Same for the 1024 bytes that end at HL.
fillBlankMap :: Asm ()
fillBlankMap = do
    label FillBlankMap
    ld bc 0x0400

-- Write BC blank tiles downwards from HL (HL = last byte of the area).
fillBlank :: Asm ()
fillBlank = do
    label FillBlank
    ld a TILE_BLANK
    ld [hld] a
    dec bc
    ld a b
    or a c
    jr nz FillBlank
    ret

-- Copy bytes upwards.
-- In: HL = source, DE = destination, BC = count (not 0). Out: HL and DE past the end. Clobbers A.
copyBytes :: Asm ()
copyBytes = do
    label CopyBytes
    ld a [hli]
    ld [de] a
    inc de
    dec bc
    ld a b
    or a c
    jr nz CopyBytes
    ret
