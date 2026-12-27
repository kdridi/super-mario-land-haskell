{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.System.Pause where

import Game.Common

source :: Source
source = sourceFile "system/pause"
    [ section "Check Pause And Reset" ROM0
        [ checkPauseAndReset
        ]
    ]

-- SECTION "Check Pause And Reset"

-- A + B + Select + Start: restart the program. Start alone: pause or resume, in the play states only. The pause
-- shows the window layer, which GameStart has placed over the bottom of the playfield. Not called during a demo.
-- Clobbers A, HL.
checkPauseAndReset :: Asm ()
checkPauseAndReset = do
    label CheckPauseAndReset
    ldh a [hJoyHeld]
    and a (PAD_A .|. PAD_B .|. PAD_SELECT .|. PAD_START)
    cp a (PAD_A .|. PAD_B .|. PAD_SELECT .|. PAD_START)
    jr nz ".pause"
    jp Init
    label ".pause"
    ldh a [hJoyPressed]
    bit JOY_START a
    ret z
    ldh a [hGameState]
    cp a GS_TITLE_SETUP                 -- not in the title, bonus and end sequences
    ret nc
    ld hl rLCDC
    ldh a [hPaused]
    xor a 0x01
    ldh [hPaused] a
    jr z ".off"
    set 5 [hl]                          -- window on
    ld a 0x01
    label ".sfx"
    ldh [hPauseRequest] a               -- 1 = start the pause jingle, 2 = stop it
    ret
    label ".off"
    res 5 [hl]                          -- window off
    ld a 0x02
    jr ".sfx"
