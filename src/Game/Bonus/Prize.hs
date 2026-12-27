{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Bonus.Prize where

import Game.Common

-- Names used only in this module
pattern FLOWER_FLASH_END = Sym "FLOWER_FLASH_END"
pattern AWARD_Y = Sym "AWARD_Y"
pattern AWARD_X = Sym "AWARD_X"
pattern BonusAward = Sym "BonusAward"

source :: Source
source = sourceFileWith "bonus/prize" constants
    [ section "Bonus Prize" ROMX
        [ bonusPrize
        , bonusAward
        ]
    ]

constants :: Asm ()
constants = do
    equ FLOWER_FLASH_END 0x28           -- wBonusPrize at the end of the flower flashing (starts at BONUS_PRIZE_FLOWER)
    equ AWARD_Y 0x38                    -- where the figure stands to jump against the lives count
    equ AWARD_X 0x58

-- SECTION "Bonus Prize"

-- End of the bonus game: find the prize of the floor reached, then pay it with an animation.

-- GS_BONUS_PRIZE. First call (wBonusPrize = 0): blank the three prizes not reached, read the map tile beside the
-- figure, choose the prize code (BONUS_PRIZE_*) and its song. Later calls go to BonusAward. The prize is told by its
-- tile: 3 and 2 are lives, TILE_BONUS_FLOWER the fire power, anything else one life. The flower gives nothing to a
-- player who already has the fire power.
-- The map is written with the display on and without waiting; the blanking runs twice, probably for that reason.
bonusPrize :: Asm ()
bonusPrize = do
    label BonusPrize
    ld a [wBonusPrize]
    and a a
    jp nz BonusAward
    ld c 0x02                           -- two passes
    label ".blankPass"
    -- row 6: the multiplication sign and the prize of floor 1
    ld hl (vBGMap0 + 32 * 6 + 17)
    ld de (32 * 3)                      -- three map rows
    ld a [wOAMBuffer + 4 * 12]          -- tells the floor
    ld b a
    cp a BONUS_ROW1_Y                   -- floor reached: keep its prize
    jr z ".row2"
    ld a TILE_BLANK
    ld [hli] a
    ld [hld] a
    label ".row2"
    add hl de
    ld a b
    cp a BONUS_ROW2_Y
    jr z ".row3"
    ld a TILE_BLANK
    ld [hli] a
    ld [hld] a
    label ".row3"
    add hl de
    ld a b
    cp a BONUS_ROW3_Y
    jr z ".row4"
    ld a TILE_BLANK
    ld [hli] a
    ld [hld] a
    label ".row4"
    add hl de
    ld a b
    cp a BONUS_ROW4_Y
    jr z ".passEnd"
    ld a TILE_BLANK
    ld [hli] a
    ld [hl] a
    label ".passEnd"
    dec c
    jr nz ".blankPass"
    label ".readPrize"
    ld hl (wOAMBuffer + 4 * 12 + 1)
    ld a [hld]                          -- 24 px right of the figure: the prize column
    add a 0x18
    ldh [hProbeX] a
    ld a [hl]                           -- the prize row is that of the lower half
    add a 0x08
    ldh [hProbeY] a
    call ReadTileAtProbe
    ld a [hl]
    cp a 0x03
    jr z ".three"
    cp a TILE_BONUS_FLOWER
    jr z ".flower"
    cp a 0x02
    jr z ".two"
    ld a BONUS_PRIZE_ONE_LIFE
    ld [wBonusPrize] a
    label ".music"
    ld hl wSongRequest
    ld a SONG_BONUS_PRIZE
    ld [hl] a
    ret
    label ".two"
    ld a BONUS_PRIZE_TWO_LIVES
    ld [wBonusPrize] a
    jr ".music"
    label ".three"
    ld a BONUS_PRIZE_THREE_LIVES
    ld [wBonusPrize] a
    jr ".music"
    label ".flower"
    ldh a [hFirePower]
    and a a
    jr z ".new"
    ld hl wSongRequest                  -- already owned: nothing given
    ld a SONG_BONUS_NO_PRIZE
    ld [hl] a
    ld a BONUS_PRIZE_NONE
    ld [wBonusPrize] a
    ret
    label ".new"
    ld a BONUS_PRIZE_FLOWER
    ld [wBonusPrize] a
    jr ".music"

-- Pay the prize, one call per frame. Three phases, by wBonusPrize:
-- BONUS_PRIZE_FLOWER and up: every 3 calls the figure flips between its small and big tiles while the code counts
-- up; at FLOWER_FLASH_END the player is big with fire power. A player who is already big skips the flashing. The
-- number of flips must stay odd for the figure to end big.
-- 2-4 (lives left to pay + 1): the figure is placed under the lives count and jumps against it, one step every 4
-- calls: up 5 px, one life, down 5 px, code - 1.
-- BONUS_PRIZE_NONE: wait, reset the variables for the next bonus game, GS_BONUS_EXIT.
-- The figure is OAM entries 12-15, laid out as in BonusSetup.
bonusAward :: Asm ()
bonusAward = do
    label BonusAward
    ld a [wBonusPrize]
    cp a BONUS_PRIZE_FLOWER
    jr nc ".flower"
    cp a BONUS_PRIZE_ONE_LIFE
    jp nc ".lives"
    label ".end"
    ld a [wBonusEndWait]                -- final pause
    dec a
    ld [wBonusEndWait] a
    ret nz
    ld a 0x40
    ld [wBonusEndWait] a                -- for the next bonus game
    xor a a
    ld [wBonusPrize] a
    ld [wBonusAnimIndex] a
    ld [wBonusMusicOn] a
    ld [wBonusFlashBig] a
    ld [wBonusAwardCount] a
    inc a
    ld [wBonusWalkTimer] a
    ld a 0x40                           -- the first flower flip or lives step will come after 64 calls
    ld [wBonusFlashDivider] a
    ld a GS_BONUS_EXIT
    ldh [hGameState] a
    ret
    label ".flower"
    ld a [wBonusFlashDivider]
    dec a
    ld [wBonusFlashDivider] a
    ret nz
    ld a 0x03
    ld [wBonusFlashDivider] a
    ld a [wBonusPrize]                  -- the prize code is also the flash counter
    inc a
    ld [wBonusPrize] a
    cp a FLOWER_FLASH_END
    jr z ".flowerDone"
    ld a [wBonusMusicOn]                -- first flip only: the sound effect
    and a a
    jr nz ".flip"
    inc a
    ld [wBonusMusicOn] a
    ld hl wSfxRequest
    ld a SFX_POWER_UP
    ld [hl] a
    ldh a [hPower]                      -- already big: no flashing
    cp a POWER_BIG
    jr z ".flowerDone"
    label ".flip"
    ld hl (wOAMBuffer + 4 * 12 + 2)     -- tile byte of the first sprite
    ld b 0x04
    ld a [wBonusFlashBig]
    and a a
    jr nz ".toSmall"
    inc a
    ld [wBonusFlashBig] a
    label ".bigLoop"
    ld a [hl]
    add a BONUS_TILES_BIG
    ld [hli] a
    inc l
    inc l
    inc l
    dec b
    jr nz ".bigLoop"
    ret
    label ".toSmall"
    dec a
    ld [wBonusFlashBig] a
    label ".smallLoop"
    ld a [hl]
    sub a BONUS_TILES_BIG
    ld [hli] a
    inc l
    inc l
    inc l
    dec b
    jr nz ".smallLoop"
    ret
    label ".flowerDone"
    ld a BONUS_PRIZE_NONE
    ld [wBonusPrize] a
    inc a                               -- 2 = POWER_BIG; the same value for the fire power
    ldh [hPower] a
    ldh [hFirePower] a
    ret
    label ".lives"
    ld a [wBonusFlashDivider]
    dec a
    ld [wBonusFlashDivider] a
    ret nz
    ld a 0x04
    ld [wBonusFlashDivider] a
    ld a [wBonusAwardCount]             -- 0 = place the figure first
    and a a
    jr nz ".animate"
    ld hl (wOAMBuffer + 4 * 12)         -- top left
    ld a AWARD_Y
    ld b a
    ld [hli] a
    ld a AWARD_X
    ld c a
    ld [hli] a
    inc l
    inc l
    ld a b                              -- top right
    ld [hli] a
    ld a c
    add a 0x08
    ld [hli] a
    inc l
    inc l
    ld a b                              -- bottom left
    add a 0x08
    ld b a
    ld [hli] a
    ld a c
    ld [hli] a
    inc l
    inc l
    ld a b
    ld [hli] a
    ld a c
    add a 0x08
    ld [hli] a
    xor a a
    inc a                               -- 1 = placed
    ld [wBonusAwardCount] a
    ret
    label ".animate"
    ld hl (wOAMBuffer + 4 * 12)
    ld a [wBonusAwardStep]              -- 0 rising, 1 falling, 2 landing
    cp a 0x02
    jp z ".land"
    and a a
    jr nz ".fall"
    ld a [hl]                           -- top left: 1 px up
    dec a
    ld [hli] a
    inc l
    ld a 0x08                           -- jumping pose
    ld b a
    ldh a [hPower]
    cp a POWER_BIG
    jr nz ".riseTiles"
    ld a b
    add a BONUS_TILES_BIG
    ld b a
    label ".riseTiles"
    ld a b
    ld [hli] a
    inc l
    ld a [hl]                           -- top right
    dec a
    ld [hli] a
    inc l
    ld a b
    inc a
    ld [hli] a
    inc l
    ld a [hl]                           -- bottom left
    dec a
    ld [hli] a
    inc l
    ld a b
    add a 0x10
    ld b a
    ld [hli] a
    inc l
    ld a [hl]                           -- bottom right
    dec a
    ld [hli] a
    inc l
    ld a b
    inc a
    ld [hl] a
    ld a [wBonusAwardCount]
    inc a
    ld [wBonusAwardCount] a
    cp a 0x06                           -- five steps up: the count is hit
    ret nz
    label ".oneLife"
    ld hl wSfxRequest
    ld a SFX_EXTRA_LIFE
    ld [hl] a
    ld a [wLives]
    and a a
    cp a LIVES_MAX
    jr nc ".lifeDone"
    add a 0x01                          -- not inc: daa needs the carries
    daa
    ld [wLives] a
    -- Redraw the lives count, straight to video RAM without waiting for a blanking period
    ld de (vBGMap0 + 32 * 4 + 11)
    ld a [wLives]
    ld b a
    and a 0x0F
    ld [de] a
    dec e                               -- tens
    ld a b
    and a 0xF0
    swap a
    ld [de] a
    label ".lifeDone"
    ld a 0x01                           -- falling phase
    ld [wBonusAwardCount] a
    ld [wBonusAwardStep] a
    ret
    label ".fall"
    ld a [hl]
    inc a
    ld [hli] a
    inc l
    inc l
    inc l
    ld a [hl]
    inc a
    ld [hli] a
    inc l
    inc l
    inc l
    ld a [hl]
    inc a
    ld [hli] a
    inc l
    inc l
    inc l
    ld a [hl]
    inc a
    ld [hl] a
    ld a [wBonusAwardCount]
    inc a
    ld [wBonusAwardCount] a
    cp a 0x05                           -- four steps down
    ret nz
    ld hl wSfxRequest                   -- (HL is not used)
    ld a 0x02                           -- landing phase
    ld [wBonusAwardStep] a
    ret
    label ".land"
    ld a [hl]                           -- top left: last px down, standing pose
    inc a
    ld [hli] a
    inc l
    xor a a                             -- standing pose
    ld b a
    ldh a [hPower]
    cp a POWER_BIG
    jr nz ".landTiles"
    ld a b
    add a BONUS_TILES_BIG
    ld b a
    label ".landTiles"
    ld a b
    ld [hli] a
    inc l
    ld a [hl]                           -- top right
    inc a
    ld [hli] a
    inc l
    ld a b
    inc a
    ld [hli] a
    inc l
    ld a [hl]                           -- bottom left
    inc a
    ld [hli] a
    inc l
    ld a b
    add a 0x10
    ld b a
    ld [hli] a
    inc l
    ld a [hl]                           -- bottom right
    inc a
    ld [hli] a
    inc l
    ld a b
    inc a
    ld [hl] a
    xor a a
    ld [wBonusAwardCount] a
    ld [wBonusAwardStep] a
    ld a [wBonusPrize]                  -- one life paid
    dec a
    ld [wBonusPrize] a
    ret
