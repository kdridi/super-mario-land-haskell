{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Hud.Lives where

import Game.Common

-- Names used only in this module
pattern UpdateLivesDone = Sym "UpdateLivesDone"

source :: Source
source = sourceFile "hud/lives"
    [ section "Update Lives" ROM0
        [ updateLives
        , drawLives
        , updateLivesDone
        ]
    ]

-- SECTION "Update Lives"

-- Apply wLivesRequest: LIVES_LOSE takes a life, or ends the game when none is left; any other non-zero value gives
-- one, up to 99. The request is cleared in every case. Does nothing during a demo.
-- VBlank only (writes the tile map). Clobbers A, B.
updateLives :: Asm ()
updateLives = do
    label UpdateLives
    ldh a [hAttract]
    and a a
    ret nz
    ld a [wLivesRequest]
    or a a
    ret z
    cp a LIVES_LOSE
    ld a [wLives]                       -- keeps the flags of the comparison
    jr z "UpdateLivesDone.lose"
    cp a LIVES_MAX
    jr z UpdateLivesDone                -- at the maximum: no life, no sound
    push af
    ld a SFX_EXTRA_LIFE
    ld [wSfxRequest] a
    -- SoundUpdate asks for the sound again from this latch, so that it survives the clearing of the requests
    ldh [hExtraLifeLatch] a
    pop af
    add a 0x01
    label ".store"
    daa                                 -- also right after the SUB of .lose
    ld [wLives] a

-- Draw the lives count in the status bar. VBlank or display off. Clobbers A, B.
drawLives :: Asm ()
drawLives = do
    label DrawLives
    ld a [wLives]
    ld b a
    and a 0x0F
    ld [vBGMap0 + 32 * 0 + 7] a
    ld a b
    and a 0xF0
    swap a
    ld [vBGMap0 + 32 * 0 + 6] a

updateLivesDone :: Asm ()
updateLivesDone = do
    label UpdateLivesDone
    xor a a
    ld [wLivesRequest] a
    ret
    label ".gameOver"
    ld a GS_GAME_OVER
    ldh [hGameState] a
    ld [wTimeHidden] a                  -- any non-zero value
    jr UpdateLivesDone
    label ".lose"
    and a a
    jr z ".gameOver"
    sub a 0x01
    jr "UpdateLives.store"
