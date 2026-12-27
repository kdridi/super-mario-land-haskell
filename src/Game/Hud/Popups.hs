{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Hud.Popups where

import Game.Common

-- Names used only in this module
pattern MovePopups = Sym "MovePopups"

source :: Source
source = sourceFile "hud/popups"
    [ section "Show Points" ROMX
        [ showPoints
        , movePopups
        ]
    ]

-- SECTION "Show Points"

-- Score popups: the small figures (points, 1UP, spinning coin) that rise from the place where something was won.
-- Called every frame in the levels by LevelTimerAndPopups.

-- Start the popup asked for in hPopupValue at hPopupY / hPopupX and add its points, then move all the popups. Codes:
-- 1, 2, 4, 5, 8 = that many hundreds of points; $10, $20, $40, $50, $80 = 1000 to 8000 points; POPUP_LIFE = 1UP and
-- POPUP_COIN = coin, both without points. A second request in the same frame overwrites the first.
-- There are four popups of two sprites each (OAM entries 12-19), used in turn; the oldest is reused. wPopupNext is
-- the low byte of the OAM address of the next one. The code repeats itself for the four of them because their
-- variables are addressed by name, not by index.
-- Clobbers everything.
showPoints :: Asm ()
showPoints = do
    label ShowPoints
    ldh a [hPopupValue]
    ld b a
    and a a
    jp z MovePopups
    ld a [wPopupNext]
    ld l a
    ld h (high wOAMBuffer)
    ld de 0x0008                        -- two sprites
    push hl
    add hl de
    ld a l
    ld [wPopupNext] a
    cp a (low (wOAMBuffer + 4 * 20))    -- past the fourth: back to the first
    jr nz ".slotState"
    ld a (low (wOAMBuffer + 4 * 12))
    ld [wPopupNext] a
    label ".slotState"
    pop hl
    ld c POPUP_FRAMES
    ld d TILE_COIN_SPIN
    ld a l
    cp a (low (wOAMBuffer + 4 * 12))
    jr nz ".slot2"
    ld a c
    ld [wPopupTimer] a
    ld a d
    ld [wPopupTile] a
    ld a b
    cp a POPUP_COIN
    jr nz ".sprites"
    ld [wPopupMode] a
    jr ".sprites"
    label ".slot2"
    cp a (low (wOAMBuffer + 4 * 14))
    jr nz ".slot3"
    ld a c
    ld [wPopupTimer + 1] a
    ld a d
    ld [wPopupTile + 1] a
    ld a b
    cp a POPUP_COIN
    jr nz ".sprites"
    ld [wPopupMode + 1] a
    jr ".sprites"
    label ".slot3"
    cp a (low (wOAMBuffer + 4 * 16))
    jr nz ".slot4"
    ld a c
    ld [wPopupTimer + 2] a
    ld a d
    ld [wPopupTile + 2] a
    ld a b
    cp a POPUP_COIN
    jr nz ".sprites"
    ld [wPopupMode + 2] a
    jr ".sprites"
    label ".slot4"
    ld a c
    ld [wPopupTimer + 3] a
    ld a d
    ld [wPopupTile + 3] a
    ld a b
    cp a POPUP_COIN
    jr nz ".sprites"
    ld [wPopupMode + 3] a
    label ".sprites"
    ldh a [hPopupY]                     -- first sprite
    ld [hli] a
    ldh a [hPopupX]
    ld [hli] a
    ld a b
    ld de 0x5958                        -- tiles '1' and '00'
    cp a 0x01
    jr z ".tiles"
    inc d
    cp a 0x02
    jr z ".tiles"
    inc d
    cp a 0x04
    jr z ".tiles"
    inc d
    cp a 0x05
    jr z ".tiles"
    inc d
    cp a 0x08
    jr z ".tiles"
    ld d 0x59
    dec e                               -- tiles '1' and '000'
    cp a 0x10
    jr z ".tiles"
    inc d
    cp a 0x20
    jr z ".tiles"
    inc d
    cp a 0x40
    jr z ".tiles"
    inc d
    cp a 0x50
    jr z ".tiles"
    inc d
    cp a 0x80
    jr z ".tiles"
    inc d
    ld e 0x5F                           -- tiles '1U' and 'P'
    cp a POPUP_LIFE
    jr z ".tiles"
    ld de ((0xF6 .<<. 8) .|. 0xFE)      -- coin
    label ".tiles"
    ld a d
    ld [hli] a
    inc hl
    ldh a [hPopupY]                     -- second sprite
    ld [hli] a
    ldh a [hPopupX]
    add a 0x08
    ld [hli] a
    ld a e
    ld [hl] a
    xor a a
    ldh [hPopupValue] a
    ldh [hPopupY] a
    ldh [hPopupX] a
    ld a b
    ld de 0x0100                        -- points, BCD
    cp a 0x01
    jr z ".score"
    inc d
    cp a 0x02
    jr z ".score"
    inc d
    inc d
    cp a 0x04
    jr z ".score"
    inc d
    cp a 0x05
    jr z ".score"
    ld d 0x08
    cp a 0x08
    jr z ".score"
    ld d 0x10
    cp a 0x10
    jr z ".score"
    ld d 0x20
    cp a 0x20
    jr z ".score"
    ld d 0x40
    cp a 0x40
    jr z ".score"
    ld d 0x50
    cp a 0x50
    jr z ".score"
    ld d 0x80
    cp a 0x80
    jr z ".score"
    jr MovePopups                       -- no points
    label ".score"
    call AddScore
    -- falls through
    assert (here .==. MovePopups)

-- Move the active popups (first Y not 0). A coin rises 1 px per call, the others 1 px every second call; the coin
-- also spins, tiles $F7 $F8 $F7 $F6. After POPUP_FRAMES moves the two sprites are cleared and the variables reset.
-- In the loop: BC = timer, DE = tile cycle, HL = divider of the popup, selected by the low byte of its OAM address.
movePopups :: Asm ()
movePopups = do
    label MovePopups
    ld hl (wOAMBuffer + 4 * 12)
    label ".one"
    push hl
    ld a [hl]
    and a a
    jp z ".next"                        -- not in use
    ld a l
    ld bc (wPopupTimer + 3)
    ld de (wPopupTile + 3)
    ld hl (wPopupDivider + 3)
    cp a (low (wOAMBuffer + 4 * 18))
    jr z ".slot4"
    dec c
    dec e
    dec l
    cp a (low (wOAMBuffer + 4 * 16))
    jr z ".slot3"
    dec c
    dec e
    dec l
    cp a (low (wOAMBuffer + 4 * 14))
    jr z ".slot2"
    dec c
    dec e
    dec l
    ld a [wPopupMode]
    cp a POPUP_COIN
    jr z ".move"
    ld a [hl]
    inc a
    ld [hl] a
    cp a 0x02                           -- every second call
    jp nz ".next"
    xor a a
    ld [hl] a
    jr ".move"
    label ".slot2"
    ld a [wPopupMode + 1]
    cp a POPUP_COIN
    jr z ".move"
    ld a [hl]
    inc a
    ld [hl] a
    cp a 0x02
    jp nz ".next"
    xor a a
    ld [hl] a
    jr ".move"
    label ".slot3"
    ld a [wPopupMode + 2]
    cp a POPUP_COIN
    jr z ".move"
    ld a [hl]
    inc a
    ld [hl] a
    cp a 0x02
    jr nz ".next"
    xor a a
    ld [hl] a
    jr ".move"
    label ".slot4"
    ld a [wPopupMode + 3]
    cp a POPUP_COIN
    jr z ".move"
    ld a [hl]
    inc a
    ld [hl] a
    cp a 0x02
    jr nz ".next"
    xor a a
    ld [hl] a
    label ".move"
    pop hl                              -- first sprite
    push hl
    dec [hl]
    inc l                               -- Y of the second sprite
    inc l
    inc l
    inc l
    dec [hl]
    dec l                               -- tile of the first sprite
    dec l
    ld a [hl]
    cp a TILE_COIN_SPIN
    jr c ".timer"                       -- not a coin
    ld a [de]
    inc a
    ld [de] a
    ld [hl] a
    cp a 0xF9
    jr c ".timer"
    dec a                               -- $F9 is shown as $F7 ...
    dec a
    ld [hl] a
    cp a 0xF7
    jr z ".timer"
    dec a                               -- ... and $FA restarts the cycle at $F6
    dec a
    ld [de] a
    ld [hl] a
    label ".timer"
    ld a [bc]
    dec a
    ld [bc] a
    jr nz ".next"
    ld a POPUP_FRAMES                   -- finished
    ld [bc] a
    ld a TILE_COIN_SPIN
    ld [de] a
    xor a a
    ld [hld] a                          -- tile, X, Y of the first sprite; the flags stay
    ld [hld] a
    ld [hli] a
    inc l
    inc l
    inc l
    ld [hli] a                          -- Y, X, tile of the second
    ld [hli] a
    ld [hl] a
    ld a l                              -- tells which popup
    ld hl wPopupMode
    ld bc (wPopupDivider - wPopupMode)  -- from wPopupMode to wPopupDivider
    cp a (low (wOAMBuffer + 4 * 13 + 2))
    jr z ".clearMode"
    inc l
    cp a (low (wOAMBuffer + 4 * 15 + 2))
    jr z ".clearMode"
    inc l
    cp a (low (wOAMBuffer + 4 * 17 + 2))
    jr z ".clearMode"
    inc l
    label ".clearMode"
    xor a a
    ld [hl] a
    add hl bc
    ld [hl] a
    label ".next"
    pop hl
    ld de 0x0008
    add hl de
    ld a l
    cp a (low (wOAMBuffer + 4 * 20))
    jp nz ".one"
    ret
