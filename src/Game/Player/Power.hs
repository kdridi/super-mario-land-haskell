{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Power where

import Game.Common

source :: Source
source = sourceFile "player/power"
    [ section "Power Grow" ROMX
        [ powerGrow
        , powerShrink
        ]
    ]

-- SECTION "Power Grow"

-- The player's changes of size: the flicker while growing or after a hit, and the blinking that follows a hit. Both
-- routines run every frame from the level states, with bank 3 mapped, and clobber A only. hTimer is the length of the
-- current phase; its steps come every 4 frames.

-- POWER_GROWING: small and big figure in turn, then POWER_BIG.
powerGrow :: Asm ()
powerGrow = do
    label PowerGrow
    ldh a [hPower]
    cp a POWER_GROWING
    ret nz
    ldh a [hTimer]
    and a a
    jr z ".done"
    and a 0x03
    ret nz
    xor a a
    ld [wPlayer] a                      -- shown
    ld a [wPlayerAnim]
    xor a 0x10                          -- bit 4: the big set
    ld [wPlayerAnim] a
    ret
    label ".done"
    ld a POWER_BIG
    ldh [hPower] a
    xor a a
    ld [wPlayer] a
    ld a [wPlayerAnim]
    or a 0x10
    ld [wPlayerAnim] a
    ret

-- POWER_HIT: big and small figure in turn, then POWER_BLINK, small and invulnerable, then POWER_SMALL.
powerShrink :: Asm ()
powerShrink = do
    label PowerShrink
    ldh a [hPower]
    cp a POWER_BLINK
    jr z ".blink"
    cp a POWER_HIT
    ret nz
    ldh a [hTimer]
    and a a
    jr z ".toBlink"
    and a 0x03
    ret nz
    ld a [wPlayerAnim]
    xor a 0x10                          -- bit 4: the big set
    ld [wPlayerAnim] a
    ret
    label ".toBlink"
    ld a POWER_BLINK
    ldh [hPower] a
    ld a 0x40                           -- 64 frames of blinking
    ldh [hTimer] a
    ld a [wPlayerAnim]
    and a 0x0F                          -- small set
    ld [wPlayerAnim] a
    ret
    label ".blink"
    ldh a [hTimer]
    and a a
    jr z ".blinkDone"
    and a 0x03
    ret nz
    ld a [wPlayer]
    xor a REC_HIDDEN
    ld [wPlayer] a
    ret
    label ".blinkDone"
    xor a a                             -- POWER_SMALL
    ldh [hPower] a
    ld [wPlayer] a
    ld a [wPlayerAnim]
    and a 0x0F                          -- small set
    ld [wPlayerAnim] a
    ret
