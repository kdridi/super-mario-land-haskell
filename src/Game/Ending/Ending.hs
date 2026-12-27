{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Ending.Ending where

import Game.Common

-- Names used only in this module
pattern FRAME_BIG_STAND = Sym "FRAME_BIG_STAND"
pattern FRAME_FLY_HOP = Sym "FRAME_FLY_HOP"
pattern FRAME_FLY_REST = Sym "FRAME_FLY_REST"
pattern FRAME_DAISY_ARM = Sym "FRAME_DAISY_ARM"
pattern FRAME_DAISY_SIDE = Sym "FRAME_DAISY_SIDE"
pattern FRAME_ROCKET = Sym "FRAME_ROCKET"
pattern FRAME_ROCKET_STILL = Sym "FRAME_ROCKET_STILL"
pattern EndingOhDaisyText = Sym "EndingOhDaisyText"
pattern EndingThankYouText = Sym "EndingThankYouText"
pattern EndingQuestOverText = Sym "EndingQuestOverText"
pattern EndingFlipFrame = Sym "EndingFlipFrame"
pattern EndingFlightCount = Sym "EndingFlightCount"
pattern QueueBlankColumn = Sym "QueueBlankColumn"
pattern CopyCloudRecord = Sym "CopyCloudRecord"
pattern EndingCloudRecord1 = Sym "EndingCloudRecord1"
pattern EndingCloudRecord2 = Sym "EndingCloudRecord2"
pattern EndingCloudRecord3 = Sym "EndingCloudRecord3"

source :: Source
source = sourceFileWith "ending/ending" constants
    [ section "World End Walk Off" ROM0
        [ worldEndWalkOff
        , endingDissolve
        , endingSetup
        , endingText1
        , endingOhDaisyText
        , endingText2Walk
        , endingThankYouText
        , endingRise
        , endingText3
        , endingQuestOverText
        , endingRocketArrives
        , endingBoardRocket
        , endingLiftOff
        , endingFlipFrame
        , endingFlight
        , endingAnimateRocket
        , endingFlightCount
        , queueBlankColumn
        , copyCloudRecord
        , endingCloudRecord1
        , endingCloudRecord2
        , endingCloudRecord3
        , endingScrollAway
        , driftClouds
        ]
    ]

constants :: Asm ()
constants = do
    equ FRAME_BIG_STAND 0x10
    equ FRAME_FLY_HOP 0x20
    equ FRAME_FLY_REST 0x21
    equ FRAME_DAISY_ARM 0x23
    equ FRAME_DAISY_SIDE 0x24           -- and $25: two-frame walk
    equ FRAME_ROCKET 0x26               -- and $27: two-frame flame
    equ FRAME_ROCKET_STILL 0x28

-- SECTION "World End Walk Off"

-- Last state of the world end (worlds 1-3), then the first half of the ending (world 4): the scenery dissolves, Mario
-- meets Daisy, the rocket takes them away through the clouds. The credits follow in Game/Ending/Credits.hs.
-- Actors are sprite records: wPlayer = Mario, later the rocket with both aboard; wRecord1 = Daisy (or the fly),
-- later a cloud; wRecord2, wRecord3 = clouds; wRecord4 = the rocket before they board it.
-- All the state handlers are called once per frame, take no input and clobber everything. hTimer counts frames down
-- and is the usual delay between two states.

-- Frame numbers in FrameTable

-- GS_WORLD_END_WALK_OFF: the fly, who had taken the shape of Daisy, hops away to the right, resting 64 frames after
-- each hop. When it is off screen the bonus game starts.
worldEndWalkOff :: Asm ()
worldEndWalkOff = do
    label WorldEndWalkOff
    ldh a [hTimer]
    and a a
    ret nz
    ld hl (wRecord1 + REC_FRAME)
    ld [hl] FRAME_FLY_HOP
    ld bc (wRecord1 + REC_ARC_INDEX)
    ld hl JumpArcTable
    push bc
    call ApplyArc
    pop hl
    dec l                               -- REC_JUMP_STATE
    ld a [hl]
    and a a
    jr nz ".step"                       -- still in the air
    -- landed: ready for the next hop
    ld [hl] JUMP_RISING
    ld hl (wRecord1 + REC_FRAME)
    ld [hl] FRAME_FLY_REST
    ld a 0x40                           -- 64 frames of rest
    ldh [hTimer] a
    label ".step"
    ldh a [hFrameCounter]
    and a 0x01
    jr nz ".drawWalker"
    ld hl (wRecord1 + REC_X)
    inc [hl]
    ld a [hl]
    cp a 0xD0                           -- off screen
    jr nc ".toBonus"
    label ".drawWalker"
    call DrawPlayerRecords
    ret
    label ".toBonus"
    ld hl hGameState
    ld [hl] GS_BONUS_CLEAR
    ld a (bank LevelTimerAndPopups)
    ldh [hCurBank] a
    ld [rROMB] a
    ret

-- GS_ENDING_DISSOLVE: the playfield shakes by 4 px every 4 frames with an explosion noise every 32, and in the
-- second half of the wait the background tiles $DD-$EF and $69-$77 lose their pixels.
-- One pass ANDs the 544 bytes of these tiles with a mask that rotates by one bit per byte, so neighbouring rows lose
-- different columns. The mask of the next pass is SWAP(mask << 1): BF E7 EC 8D A1 24 84 80, eight passes, about 32
-- frames apart. Every access waits for HBlank: a pass keeps the main loop here for several frames.
endingDissolve :: Asm ()
endingDissolve = do
    label EndingDissolve
    ldh a [hTimer2]
    and a a
    jr nz ".shake"
    ld a NOISE_EXPLODE
    ld [wNoiseSfxRequest] a
    ld a 32
    ldh [hTimer2] a
    label ".shake"
    xor a a
    ld [wLevelBlock] a                  -- no new objects
    call ObjectsFrame
    ldh a [hTimer]
    ld c a
    and a 0x03
    jr nz ".passDue"
    ldh a [hWork]
    xor a 0x01
    ldh [hWork] a
    ld b 0xFC                           -- -4 and +4 in turn
    jr z ".applyShake"
    ld b 0x04
    label ".applyShake"
    ld a [wScrollYOffset]
    add a b
    ld [wScrollYOffset] a
    label ".passDue"
    ld a c                              -- first half: shake only
    cp a 0x80
    ret nc
    and a 0x1F                          -- every 32 frames
    ret nz
    ld hl (vTiles1 + 16 * (0xDD - 0x80)) -- tile $DD
    ld bc 544
    ldh a [hWork2]
    ld d a
    label ".byte"
    ldh a [rSTAT]
    and a STAT_MODE_MASK
    jr nz ".byte"
    ld a [hl]
    and a d
    ld e a
    label ".waitWrite"
    ldh a [rSTAT]
    and a STAT_MODE_MASK
    jr nz ".waitWrite"
    ld [hl] e
    inc hl
    ld a h
    cp a 0x8F                           -- end of tile $EF
    jr nz ".nextByte"
    ld hl (vTiles2 + 16 * 0x69)
    label ".nextByte"
    rrc d
    dec bc
    ld a c
    or a b
    jr nz ".byte"
    ldh a [hWork2]
    sla a
    jr z ".done"
    swap a
    ldh [hWork2] a
    ld a 63                             -- next pass when hTimer is down to 32
    ldh [hTimer] a
    ret
    label ".done"
    xor a a
    ld [wScrollYOffset] a
    ld [wPastLevelEnd] a
    inc a
    ldh [hInRoom] a
    ld hl hGameState
    inc [hl]
    ret

-- GS_ENDING_SETUP: draw Daisy's room with the display off and place the two actors.
-- FillBlank runs downwards: the 256 cells are $9C00 to $9B01, i.e. the bottom rows of the first tile map (one cell
-- off), which the credits scroll into view.
endingSetup :: Asm ()
endingSetup = do
    label EndingSetup
    di
    xor a a
    ldh [rLCDC] a
    ldh [hInRoom] a
    ld hl vBGMap1
    ld bc 0x0100
    call FillBlank
    call DrawLevelStart
    call PlaceRoomActors
    ld hl wPlayerX
    ld [hl] 0x38
    inc l
    ld [hl] FRAME_BIG_STAND
    ld hl (wRecord1 + REC_X)
    ld [hl] 0x78                        -- Daisy
    xor a a
    ldh [rIF] a
    ldh [hScrollX] a
    ld [wScrollYOffset] a
    ldh [hWork] a
    ld hl wOAMBuffer
    ld b 0x0C                           -- OAM entries 0-2
    label ".clearSprites"
    ld [hli] a
    dec b
    jr nz ".clearSprites"
    call DrawPlayerRecords
    ld a (high (vBGMap0 + 32 * 5 + 5))
    ldh [hTextPosHi] a
    ld a (low (vBGMap0 + 32 * 5 + 5))   -- first text: row 5, column 5
    ldh [hTextPosLo] a
    ld a SONG_WORLD_END
    ld [wSongRequest] a
    ld a LCDC_GAME
    ldh [rLCDC] a
    ei
    ld hl hGameState
    inc [hl]
    ret

-- GS_ENDING_TEXT1: Mario's line, then Daisy raises her arm.
endingText1 :: Asm ()
endingText1 = do
    label EndingText1
    ld hl EndingOhDaisyText
    call TextPrinter
    cp a TEXT_END
    ret nz
    xor a a
    ldh [hWork] a
    ld a (high (vBGMap0 + 32 * 8 + 2))  -- next text: row 8, column 2
    ldh [hTextPosHi] a
    ld a (low (vBGMap0 + 32 * 8 + 2))
    ldh [hTextPosLo] a
    ld a FRAME_DAISY_ARM
    ld [wRecord1 + REC_FRAME] a
    ld hl hGameState
    inc [hl]
    ret

endingOhDaisyText :: Asm ()
endingOhDaisyText = do
    label EndingOhDaisyText
    db [str "OH! DAISY", TEXT_SKIP]
    db [0x1B, str "DAISY", TEXT_END]

-- GS_ENDING_TEXT2_WALK: Daisy's line, while she walks up to Mario, 1 px every 4 frames. The state ends with the
-- walk, whether or not the text is finished; a heart appears between them.
endingText2Walk :: Asm ()
endingText2Walk = do
    label EndingText2Walk
    ld hl EndingThankYouText
    call TextPrinter
    ldh a [hFrameCounter]               -- every 4th frame
    and a 0x03
    ret nz
    ld hl (wRecord1 + REC_X)
    ld a [hl]
    cp a 0x44
    jr c ".done"
    dec [hl]
    call DrawPlayerRecords
    ret
    label ".done"
    ld hl hGameState
    inc [hl]
    ld hl (wOAMBuffer + 4 * 12)         -- the heart: Y, X, tile, flags
    ld [hl] 0x70
    inc l
    ld [hl] 0x3A
    inc l
    ld [hl] 0x84
    inc l
    ld [hl] 0x00
    ret

endingThankYouText :: Asm ()
endingThankYouText = do
    label EndingThankYouText
    db [str "THANK YOU MARIO.", TEXT_END]

-- GS_ENDING_RISE: the heart rises 1 px every 2nd frame, swaying between X $30 and $50 (hWork: 0 = to the left, not 0
-- = to the right). At the top of the screen it is hidden and the text area is blanked. That can take
-- most of a frame inside this call, because every cell waits for HBlank.
endingRise :: Asm ()
endingRise = do
    label EndingRise
    ldh a [hFrameCounter]
    and a 0x01
    ret nz
    ld hl (wOAMBuffer + 4 * 12)
    dec [hl]
    ld a [hli]
    cp a 0x20
    jr c ".top"
    ldh a [hWork]
    and a a
    ld a [hl]                           -- X before the step; the flags are those of hWork
    jr nz ".right"
    dec [hl]
    cp a 0x30
    ret nc
    label ".turn"
    ldh [hWork] a                       -- X, never 0 here: now to the right; or 0 from below: to the left
    ret
    label ".right"
    inc [hl]
    cp a 0x50
    ret c
    xor a a
    jr ".turn"
    label ".top"
    ld [hl] 0xF0                        -- off screen
    ld b 109
    ld hl (vBGMap0 + 32 * 5 + 5)        -- 109 cells: up to row 8, column 17
    label ".blank"
    ldh a [rSTAT]
    and a STAT_MODE_MASK
    jr nz ".blank"
    label ".waitWrite"
    ldh a [rSTAT]
    and a STAT_MODE_MASK
    jr nz ".waitWrite"
    ld [hl] TILE_BLANK
    inc hl
    dec b
    jr nz ".blank"
    xor a a                             -- text index
    ldh [hWork] a
    ld a (high (vBGMap0 + 32 * 8))      -- next text: row 8, column 0
    ldh [hTextPosHi] a
    ld a (low (vBGMap0 + 32 * 8))
    ldh [hTextPosLo] a
    ld hl hGameState
    inc [hl]
    ret

-- GS_ENDING_TEXT3: the last line, then turn Daisy to the right and prepare the rocket.
endingText3 :: Asm ()
endingText3 = do
    label EndingText3
    ld hl EndingQuestOverText
    call TextPrinter
    cp a TEXT_END
    ret nz
    ld hl (wRecord1 + REC_FRAME)
    ld [hl] FRAME_DAISY_SIDE
    inc l
    inc l
    ld [hl] 0x00                        -- REC_FLIP
    ld hl (wRecord4 + REC_Y)
    ld [hl] 0x7E
    inc l
    inc l
    ld [hl] FRAME_ROCKET_STILL
    inc l
    inc l
    ld [hl] 0x00                        -- REC_FLIP
    ld hl hGameState
    inc [hl]
    ret

endingQuestOverText :: Asm ()
endingQuestOverText = do
    label EndingQuestOverText
    db [str "-YOUR QUEST IS OVER-", TEXT_END]

-- GS_ENDING_2E: Mario and Daisy walk on the scrolling background. At level screen 3, column 0 the rocket comes in
-- from the right edge; on its way left it hides Mario at X $50 and Daisy at X $40: they are aboard.
endingRocketArrives :: Asm ()
endingRocketArrives = do
    label EndingRocketArrives
    ldh a [hFrameCounter]
    and a 0x03                          -- every 4th frame
    jr nz ".rocket"
    ld hl (wRecord1 + REC_FRAME)
    ld a [hl]
    xor a 0x01
    ld [hl] a
    label ".rocket"
    ld hl wRecord4
    ld a [hl]
    and a a
    jr nz ".scroll"                     -- not there yet
    inc l
    inc l
    dec [hl]
    ld a [hl]
    cp a 0x50
    jr nz ".boardDaisy"
    ld a REC_HIDDEN
    ld [wPlayer] a
    jr ".scroll"
    label ".boardDaisy"
    cp a 0x40
    jr nz ".scroll"
    ld a REC_HIDDEN
    ld [wRecord1] a
    ld a 0x40                           -- 64 frames
    ldh [hTimer] a
    ld hl hGameState
    inc [hl]
    label ".scroll"
    call WalkRight
    call DecodeNextColumn
    ldh a [hLevelScreen]
    cp a 0x03
    ret nz
    ldh a [hLevelColumn]
    and a a
    ret nz
    ld hl wRecord4
    ld [hl] 0x00                        -- shown
    inc l
    inc l
    ld [hl] 0xC0                        -- at the right edge
    ret

-- GS_ENDING_2F: from now on the rocket is the player's record: copy the first six bytes and light the engine.
endingBoardRocket :: Asm ()
endingBoardRocket = do
    label EndingBoardRocket
    ldh a [hTimer]
    and a a
    ret nz
    ld hl wRecord4
    ld de wPlayer
    ld b 0x06                           -- visibility, Y, X, frame, priority, flip
    label ".copy"
    ld a [hli]
    ld [de] a
    inc e
    dec b
    jr nz ".copy"
    ld hl wPlayerAnim
    ld [hl] FRAME_ROCKET
    ld hl (wRecord4 + REC_Y)
    ld [hl] 0xF0                        -- the old record: below the screen
    ld hl hGameState
    inc [hl]
    ret

-- GS_ENDING_30: the rocket climbs to Y $58, 1 px every 2nd frame.
endingLiftOff :: Asm ()
endingLiftOff = do
    label EndingLiftOff
    call DrawPlayerRecords
    ldh a [hFrameCounter]
    ld b a
    and a 0x01
    ret nz
    ld hl wRecord4
    ld [hl] 0xFF                        -- record free
    ld hl wPlayerY
    dec [hl]
    ld a [hli]                          -- HL = record X
    cp a 0x58
    jr z ".done"
    call EndingFlipFrame
    ret
    label ".done"
    ld hl hGameState
    inc [hl]
    ld a 0x04                           -- EndingFlight: four times 256 px
    ldh [hWork] a
    ret

-- Toggle bit 0 of a record frame every 4th frame (two-frame animation).
-- In: HL = X byte of the record. Clobbers A, L.
endingFlipFrame :: Asm ()
endingFlipFrame = do
    label EndingFlipFrame
    ldh a [hFrameCounter]
    and a 0x03
    ret nz
    inc l                               -- REC_FRAME
    ld a [hl]
    xor a 0x01
    ld [hl] a
    ret

-- GS_ENDING_FLIGHT: the flight. The background scrolls 2 px per frame and the ending song starts over when it is
-- finished. EndingFlightCount is called each time the scroll wraps through 0; both single pixels are tested, or an
-- odd position would miss it.
endingFlight :: Asm ()
endingFlight = do
    label EndingFlight
    call EndingAnimateRocket
    call DecodeNextColumn
    ldh a [hScrollX]
    inc a
    call z EndingFlightCount
    inc a
    call z EndingFlightCount
    ldh [hScrollX] a
    ld a [wSongPlaying]
    and a a
    ret nz
    ld a SONG_ENDING
    ld [wSongRequest] a
    ret

-- Animate the rocket and draw all the records.
endingAnimateRocket :: Asm ()
endingAnimateRocket = do
    label EndingAnimateRocket
    ld hl wPlayerX
    call EndingFlipFrame
    call DrawPlayerRecords
    ret

-- One more 256 px flown. After the last one the level gives way to the sky: the status bar is given up (LYC := 0,
-- the split moves to the top line), blank columns start to come in and the three clouds are set up.
-- Keeps A (the scroll value of the caller). Clobbers DE, HL.
endingFlightCount :: Asm ()
endingFlightCount = do
    label EndingFlightCount
    push af
    ldh a [hWork]
    dec a
    ldh [hWork] a
    jr nz ".done"
    ldh [rLYC] a                        -- A = 0
    ld a 33                             -- columns to blank in EndingScrollAway
    ldh [hWork] a
    ld a 0x54                           -- just right of the visible area
    ldh [hColumnDest] a
    call QueueBlankColumn
    ld hl wRecord1
    ld de EndingCloudRecord1
    call CopyCloudRecord
    ld hl wRecord2
    ld de EndingCloudRecord2
    call CopyCloudRecord
    ld hl wRecord3
    ld de EndingCloudRecord3
    call CopyCloudRecord
    ld hl hGameState
    inc [hl]
    label ".done"
    pop af
    ret

-- Queue a blank level column for the VBlank copy, and blank the two cells above it (map rows 0 and 1, the status
-- bar) directly.
-- In: hColumnDest. Clobbers A, B, HL.
queueBlankColumn :: Asm ()
queueBlankColumn = do
    label QueueBlankColumn
    ld hl wColumnBuffer
    ld b 0x10
    ld a TILE_BLANK
    label ".fill"
    ld [hli] a
    dec b
    jr nz ".fill"
    ld a COLUMN_READY
    ldh [hColumnState] a
    ld b 0x02                           -- the two status bar rows
    ldh a [hColumnDest]
    sub a 0x20
    ld l a
    ld h (high vBGMap0)
    label ".wait"
    ldh a [rSTAT]
    and a STAT_MODE_MASK
    jr nz ".wait"
    ld [hl] TILE_BLANK
    ld a l
    sub a 0x20
    ld l a
    dec b
    jr nz ".wait"
    ret

-- In: DE = 5 bytes, HL = sprite record.
copyCloudRecord :: Asm ()
copyCloudRecord = do
    label CopyCloudRecord
    ld b 0x05
    label ".loop"
    ld a [de]
    ld [hli] a
    inc de
    dec b
    jr nz ".loop"
    ret

-- Clouds: visibility, Y, X, frame, priority (behind the background). The hidden ones appear when DriftClouds first
-- gives them a new height.
endingCloudRecord1 :: Asm ()
endingCloudRecord1 = do
    label EndingCloudRecord1
    db [0x00, 0x30, 0xD0, 0x29, OAMF_PRIORITY]

endingCloudRecord2 :: Asm ()
endingCloudRecord2 = do
    label EndingCloudRecord2
    db [REC_HIDDEN, 0x70, 0x10, 0x2A, OAMF_PRIORITY]

endingCloudRecord3 :: Asm ()
endingCloudRecord3 = do
    label EndingCloudRecord3
    db [REC_HIDDEN, 0x40, 0x70, 0x29, OAMF_PRIORITY]

-- GS_ENDING_SCROLL_AWAY: scroll on, 2 px per frame, while 33 blank columns replace the level. Then stop, move the
-- split to line 96 and point the text at the credits.
endingScrollAway :: Asm ()
endingScrollAway = do
    label EndingScrollAway
    call EndingCommon
    ldh a [hScrollX]
    inc a
    inc a
    ldh [hScrollX] a
    and a 0x08                          -- bit 3 changes every 8 px
    ld b a
    ldh a [hScrollPhase]
    cp a b
    ret nz                              -- no new column yet
    xor a 0x08
    ldh [hScrollPhase] a
    call QueueBlankColumn
    ldh a [hWork]
    dec a
    ldh [hWork] a
    ret nz
    label ".done"
    xor a a
    ldh [hScrollX] a
    ld a 96
    ldh [rLYC] a
    ld hl CreditsText
    ld a h
    ldh [hTextPosHi] a
    ld a l
    ldh [hTextPosLo] a
    ld a 240                            -- 240 frames before the first page
    ldh [hTimer] a
    ld hl hGameState
    inc [hl]
    ret

-- Move the three clouds 1 px left; they cross the screen forever. When one reaches X $E0, off screen, it is shown
-- and gets a new height from the divider register and its old height, never $40-$67, where the rocket flies. X skips
-- 0 ($01 is followed by $FE).
driftClouds :: Asm ()
driftClouds = do
    label DriftClouds
    ld hl (wRecord1 + REC_X)
    ld de 0x0010
    ld b 0x03
    label ".record"
    dec [hl]
    ld a [hl]
    cp a 0x01
    jr nz ".wrapped"
    ld [hl] 0xFE
    jr ".next"
    label ".wrapped"
    cp a 0xE0
    jr nz ".next"
    push hl
    ldh a [rDIV]
    dec l                               -- REC_Y
    add a [hl]
    and a 0x7F
    cp a 0x68
    jr nc ".setY"
    and a 0x3F
    label ".setY"
    ld [hld] a
    ld [hl] 0x00                        -- shown
    pop hl
    label ".next"
    add hl de
    dec b
    jr nz ".record"
    ret
