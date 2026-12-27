{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Bonus.Screen where

import Game.Common

-- Names used only in this module
pattern BonusPrizeOrder = Sym "BonusPrizeOrder"

source :: Source
source = sourceFile "bonus/screen"
    [ section "Bonus Clear Screen" ROM0
        [ bonusClearScreen
        , bonusDrawScreen
        , bonusPrizeOrder
        , bonusDrawLadder
        ]
    ]

-- SECTION "Bonus Clear Screen"

-- Bonus game, the states that live in bank 0: clear the screen, draw it, draw or erase a ladder.

-- GS_BONUS_CLEAR: start the music, clear the sprites and the tile map, write the lives count. LevelEndChoice has
-- already mapped bank 2 for the handlers that follow. The display is switched off without waiting for VBlank.
bonusClearScreen :: Asm ()
bonusClearScreen = do
    label BonusClearScreen
    ld hl wSongRequest
    ld a SONG_BONUS
    ld [hl] a
    xor a a
    ldh [rLCDC] a
    ldh [hScrollX] a
    ld hl wOAMBuffer
    ld b 0xA0                           -- 40 entries
    label ".sprites"
    ld [hli] a
    dec b
    jr nz ".sprites"
    ld hl vBGMap0
    -- 3 x 255 cells: rows 0-22 and most of row 23
    ld b 0xFF
    ld c 0x03
    ld a TILE_BLANK
    label ".map"
    ld [hli] a
    dec b
    jr nz ".map"
    ld b 0xFF
    dec c
    jr nz ".map"
    ld de (vBGMap0 + 32 * 4 + 11)       -- units of the lives count
    ld a [wLives]                       -- BCD
    ld b a
    and a 0x0F
    ld [de] a
    dec e                               -- tens
    ld a b
    and a 0xF0
    swap a
    ld [de] a
    ld a LCDC_BONUS
    ldh [rLCDC] a
    ld a GS_BONUS_DRAW
    ldh [hGameState] a
    ret

-- GS_BONUS_DRAW: draw the bonus screen with the display off. A frame around the 20 x 18 cells, the title in row 2,
-- the lives count in row 4, four floors in rows 7, 10, 13 and 16, and in the row above each floor its prize (column
-- 18) behind a multiplication sign.
bonusDrawScreen :: Asm ()
bonusDrawScreen = do
    label BonusDrawScreen
    xor a a
    ldh [rLCDC] a
    ld hl vBGMap0
    ld a 0xF5                           -- top left corner
    ld [hli] a
    ld b 0x12
    ld a 0x9F
    label ".topEdge"
    ld [hli] a
    dec b
    jr nz ".topEdge"
    ld a 0xFC                           -- top right corner
    ld [hl] a
    ld de 0x0020
    ld l e                              -- row 1, column 0
    ld b 0x10
    ld c 0x02                           -- left edge, then right edge
    ld a 0xF8                           -- vertical edge
    label ".sideEdge"
    ld [hl] a
    add hl de
    dec b
    jr nz ".sideEdge"
    ld l 0x33                           -- row 1, column 19
    dec h
    dec h
    ld b 0x10
    dec c
    jr nz ".sideEdge"
    ld hl (vBGMap0 + 32 * 17 + 0)
    ld a 0xFF                           -- bottom left corner
    ld [hli] a
    ld b 0x12
    ld a 0x9F
    label ".bottomEdge"
    ld [hli] a
    dec b
    jr nz ".bottomEdge"
    ld a 0xE9                           -- bottom right corner
    ld [hl] a
    ld hl (vBGMap0 + 32 * 2 + 5)        -- title
    ld a (char 'B')
    ld [hli] a
    ld a (char 'O')
    ld [hli] a
    dec a                               -- N
    ld [hli] a
    ld a (char 'U')
    ld [hli] a
    ld a (char 'S')
    ld [hli] a
    inc l                               -- the space
    ld a (char 'G')
    ld [hli] a
    ld a (char 'A')
    ld [hli] a
    ld a (char 'M')
    ld [hli] a
    ld a (char 'E')
    ld [hl] a
    -- row 4: the player's head, a gap, the multiplication sign; BonusClearScreen wrote the digits
    ld hl (vBGMap0 + 32 * 4 + 7)
    ld a 0xE4
    ld [hli] a
    inc l
    ld a (char '*')
    ld [hl] a
    ld l 0xE1                           -- row 7, column 1
    ld a TILE_BONUS_FLOOR
    ld b 0x12
    label ".floor1"
    ld [hli] a
    dec b
    jr nz ".floor1"
    ld l 0xD1                           -- row 6, column 17
    ld a (char '*')
    ld [hli] a
    ld l 0x41                           -- row 10, column 1
    inc h
    ld a TILE_BONUS_FLOOR
    ld b 0x12
    label ".floor2"
    ld [hli] a
    dec b
    jr nz ".floor2"
    ld l 0x31                           -- row 9, column 17
    ld a (char '*')
    ld [hli] a
    ld l 0xA1                           -- row 13, column 1
    ld a TILE_BONUS_FLOOR
    ld b 0x12
    label ".floor3"
    ld [hli] a
    dec b
    jr nz ".floor3"
    ld l 0x91                           -- row 12, column 17
    ld a (char '*')
    ld [hli] a
    ld l 0x01                           -- row 16, column 1
    inc h
    ld a TILE_BONUS_FLOOR
    ld b 0x12
    label ".floor4"
    ld [hli] a
    dec b
    jr nz ".floor4"
    ld l 0xF1                           -- row 15, column 17
    dec h
    ld a (char '*')
    ld [hli] a

-- The prizes: four consecutive bytes, starting at offset 1-4 (random), are written from floor 1 down. As data the
-- eight bytes are 0, 1, 2, flower, 3, 1, 2, flower, where 1-3 is a number of lives. The code above falls through
-- them, so they are also executed: another order must still decode to harmless instructions.
bonusPrizeOrder :: Asm ()
bonusPrizeOrder = do
    label BonusPrizeOrder
    nop                                 -- 0: never read as a prize
    ld bc 0xE502                        -- 1, 2, TILE_BONUS_FLOWER
    inc bc                              -- 3
    ld bc 0xE502                        -- 1, 2, TILE_BONUS_FLOWER
    ld de BonusPrizeOrder
    ldh a [rDIV]
    and a 0x03
    inc a
    label ".seek"
    inc de
    dec a
    jr nz ".seek"
    ld hl (vBGMap0 + 32 * 6 + 18)       -- prize of floor 1
    ld bc (32 * 3)                      -- three map rows down
    label ".cell"
    ld a [de]
    ld [hl] a
    inc de
    add hl bc
    ld a l
    cp a (low (vBGMap0 + 32 * 18 + 18)) -- past the fourth cell
    jr nz ".cell"
    ld a LCDC_BONUS
    ldh [rLCDC] a
    ld a GS_BONUS_SETUP
    ldh [hGameState] a
    ret

-- GS_BONUS_LADDER_DRAW: write the four tiles of wBonusLadderTiles downwards from wBonusMapAddr, then return to
-- GS_BONUS_SELECT. The same four cells are written three times over (17 times for the first ladder after a new game,
-- the value left by InitGameVars). The display is on and nothing waits for a blanking period: the repetition
-- probably makes sure that each write lands at least once.
bonusDrawLadder :: Asm ()
bonusDrawLadder = do
    label BonusDrawLadder
    ld bc 32
    label ".pass"
    ld de wBonusLadderTiles
    ld a [wBonusMapAddr]
    cp a ((high vBGMap0) + 2)           -- never true with the addresses BonusSelect stores
    jr z ".reset"
    ld h a
    ld a [wBonusMapAddr + 1]
    ld l a
    label ".tile"
    ld a [de]
    ld [hl] a
    inc de
    add hl bc
    push hl
    ld hl wBonusLadderRows
    dec [hl]
    ld a [hl]
    pop hl
    and a a
    jr nz ".tile"
    ld a 0x04
    ld [wBonusLadderRows] a
    push hl
    ld hl wBonusLadderPasses
    dec [hl]
    ld a [hl]
    pop hl
    and a a
    jr nz ".pass"
    ld a 0x03
    ld [wBonusLadderPasses] a
    label ".end"
    ld a GS_BONUS_SELECT
    ldh [hGameState] a
    ret
    label ".reset"
    xor a a
    ld [wBonusSelectStep] a
    jr ".end"
