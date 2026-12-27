{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.System.Joypad where

import Game.Common

source :: Source
source = sourceFile "system/joypad"
    [ section "Read Joypad" ROMX
        [ readJoypad
        ]
    ]

-- SECTION "Read Joypad"

-- Read the pad into hJoyHeld (held) and hJoyPressed (newly pressed), PAD_* bits. The rows are read several times to
-- let the lines settle. Clobbers A, B, C.
readJoypad :: Asm ()
readJoypad = do
    label ReadJoypad
    ld a P1_SELECT_DPAD
    ldh [rP1] a
    ldh a [rP1]
    ldh a [rP1]
    cpl                                 -- 0 = pressed
    and a 0x0F
    swap a                              -- directions in the high nibble
    ld b a
    ld a P1_SELECT_BUTTONS
    ldh [rP1] a
    ldh a [rP1]
    ldh a [rP1]
    ldh a [rP1]
    ldh a [rP1]
    ldh a [rP1]
    ldh a [rP1]
    cpl
    and a 0x0F
    or a b
    ld c a
    ldh a [hJoyHeld]
    xor a c                             -- changed ...
    and a c                             -- ... and now held
    ldh [hJoyPressed] a
    ld a c
    ldh [hJoyHeld] a
    ld a P1_SELECT_NONE
    ldh [rP1] a
    ret
