{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Level.NextLevel where

import Game.Common

-- Names used only in this module
pattern NextLevelTiles = Sym "NextLevelTiles"
pattern WorldSpriteTiles = Sym "WorldSpriteTiles"
pattern WorldBackgroundTiles = Sym "WorldBackgroundTiles"

source :: Source
source = sourceFile "level/next_level"
    [ section "Next Level" ROM0
        [ nextLevel
        , mapWorldBank
        , nextLevelTiles
        , nextLevelDone
        , worldSpriteTiles
        ]
    ]

-- SECTION "Next Level"

-- State GS_NEXT_LEVEL: moves on to the next level, then loads the tiles of its world. Waits for hTimer and for the end
-- of a noise effect. The index wraps after 4-3, but 4-3 leads to the ending and does not come here.
nextLevel :: Asm ()
nextLevel = do
    label NextLevel
    ld hl hTimer
    ld a [hl]
    and a a
    ret nz
    ld a [wNoiseSfxPlaying]
    and a a
    ret nz
    ldh a [hLevelIndex]
    inc a
    cp a (LEVEL_INDEX_4_3 + 1)
    jr nz ".indexOk"
    xor a a
    label ".indexOk"
    ldh [hLevelIndex] a
    ldh a [hLevel]
    inc a
    ld b a
    and a 0x0F
    cp a 0x04
    ld a b
    jr nz ".levelOk"
    add a 0x0D                          -- x-4 becomes (x+1)-1
    label ".levelOk"
    ldh [hLevel] a

-- Maps the bank of a world, loads its tiles and goes to GS_RESTART_LEVEL. Clobbers everything; ends with interrupts
-- and display on.
-- In: A = level code (world << 4 | level).
mapWorldBank :: Asm ()
mapWorldBank = do
    label MapWorldBank
    and a 0xF0
    swap a
    cp a 0x01
    ld c 0x02
    jr z NextLevelWorld1Tiles
    cp a 0x02
    ld c 0x01
    jr z ".mapBank"
    cp a 0x03
    ld c 0x03
    jr z ".mapBank"
    ld c 0x01
    label ".mapBank"
    ld b a
    di                                  -- until NextLevelDone
    ld a c
    ld [rROMB] a
    ldh [hCurBank] a
    -- falls through
    assert (here .==. NextLevelTiles)

-- Loads the tiles of worlds 2-4 over those of world 1: 61 sprite tiles from $8A00, 63 background tiles from $9310.
-- World 1 goes through NextLevelWorld1Tiles.
-- In: B = world, its bank mapped, interrupts off.
nextLevelTiles :: Asm ()
nextLevelTiles = do
    label NextLevelTiles
    xor a a
    ldh [rLCDC] a
    ld a b
    dec a
    dec a
    sla a                               -- word index, from world 2
    ld d 0x00
    ld e a
    ld hl WorldSpriteTiles
    push de
    add hl de
    ld e [hl]
    inc hl
    ld d [hl]
    ld hl (vTiles1 + 16 * 32)
    label ".spriteTile"
    ld a [de]
    ld [hli] a
    inc de
    push hl
    ld bc 0x7230                        -- ends when HL reaches $8DD0
    add hl bc
    pop hl
    jr nc ".spriteTile"
    pop de
    ld hl WorldBackgroundTiles
    add hl de
    ld e [hl]
    inc hl
    ld d [hl]
    push de
    ld hl (vTiles2 + 16 * 49)
    label ".backgroundTile"
    ld a [de]
    ld [hli] a
    inc de
    ld a h                              -- ends at $9700
    cp a 0x97
    jr nz ".backgroundTile"
    pop hl
    -- keep the second bit plane of tile $5D, the one that AnimateTile swaps
    ld de (16 * (0x5D - 0x31) + 1)
    add hl de
    ld de wAnimTileFrames
    ld b 0x08
    label ".savePlane"
    ld a [hli]
    ld [de] a
    inc hl                              -- skip the other plane
    inc de
    dec b
    jr nz ".savePlane"

-- Display and interrupts back on, then GS_RESTART_LEVEL from the first screen of the level.
nextLevelDone :: Asm ()
nextLevelDone = do
    label NextLevelDone
    xor a a                             -- forget interrupts requested meanwhile
    ldh [rIF] a
    ld a LCDC_GAME
    ldh [rLCDC] a
    ei
    ld a 0x03
    ldh [hLevelScreen] a
    xor a a
    ld [wPastLevelEnd] a
    ldh [hInRoom] a
    ld a GS_RESTART_LEVEL
    ldh [hGameState] a
    call LevelObjectsReset
    ret

-- Tiles of worlds 2, 3 and 4, each in the bank of its world.
worldSpriteTiles :: Asm ()
worldSpriteTiles = do
    label WorldSpriteTiles
    dw [Gfx_World2_Sprites]             -- world 2
    dw [Gfx_World3_Sprites]             -- world 3
    dw [Gfx_World4_Sprites]             -- world 4
    label WorldBackgroundTiles
    dw [Gfx_World2_Background]          -- world 2
    dw [Gfx_World3_Background]          -- world 3
    dw [Gfx_World4_Background]          -- world 4
