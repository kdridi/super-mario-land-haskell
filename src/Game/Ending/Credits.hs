{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Ending.Credits where

import Game.Common

-- Names used only in this module
pattern CREDITS_LINE1 = Sym "CREDITS_LINE1"
pattern CREDITS_LINE1_LEN = Sym "CREDITS_LINE1_LEN"
pattern CREDITS_LINE2 = Sym "CREDITS_LINE2"
pattern CREDITS_LINE2_LEN = Sym "CREDITS_LINE2_LEN"
pattern THE_END_OAM = Sym "THE_END_OAM"
pattern TheEndSprites = Sym "TheEndSprites"
pattern EndingWaitButton = Sym "EndingWaitButton"

source :: Source
source = sourceFileWith "ending/credits" constants
    [ section "Ending Credits Page" ROM0
        [ endingCreditsPage
        , endingCreditsIn
        , endingCreditsHold
        , endingCreditsOut
        , endingRocketLeaves
        , theEndSprites
        , endingLast
        , endingWaitButton
        , returnToTitle
        , endingCommon
        , creditsText
        ]
    ]

constants :: Asm ()
constants = do
    equ CREDITS_LINE1 (vBGMap0 + 32 * 18 + 2)
    equ CREDITS_LINE1_LEN 18
    equ CREDITS_LINE2 (vBGMap0 + 32 * 20 + 7)
    equ CREDITS_LINE2_LEN 12
    equ THE_END_OAM (4 * 28)            -- the six letters of THE END: OAM entries 28-33

-- SECTION "Ending Credits Page"

-- Second half of the ending: the credits, then THE END, then back to the title.
-- A page is written on map rows 18-20, below the visible area, and slides up under a split line at screen line 96:
-- the STAT handler loads SCY with wScrollYOffset there while wEndingFlag is not 0. Per page: GS_CREDITS_PAGE writes
-- it, _IN slides it in, _HOLD shows it, _OUT slides it away.

-- GS_CREDITS_PAGE: when hTimer runs out, write one page of CreditsText in a single call: a line of CREDITS_LINE1_LEN
-- cells, then one of CREDITS_LINE2_LEN. hTextPosHi / hTextPosLo hold the ROM address of the next page here, not a
-- tile-map position. CREDITS_LINE_END pads the rest of the line with blanks; one byte is skipped after each line
-- whatever it is, so a full line needs its CREDITS_LINE_END too. CREDITS_LAST after a page is copied to wEndingFlag
-- for EndingCreditsOut.
endingCreditsPage :: Asm ()
endingCreditsPage = do
    label EndingCreditsPage
    call EndingCommon
    ldh a [hTimer]
    and a a
    ret nz
    ldh a [hTextPosHi]
    ld h a
    ldh a [hTextPosLo]
    ld l a
    ld de CREDITS_LINE1
    label ".cell"
    ld a [hl]
    cp a CREDITS_LINE_END
    jr z ".pad"                         -- HL stays on the marker: the rest of the line is padded
    inc hl
    ld b a
    label ".put"
    ldh a [rSTAT]
    and a STAT_MODE_MASK
    jr nz ".put"
    label ".waitWrite"
    -- second wait, so that the write starts near the beginning of a blanking period and not at its end
    ldh a [rSTAT]
    and a STAT_MODE_MASK
    jr nz ".waitWrite"
    ld a b
    ld [de] a
    inc de
    ld a e
    cp a (low (CREDITS_LINE1 + CREDITS_LINE1_LEN))
    jr z ".line2"
    cp a (low (CREDITS_LINE2 + CREDITS_LINE2_LEN))
    jr z ".pageDone"
    jr ".cell"
    label ".pad"
    ld b TILE_BLANK
    jr ".put"
    label ".line2"
    ld de CREDITS_LINE2
    inc hl                              -- skip the line end
    jr ".cell"
    label ".pageDone"
    inc hl                              -- skip the line end
    ld a [hl]
    cp a CREDITS_LAST
    jr nz ".savePos"
    ld a CREDITS_LAST
    ld [wEndingFlag] a
    label ".savePos"
    ld a h
    ldh [hTextPosHi] a
    ld a l
    ldh [hTextPosLo] a
    ld hl hGameState
    inc [hl]
    ret

-- GS_CREDITS_IN: slide the page up 32 px, one every 4 frames, then hold it 80 frames.
endingCreditsIn :: Asm ()
endingCreditsIn = do
    label EndingCreditsIn
    call EndingCommon
    ldh a [hFrameCounter]
    and a 0x03
    ret nz
    ld hl wScrollYOffset
    inc [hl]
    ld a [hl]
    cp a 32
    ret nz
    ld hl hGameState
    inc [hl]
    ld a 80
    ldh [hTimer] a
    ret

-- GS_CREDITS_HOLD: wait for hTimer.
endingCreditsHold :: Asm ()
endingCreditsHold = do
    label EndingCreditsHold
    call EndingCommon
    ldh a [hTimer]
    and a a
    ret nz
    ld hl hGameState
    inc [hl]
    ret

-- GS_CREDITS_OUT: slide on until the page is gone (offset 80 px), then the next page, or GS_ENDING_ROCKET_LEAVES after the
-- last one.
endingCreditsOut :: Asm ()
endingCreditsOut = do
    label EndingCreditsOut
    call EndingCommon
    ldh a [hFrameCounter]
    and a 0x03
    ret nz
    ld hl wScrollYOffset
    inc [hl]
    ld a [hl]
    cp a 80
    ret nz
    xor a a
    ld [wScrollYOffset] a
    ld a [wEndingFlag]
    cp a CREDITS_LAST
    ld a GS_CREDITS_PAGE
    jr nz ".setState"
    ld a GS_ENDING_ROCKET_LEAVES
    label ".setState"
    ldh [hGameState] a
    ret

-- GS_ENDING_ROCKET_LEAVES: the rocket (the player's record since EndingBoardRocket) flies off to the right. Once it is
-- gone, place the letters of THE END beyond the right edge and count one more completed game; wCompletionsSaved
-- carries the count through the title set-up.
endingRocketLeaves :: Asm ()
endingRocketLeaves = do
    label EndingRocketLeaves
    call EndingCommon
    ld hl wPlayerX
    inc [hl]
    ld a [hl]
    cp a 0xD0                           -- off screen
    ret nz
    dec l                               -- record Y
    ld [hl] 0xF0                        -- below the screen
    push hl
    call DrawPlayerRecords
    pop hl
    dec l                               -- record visibility
    ld [hl] 0xFF                        -- free: no longer drawn
    ld hl (wOAMBuffer + THE_END_OAM)
    ld de TheEndSprites
    ld b (4 * 6)                        -- 6 sprites
    label ".copySprites"
    ld a [de]
    ld [hli] a
    inc de
    dec b
    jr nz ".copySprites"
    ld b (4 * 6)                        -- the next 6 sprites
    xor a a
    label ".clearSprites"
    ld [hli] a
    dec b
    jr nz ".clearSprites"
    ld a 144                            -- the letters wait 144 frames
    ldh [hTimer] a
    ldh a [hCompletions]
    inc a
    ldh [hCompletions] a
    ld [wCompletionsSaved] a
    ld hl hGameState
    inc [hl]
    ret

-- Y, X, tile, flags of the letters T H E, E N D at their start. The X values are those tested in EndingLast + 144.
theEndSprites :: Asm ()
theEndSprites = do
    label TheEndSprites
    db [0x4E, 0xCC, 0x52, 0x00]
    db [0x4E, 0xD4, 0x53, 0x00]
    db [0x4E, 0xDC, 0x54, 0x00]
    db [0x4E, 0xEC, 0x54, 0x00]
    db [0x4E, 0xF4, 0x55, 0x00]
    db [0x4E, 0xFC, 0x56, 0x00]

-- GS_ENDING_LAST: the six letters slide in from the right one after the other, 3 px per call. The arrival test is an
-- equality, so each start position must be its target plus a multiple of 3. Once they are in place, any new button
-- goes back to the title; the level, power and continues are reset for the next game.
endingLast :: Asm ()
endingLast = do
    label EndingLast
    call EndingCommon
    ldh a [hTimer]
    and a a
    ret nz
    ld hl (wOAMBuffer + THE_END_OAM + 1)
    ld a [hl]
    cp a 0x3C
    jr z ".others"
    label ".slide"
    dec [hl]
    dec [hl]
    dec [hl]
    ret
    label ".others"
    ld hl (wOAMBuffer + THE_END_OAM + 4 * 1 + 1)
    ld a [hl]
    cp a 0x44
    jr nz ".slide"
    ld hl (wOAMBuffer + THE_END_OAM + 4 * 2 + 1)
    ld a [hl]
    cp a 0x4C
    jr nz ".slide"
    ld hl (wOAMBuffer + THE_END_OAM + 4 * 3 + 1)
    ld a [hl]
    cp a 0x5C
    jr nz ".slide"
    ld hl (wOAMBuffer + THE_END_OAM + 4 * 4 + 1)
    ld a [hl]
    cp a 0x64
    jr nz ".slide"
    ld hl (wOAMBuffer + THE_END_OAM + 4 * 5 + 1)
    ld a [hl]
    cp a 0x6C
    jr nz ".slide"
    label ".inPlace"
    call EndingWaitButton
    xor a a
    ldh [hLevelIndex] a
    ldh [hPower] a
    ldh [hFirePower] a
    ld [wContinues] a
    ld a LEVEL_1_1
    ldh [hLevel] a
    ret

-- Return at once without a new button; otherwise silence the music and go back to the title.
endingWaitButton :: Asm ()
endingWaitButton = do
    label EndingWaitButton
    ldh a [hJoyPressed]
    and a a
    ret z
    -- SoundResetEntry is in bank 3, still mapped since WorldEndEntry
    call SoundResetEntry

-- Back to the title screen, from the ending or the game over. The value 2 in A serves three times: bank number,
-- wDemoNumber (the title moves on from it, so the next demo is number 0) and wTimeHidden (any non-zero value). The
-- timer interrupt, which plays the music, stays off until a game or a demo starts.
-- Clobbers A.
returnToTitle :: Asm ()
returnToTitle = do
    label ReturnToTitle
    ld a (bank LevelTimerAndPopups)
    ldh [hCurBank] a
    ld [rROMB] a
    ld [wDemoNumber] a
    ld [wTimeHidden] a
    xor a a
    ld [wTimeDivider] a
    ld [wBannerLYC] a
    ld [wBannerDone] a
    ld a IE_VBLANK_STAT
    ldh [rIE] a
    ld a GS_TITLE_SETUP
    ldh [hGameState] a
    ret

-- Every frame from GS_ENDING_SCROLL_AWAY on: the rocket and the clouds.
endingCommon :: Asm ()
endingCommon = do
    label EndingCommon
    call EndingAnimateRocket
    call DriftClouds
    ret

-- Credits: pages of two lines, see EndingCreditsPage.
creditsText :: Asm ()
creditsText = do
    label CreditsText
    db [str "PRODUCER", CREDITS_LINE_END]
    db [str "G.YOKOI", CREDITS_LINE_END]
    db [str "DIRECTOR", CREDITS_LINE_END]
    db [str "S.OKADA", CREDITS_LINE_END]
    db [str "PROGRAMMER", CREDITS_LINE_END]
    db [str "M.YAMAMOTO", CREDITS_LINE_END]
    db [str "PROGRAMMER", CREDITS_LINE_END]
    db [str "T.HARADA", CREDITS_LINE_END]
    db [str "DESIGN", CREDITS_LINE_END]
    db [str "H.MATSUOKA", CREDITS_LINE_END]
    db [str "SOUND", CREDITS_LINE_END]
    db [str "H.TANAKA", CREDITS_LINE_END]
    db [str "AMIDA", CREDITS_LINE_END]
    db [str "M.YAMANAKA", CREDITS_LINE_END]
    db [str "DESIGN", CREDITS_LINE_END]
    db [str "MASHIMO", CREDITS_LINE_END]
    db [str "SPECIAL THANKS TO:", CREDITS_LINE_END]
    db [str "TAKI", CREDITS_LINE_END]
    db [str "IZUSHI", CREDITS_LINE_END]
    db [str "NAGATA", CREDITS_LINE_END]
    db [str "KANOH", CREDITS_LINE_END]
    db [str "NISHIZAWA", CREDITS_LINE_END]
    db [CREDITS_LAST]
