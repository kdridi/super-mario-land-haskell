{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Title.Demo where

import Game.Common

-- Names used only in this module
pattern DemoStreams = Sym "DemoStreams"
pattern DemoRecorder = Sym "DemoRecorder"
pattern DemoStream1 = Sym "DemoStream1"
pattern DemoStream2 = Sym "DemoStream2"
pattern DemoStream0 = Sym "DemoStream0"

source :: Source
source = sourceFile "title/demo"
    [ section "Demo Playback" ROMX
        [ demoPlayback
        , demoStreams
        ]
    , section "Demo Recorder" ROMX
        [ demoRecorder
        ]
    , section "Demo Stream1 Data" ROMX
        [ demoStream1
        ]
    , section "Demo Stream2 Data" ROMX
        [ demoStream2
        ]
    , section "Demo Stream0 Data" ROMX
        [ demoStream0
        ]
    ]

-- SECTION "Demo Playback"

-- Demos of the title screen. A demo is the normal game played with recorded buttons; hAttract is not 0 meanwhile.
-- MainLoop ends it after a fixed time, or when the player presses Start.
-- A recording is a list of pairs: buttons held, frames - 1; then DEMO_END.

-- Replaces the buttons of this frame by those of the demo; called once per frame in a level. The recorded byte also
-- serves as hJoyPressed, so a held button looks newly pressed at every frame.
-- wRealJoyHeld keeps the real buttons for RestoreRealPad. Keeps: BC.
demoPlayback :: Asm ()
demoPlayback = do
    label DemoPlayback
    ldh a [hAttract]
    and a a
    ret z
    cp a ATTRACT_RECORD
    ret z
    ld a [wDemoRunLeft]
    and a a
    jr z ".nextPair"
    dec a
    ld [wDemoRunLeft] a
    jr ".apply"
    label ".nextPair"
    ld a [wDemoNumber]
    sla a
    ld e a
    ld d 0x00
    ld hl DemoStreams
    add hl de
    ld e [hl]
    inc hl
    ld d [hl]
    push de
    pop hl
    ld a [wDemoOffset]                  -- one byte, so a recording cannot exceed 256 bytes
    ld d 0x00
    ld e a
    add hl de
    ld a [hli]
    cp a DEMO_END
    jr z ".end"
    ld [wDemoButtons] a
    ld a [hl]                           -- frames - 1
    ld [wDemoRunLeft] a
    inc e
    inc e
    ld a e
    ld [wDemoOffset] a
    label ".apply"
    ldh a [hJoyHeld]
    ld [wRealJoyHeld] a
    ld a [wDemoButtons]
    ldh [hJoyHeld] a
    ldh [hJoyPressed] a
    ret
    label ".end"
    xor a a                             -- no buttons until the demo's time is over
    ld [wDemoButtons] a
    jr ".apply"

demoStreams :: Asm ()
demoStreams = do
    label DemoStreams
    dw [DemoStream0]
    dw [DemoStream1]
    dw [DemoStream2]

-- SECTION "Demo Recorder"

-- Leftover of the development: records the player's buttons in wRecordBuffer, in the format of the demos, when
-- hAttract is ATTRACT_RECORD. Nothing calls it and nothing sets that value. wDemoRunLeft counts up here. The buffer
-- holds 128 pairs, then starts again over the first ones. Keeps: C.
demoRecorder :: Asm ()
demoRecorder = do
    label DemoRecorder
    ldh a [hAttract]
    cp a ATTRACT_RECORD
    ret nz
    ldh a [hJoyHeld]
    ld b a
    ld a [wDemoButtons]
    cp a b
    jr z ".same"
    ld hl wRecordBuffer
    ld a [wDemoOffset]
    ld e a
    ld d 0x00
    add hl de
    ld a [wDemoButtons]
    ld [hli] a                          -- buttons of the finished run
    ld a [wDemoRunLeft]
    ld [hl] a                           -- its length
    inc e
    inc e
    ld a e
    ld [wDemoOffset] a
    ld a b                              -- start a new run
    ld [wDemoButtons] a
    xor a a
    ld [wDemoRunLeft] a
    ret
    label ".same"
    ld a [wDemoRunLeft]
    inc a
    ld [wDemoRunLeft] a
    ret

-- SECTION "Demo Stream1 Data"

-- Played in 1-2.
demoStream1 :: Asm ()
demoStream1 = do
    label DemoStream1
    db [0, 40]
    db [PAD_RIGHT, 10]
    db [PAD_RIGHT .|. PAD_A, 11]
    db [PAD_RIGHT, 37]
    db [PAD_RIGHT .|. PAD_A, 17]
    db [PAD_RIGHT, 17]
    db [PAD_RIGHT .|. PAD_A, 8]
    db [PAD_RIGHT, 4]
    db [0, 28]
    db [PAD_RIGHT, 4]
    db [PAD_RIGHT .|. PAD_A, 4]
    db [PAD_A, 3]
    db [0, 31]
    db [PAD_RIGHT, 2]
    db [PAD_RIGHT .|. PAD_A, 13]
    db [PAD_RIGHT, 7]
    db [0, 47]
    db [PAD_RIGHT, 1]
    db [PAD_RIGHT .|. PAD_A, 13]
    db [PAD_RIGHT, 4]
    db [0, 29]
    db [PAD_A, 12]
    db [0, 89]
    db [PAD_RIGHT, 3]
    db [PAD_RIGHT .|. PAD_A, 15]
    db [0, 31]
    db [PAD_LEFT, 10]
    db [0, 34]
    db [PAD_RIGHT, 0]
    db [PAD_RIGHT .|. PAD_A, 22]
    db [PAD_RIGHT, 61]
    db [PAD_RIGHT .|. PAD_A, 26]
    db [PAD_RIGHT, 0]
    db [0, 27]
    db [PAD_RIGHT, 47]
    db [PAD_RIGHT .|. PAD_A, 15]
    db [PAD_A, 1]
    db [0, 41]
    db [PAD_RIGHT, 4]
    db [PAD_RIGHT .|. PAD_A, 13]
    db [PAD_RIGHT, 10]
    db [0, 64]
    db [PAD_A, 12]
    db [PAD_LEFT .|. PAD_A, 1]
    db [PAD_LEFT, 8]
    db [0, 41]
    db [PAD_LEFT, 23]
    db [0, 71]
    db [PAD_RIGHT, 23]
    db [PAD_RIGHT .|. PAD_A, 24]
    db [PAD_RIGHT, 26]
    db [0, 18]
    db [PAD_RIGHT, 7]
    db [PAD_RIGHT .|. PAD_A, 12]
    db [PAD_RIGHT, 1]
    db [0, 21]
    db [PAD_RIGHT, 9]
    db [PAD_RIGHT .|. PAD_A, 11]
    db [PAD_RIGHT, 32]
    db [0, 29]
    db [PAD_A, 1]
    db [0, 0]
    db [0, 0]
    db [0, 0]
    db [DEMO_END]

-- SECTION "Demo Stream2 Data"

-- Played in 3-3. It has no DEMO_END: MainLoop ends the demo before the last pair is over.
demoStream2 :: Asm ()
demoStream2 = do
    label DemoStream2
    db [0, 38]
    db [PAD_RIGHT, 3]
    db [PAD_RIGHT .|. PAD_A, 13]
    db [PAD_RIGHT, 9]
    db [0, 8]
    db [PAD_RIGHT, 12]
    db [PAD_RIGHT .|. PAD_A, 13]
    db [PAD_RIGHT, 10]
    db [0, 24]
    db [PAD_RIGHT, 4]
    db [PAD_RIGHT .|. PAD_A, 11]
    db [PAD_RIGHT, 4]
    db [0, 34]
    db [PAD_RIGHT, 1]
    db [PAD_RIGHT .|. PAD_A, 17]
    db [PAD_RIGHT, 2]
    db [0, 61]
    db [PAD_RIGHT, 8]
    db [PAD_RIGHT .|. PAD_A, 12]
    db [PAD_RIGHT, 13]
    db [0, 112]
    db [PAD_A, 5]
    db [PAD_RIGHT .|. PAD_A, 7]
    db [PAD_RIGHT, 4]
    db [0, 32]
    db [PAD_RIGHT, 13]
    db [PAD_RIGHT .|. PAD_A, 28]
    db [PAD_RIGHT, 26]
    db [0, 37]
    db [PAD_A, 16]
    db [PAD_RIGHT .|. PAD_A, 5]
    db [PAD_RIGHT, 6]
    db [0, 44]
    db [PAD_RIGHT, 3]
    db [PAD_RIGHT .|. PAD_A, 17]
    db [PAD_RIGHT, 14]
    db [0, 38]
    db [PAD_RIGHT, 16]
    db [PAD_RIGHT .|. PAD_A, 23]
    db [PAD_RIGHT, 3]
    db [0, 20]
    db [PAD_A, 13]
    db [0, 27]
    db [PAD_RIGHT, 10]
    db [0, 42]
    db [PAD_RIGHT .|. PAD_A, 13]
    db [PAD_RIGHT, 3]
    db [0, 14]
    db [PAD_LEFT, 6]
    db [0, 26]
    db [PAD_RIGHT, 3]
    db [PAD_RIGHT .|. PAD_A, 9]
    db [PAD_RIGHT, 8]
    db [0, 23]
    db [PAD_RIGHT, 8]
    db [PAD_A, 5]
    db [PAD_RIGHT .|. PAD_A, 4]
    db [0, 20]
    db [PAD_LEFT, 6]
    db [0, 152]
    db [PAD_A, 9]
    db [PAD_RIGHT .|. PAD_A, 6]
    db [PAD_RIGHT, 2]
    db [0, 45]
    db [0xF7, 95]                       -- every button but Start

-- SECTION "Demo Stream0 Data"

-- Played in 1-1.
demoStream0 :: Asm ()
demoStream0 = do
    label DemoStream0
    db [0, 65]
    db [PAD_A, 7]
    db [0, 24]
    db [PAD_RIGHT, 91]
    db [PAD_RIGHT .|. PAD_A, 10]
    db [PAD_RIGHT, 7]
    db [0, 75]
    db [PAD_A, 10]
    db [0, 45]
    db [PAD_RIGHT, 20]
    db [0, 118]
    db [PAD_RIGHT, 1]
    db [PAD_RIGHT .|. PAD_A, 16]
    db [PAD_RIGHT, 36]
    db [PAD_RIGHT .|. PAD_A, 11]
    db [PAD_RIGHT, 0]
    db [0, 43]
    db [PAD_A, 15]
    db [0, 44]
    db [PAD_RIGHT, 31]
    db [PAD_RIGHT .|. PAD_A, 11]
    db [PAD_RIGHT, 39]
    db [PAD_RIGHT .|. PAD_A, 1]
    db [PAD_A, 9]
    db [0, 32]
    db [PAD_RIGHT, 93]
    db [PAD_RIGHT .|. PAD_A, 20]
    db [PAD_RIGHT, 25]
    db [0, 39]
    db [PAD_RIGHT, 10]
    db [PAD_RIGHT .|. PAD_A, 6]
    db [PAD_RIGHT, 42]
    db [0, 81]
    db [PAD_RIGHT, 14]
    db [PAD_RIGHT .|. PAD_A, 6]
    db [PAD_RIGHT, 2]
    db [0, 99]
    db [PAD_A, 15]
    db [PAD_RIGHT .|. PAD_A, 7]
    db [PAD_RIGHT, 6]
    db [DEMO_END]
