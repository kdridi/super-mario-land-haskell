{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Hud.Coins where

import Game.Common

source :: Source
source = sourceFile "hud/coins"
    [ section "Add Coin" ROM0
        [ addCoin
        , drawCoins
        ]
    ]

-- SECTION "Add Coin"

-- One more coin: 100 points, and a life when the count wraps from 99 to 0. Does nothing during a demo.
-- VBlank only (writes the tile map). Clobbers A, B.
addCoin :: Asm ()
addCoin = do
    label AddCoin
    ldh a [hAttract]
    and a a
    ret nz
    push de
    push hl
    ld de 0x0100                        -- 100 points, BCD
    call AddScore
    pop hl
    pop de
    ldh a [hCoins]
    add a 0x01
    daa
    ldh [hCoins] a
    and a a                             -- 99 -> 0
    jr nz DrawCoins
    inc a                               -- any value but LIVES_LOSE gains one
    ld [wLivesRequest] a

-- Draw the coin count in the status bar and clear the request. VBlank or display off. Clobbers A, B.
drawCoins :: Asm ()
drawCoins = do
    label DrawCoins
    ldh a [hCoins]
    ld b a
    and a 0x0F                          -- tile ids 0-9 are the digits
    ld [vBGMap0 + 32 * 1 + 10] a
    ld a b
    and a 0xF0
    swap a
    ld [vBGMap0 + 32 * 1 + 9] a
    xor a a
    ldh [hCoinRequest] a
    inc a
    -- ShowScore skips this VBlank: coins and score are never drawn in the same one
    ld [wCoinDrawn] a
    ret
