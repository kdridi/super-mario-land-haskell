{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Objects.TileProbes where

import Game.Common

-- Names used only in this module
pattern DeadProbeRow8 = Sym "DeadProbeRow8"
pattern DeadProbeLeadingEdge = Sym "DeadProbeLeadingEdge"
pattern ObjProbe_Row8 = Sym "ObjProbe_Row8"
pattern DeadProbeTopRight = Sym "DeadProbeTopRight"
pattern ObjProbe_Top = Sym "ObjProbe_Top"
pattern DeadProbeTopLeft = Sym "DeadProbeTopLeft"

source :: Source
source = sourceFile "objects/tile_probes"
    [ section "Unused Probe" ROM0
        [ deadProbeRow8
        , objProbeLeft
        , objProbeRight
        , objProbeBelow
        , deadProbeLeadingEdge
        , objProbe_Row8
        , objProbeBelowLeft
        , objProbeBelowRight
        , objProbeAbove
        , deadProbeTopRight
        , objProbe_Top
        , deadProbeTopLeft
        ]
    ]

-- SECTION "Unused Probe"

-- What is around an object? Each probe reads the background tile at one point next to the object in hObj.
-- In:    hObjX, hObjY, hObjSize, hScrollX
-- Out:   carry set = free, carry clear = solid (TILE_OBJ_SOLID_MIN to TILE_OBJ_SOLID_END - 1); A = tile;
--        hProbeX, hProbeY = the point
-- `cp min / ret c / cp end / ccf` is this range test.
--
-- The blocks named DeadProbe are never executed. They seem to be an older version, which looked under the front end of the
-- object instead of its left tile.

-- Unused: another ObjProbeBelow. The test of the direction has no effect: `jr` always jumps.
deadProbeRow8 :: Asm ()
deadProbeRow8 = do
    label DeadProbeRow8
    ldh a [hObjX]
    ld c a
    ldh a [hScrollX]
    add a c
    add a 0x04
    ldh [hProbeX] a
    ld c a
    ldh a [hObjDir]
    bit 0 a
    jr ".probe"
    ldh a [hObjSize]
    and a 0x70
    rrca
    add a c
    ldh [hProbeX] a
    label ".probe"
    ldh a [hObjY]
    ldh [hProbeY] a
    call ReadTileAtProbe
    cp a TILE_OBJ_SOLID_MIN
    ret c
    cp a TILE_OBJ_SOLID_END
    ccf
    ret

-- The tile the object enters when it moves left.
objProbeLeft :: Asm ()
objProbeLeft = do
    label ObjProbeLeft
    ldh a [hObjX]
    ld c a
    ldh a [hScrollX]
    add a c
    ldh [hProbeX] a
    ldh a [hObjY]
    ldh [hProbeY] a
    call ReadTileAtProbe
    cp a TILE_OBJ_SOLID_MIN
    ret c
    cp a TILE_OBJ_SOLID_END
    ccf
    ret

-- The tile the object enters when it moves right.
objProbeRight :: Asm ()
objProbeRight = do
    label ObjProbeRight
    ldh a [hObjX]
    ld c a
    ldh a [hScrollX]
    add a c
    add a 0x08
    ld c a
    ldh a [hObjSize]
    and a 0x70
    rrca                                -- width in pixels
    add a c
    sub a 0x08
    ldh [hProbeX] a
    ldh a [hObjY]
    ldh [hProbeY] a
    call ReadTileAtProbe
    cp a TILE_OBJ_SOLID_MIN
    ret c
    cp a TILE_OBJ_SOLID_END
    ccf
    ret

-- The ground under the left tile of the object.
objProbeBelow :: Asm ()
objProbeBelow = do
    label ObjProbeBelow
    ldh a [hObjX]
    ld c a
    ldh a [hScrollX]
    add a c
    add a 0x04                          -- 4 pixels inside the object
    ldh [hProbeX] a
    ld c a
    ldh a [hObjDir]                     -- no effect: both directions take the jump
    bit 0 a
    jr ObjProbe_Row8

-- Unused: would move the point one object width to the right.
deadProbeLeadingEdge :: Asm ()
deadProbeLeadingEdge = do
    label DeadProbeLeadingEdge
    ldh a [hObjSize]
    and a 0x70
    rrca
    add a c
    ldh [hProbeX] a
    assert (here .==. ObjProbe_Row8)

-- End of ObjProbeBelow: Y is one row below the object.
objProbe_Row8 :: Asm ()
objProbe_Row8 = do
    label ObjProbe_Row8
    ldh a [hObjY]
    add a 0x08
    ldh [hProbeY] a
    call ReadTileAtProbe
    cp a TILE_OBJ_SOLID_MIN
    ret c
    cp a TILE_OBJ_SOLID_END
    ccf
    ret

-- The ground under the left end of the object, to turn at ledges.
objProbeBelowLeft :: Asm ()
objProbeBelowLeft = do
    label ObjProbeBelowLeft
    ldh a [hObjX]
    ld c a
    ldh a [hScrollX]
    add a c
    add a 0x03                          -- 3 pixels inside the object
    ldh [hProbeX] a
    ldh a [hObjY]
    add a 0x08
    ldh [hProbeY] a
    call ReadTileAtProbe
    cp a TILE_OBJ_SOLID_MIN
    ret c
    cp a TILE_OBJ_SOLID_END
    ccf
    ret

-- The ground under the right end of the object, to turn at ledges.
objProbeBelowRight :: Asm ()
objProbeBelowRight = do
    label ObjProbeBelowRight
    ldh a [hObjX]
    ld c a
    ldh a [hScrollX]
    add a c
    add a 0x05                          -- + width - 8: 3 pixels inside the object
    ld c a
    ldh a [hObjSize]
    and a 0x70
    rrca                                -- width in pixels
    add a c
    sub a 0x08
    ldh [hProbeX] a
    ldh a [hObjY]
    add a 0x08
    ldh [hProbeY] a
    call ReadTileAtProbe
    cp a TILE_OBJ_SOLID_MIN
    ret c
    cp a TILE_OBJ_SOLID_END
    ccf
    ret

-- The tile at the top of the object, on its left side.
objProbeAbove :: Asm ()
objProbeAbove = do
    label ObjProbeAbove
    ldh a [hObjX]
    ld c a
    ldh a [hScrollX]
    add a c
    add a 0x04                          -- 4 pixels inside the object
    ldh [hProbeX] a
    ld c a
    ldh a [hObjDir]                     -- no effect, as in ObjProbeBelow
    bit 0 a
    jr ObjProbe_Top

-- Unused: would move the point one object width to the right.
deadProbeTopRight :: Asm ()
deadProbeTopRight = do
    label DeadProbeTopRight
    ldh a [hObjSize]
    and a 0x70
    rrca
    add a c
    ldh [hProbeX] a
    assert (here .==. ObjProbe_Top)

-- End of ObjProbeAbove: Y is the top row of the object.
objProbe_Top :: Asm ()
objProbe_Top = do
    label ObjProbe_Top
    ldh a [hObjSize]
    and a 0x07                          -- height in tiles
    dec a
    swap a                              -- (height - 1) * 8 pixels
    rrca
    ld c a
    ldh a [hObjY]
    sub a c
    ldh [hProbeY] a
    call ReadTileAtProbe
    cp a TILE_OBJ_SOLID_MIN
    ret c
    cp a TILE_OBJ_SOLID_END
    ccf
    ret

-- Unused: the top left corner, then the top right one. The second subtracts the position instead of adding it, so its X is
-- wrong.
deadProbeTopLeft :: Asm ()
deadProbeTopLeft = do
    label DeadProbeTopLeft
    ldh a [hObjX]
    ld c a
    ldh a [hScrollX]
    add a c
    add a 0x03
    ldh [hProbeX] a
    ldh a [hObjSize]
    and a 0x07                          -- height in tiles
    dec a
    swap a                              -- (height - 1) * 8 pixels
    rrca
    ld c a
    ldh a [hObjY]
    sub a c
    ldh [hProbeY] a
    call ReadTileAtProbe
    cp a TILE_OBJ_SOLID_MIN
    ret c
    cp a TILE_OBJ_SOLID_END
    ccf
    ret
    label ".topRight"
    ldh a [hObjX]
    ld c a
    ldh a [hScrollX]
    add a c
    add a 0x05
    ld c a
    ldh a [hObjSize]
    and a 0x70
    rrca
    sub a c                             -- should be add
    sub a 0x08
    ldh [hProbeX] a
    ldh a [hObjSize]
    and a 0x07
    dec a
    swap a
    rrca
    ld c a
    ldh a [hObjY]
    sub a c
    ldh [hProbeY] a
    call ReadTileAtProbe
    cp a TILE_OBJ_SOLID_MIN
    ret c
    cp a TILE_OBJ_SOLID_END
    ccf
    ret
