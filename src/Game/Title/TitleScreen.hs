{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Title.TitleScreen where

import Game.Common

-- Names used only in this module
pattern ContinueText = Sym "ContinueText"
pattern TitleStart = Sym "TitleStart"
pattern Title_Select = Sym "Title_Select"
pattern Title_LevelSelect = Sym "Title_LevelSelect"
pattern TitleStartGame = Sym "TitleStartGame"
pattern DemoLevels = Sym "DemoLevels"

source :: Source
source = sourceFile "title/title_screen"
    [ section "Title Setup" ROM0
        [ titleSetup
        , continueText
        , titleStart
        , title_Select
        , titleMenu
        , title_LevelSelect
        , titleStartGame
        , demoLevels
        ]
    ]

-- SECTION "Title Setup"

-- State GS_TITLE_SETUP: loads and draws the title screen, updates the top score, and prepares the next demo. CONTINUE
-- is offered when there are continues left and fewer than two games have been completed.
-- Bank 2 must be mapped. Turns display and interrupts back on.
-- Sprites: 0 = number of continues, 1 = menu cursor, 2-4 = level select.
titleSetup :: Asm ()
titleSetup = do
    label TitleSetup
    xor a a
    ldh [rLCDC] a
    di
    ldh [hScrollX] a
    ld hl wOAMBuffer
    ld b 0x9F                           -- 159 bytes: the last byte of sprite 39 is missed
    label ".clearOAM"
    ld [hli] a
    dec b
    jr nz ".clearOAM"
    ldh [hPower] a                      -- POWER_SMALL
    ld [wBannerLYC] a
    ld [wBannerDone] a
    ld hl wDemoRunLeft                  -- the demo starts from its beginning
    ld [hli] a
    ld [hli] a
    ld [hli] a
    ld a [wCompletionsSaved]            -- the demo clears hCompletions
    ldh [hCompletions] a
    ld hl Gfx_Title
    ld de (vTiles2 + 16 * 48)
    ld bc 0x0500                        -- 80 tiles
    call CopyBytes
    ld hl Gfx_TitleMenu
    ld de vTiles1
    ld bc 0x0170                        -- 23 tiles
    call CopyBytes
    ld hl (Gfx_Common + 16 * 131)
    ldh a [hCompletions]                -- the menu cursor: a mushroom, or another picture once the game was completed
    cp a 0x01
    jr c ".modeTile"
    ld hl (Gfx_Common + 16 * 228)
    label ".modeTile"
    ld de (vTiles0 + 16 * 0xAC)
    ld bc 0x0010
    call CopyBytes
    ld hl Gfx_Background
    ld de vTiles2
    ld bc 0x02C0                        -- 44 tiles
    call CopyBytes
    ld hl Gfx_Background
    ld de vTiles0
    ld bc 0x02A0                        -- 42 tiles, the same pictures for sprites
    call CopyBytes
    call ClearTileMaps
    xor a a                             -- first screen
    ldh [hLevelScreen] a
    ldh a [hLevelIndex]
    push af
    ld a LEVEL_INDEX_TITLE              -- the title map is stored like a level
    ldh [hLevelIndex] a
    call LevelStartDraw
    pop af
    ldh [hLevelIndex] a
    ld a 0x3C                           -- top row
    ld hl vBGMap0
    call Fill20
    -- single tiles of the top two rows
    ld hl (vBGMap0 + 32 * 0 + 4)
    ld [hl] 0x94
    ld hl (vBGMap0 + 32 * 1 + 2)
    ld [hl] 0x95
    inc l
    ld [hl] 0x96
    inc l
    ld [hl] 0x8C
    ld hl (vBGMap0 + 32 * 1 + 15)
    ld [hl] 0x3F
    inc l
    ld [hl] 0x4C
    inc l
    ld [hl] 0x4D
    label ".topScore"
    ld hl (wScore + 2)
    ld de (wTopScore + 2)
    ld b 0x03
    label ".topScoreCompare"
    ld a [de]                           -- from the highest byte
    sub a [hl]
    jr c ".topScoreCopy"
    jr nz ".topScoreShow"
    dec e
    dec l
    dec b
    jr nz ".topScoreCompare"
    jr ".topScoreShow"
    label ".topScoreCopy"
    ld hl (wScore + 2)
    ld de (wTopScore + 2)
    ld b 0x03
    label ".topScoreCopyByte"
    ld a [hld]
    ld [de] a
    dec e
    dec b
    jr nz ".topScoreCopyByte"
    label ".topScoreShow"
    ld de (wTopScore + 2)               -- PrintBCD6 starts at the highest byte
    ld hl (vBGMap0 + 32 * 11 + 9)
    call PrintBCD6
    ld hl (wOAMBuffer + 4 * 1)
    ld [hl] 0x78                        -- cursor on the first line
    ld a [wContinues]
    and a a
    jr z ".end"
    ldh a [hCompletions]
    cp a 0x02                           -- level select replaces CONTINUE
    jr c ".continueLine"
    jr ".end"
    label ".continueLine"
    ld hl ContinueText
    ld de (vBGMap0 + 32 * 14 + 6)
    ld b 0x0A
    label ".continueText"
    ld a [hli]
    ld [de] a
    inc e
    dec b
    jr nz ".continueText"
    ld hl wOAMBuffer                    -- number of continues
    ld [hl] 0x80
    inc l
    ld [hl] 0x88
    inc l
    ld a [wContinues]                   -- a digit is its own tile id
    ld [hl] a
    inc l
    ld [hl] 0x00
    inc l                               -- sprite 1, the cursor
    ld [hl] 0x80                        -- cursor on the CONTINUE line
    label ".end"
    inc l                               -- X and tile of the cursor
    ld [hl] 0x28
    inc l
    ld [hl] 0xAC
    xor a a
    ldh [rIF] a
    ld a LCDC_GAME
    ldh [rLCDC] a
    ei
    ld a GS_TITLE_MENU
    ldh [hGameState] a
    xor a a
    ldh [hInRoom] a
    ld a 0x28
    ld [wDemoDelay] a                   -- before the demo starts, in units of 16 frames (counted by MainLoop)
    ldh [hAttract] a
    ld hl wDemoNumber                   -- next demo
    inc [hl]
    ld a [hl]
    cp a 0x03
    ret nz
    ld [hl] 0x00
    ret

-- 10 tiles; the sprite with the number of continues follows.
continueText :: Asm ()
continueText = do
    label ContinueText
    db [str "CONTINUE *"]

-- Start was pressed. On the first line: new game from 1-1 (from the chosen level when level select is unlocked), and
-- the continues are lost. On the second line: spends a continue and starts at wContinueLevel. Keeps: BC, D, HL.
titleStart :: Asm ()
titleStart = do
    label TitleStart
    ld a [wOAMBuffer + 4 * 1]           -- cursor on the first line?
    cp a 0x78
    jr z ".newGame"
    ld a [wContinues]
    dec a
    ld [wContinues] a
    ld a [wContinueLevel]
    ldh [hLevel] a
    ld e 0x00                           -- hLevelIndex = position of the level code in this list
    cp a LEVEL_1_1
    jr z ".setIndex"
    inc e
    cp a 0x12
    jr z ".setIndex"
    inc e
    cp a 0x13
    jr z ".setIndex"
    inc e
    cp a 0x21
    jr z ".setIndex"
    inc e
    cp a 0x22
    jr z ".setIndex"
    inc e
    cp a 0x23
    jr z ".setIndex"
    inc e
    cp a 0x31
    jr z ".setIndex"
    inc e
    cp a 0x32
    jr z ".setIndex"
    inc e
    cp a 0x33
    jr z ".setIndex"
    inc e
    cp a 0x41
    jr z ".setIndex"
    inc e
    cp a 0x42
    jr z ".setIndex"
    inc e                               -- 4-3
    label ".setIndex"
    ld a e
    label ".store"
    ldh [hLevelIndex] a
    jp TitleStartGame
    label ".newGame"
    xor a a
    ld [wContinues] a
    ldh a [hCompletions]
    cp a 0x02                           -- level select: keep the level chosen
    jp nc TitleStartGame
    ld a LEVEL_1_1
    ldh [hLevel] a
    xor a a
    jr ".store"

-- Select moves the cursor to the other line. It only looks at wContinues, so it also works when level select hides the
-- CONTINUE line.
title_Select :: Asm ()
title_Select = do
    label Title_Select
    ld a [wContinues]
    and a a
    jr z Title_LevelSelect
    ld hl (wOAMBuffer + 4 * 1)
    ld a [hl]
    xor a 0xF8                          -- Y $78 <-> $80
    ld [hl] a
    jr Title_LevelSelect

-- State GS_TITLE_MENU: menu, level select, and the start of a demo when nothing happens for a while.
titleMenu :: Asm ()
titleMenu = do
    label TitleMenu
    ldh a [hJoyPressed]
    ld b a
    bit JOY_START b
    jr nz TitleStart
    bit JOY_SELECT b
    jr nz Title_Select

-- Level select, unlocked by two completed games: A steps through the levels, three sprites show the choice. Then the
-- delay before the demo.
-- In: B = hJoyPressed.
title_LevelSelect :: Asm ()
title_LevelSelect = do
    label Title_LevelSelect
    ldh a [hCompletions]
    cp a 0x02
    jr c ".demoTimer"
    bit JOY_A b
    jr z ".showLevel"
    ldh a [hLevel]
    inc a
    ld b a
    and a 0x0F
    cp a (LEVEL_NUM_LAST + 1)
    ld a b
    jr nz ".setLevel"
    add a 0x0D                          -- x-4 becomes (x+1)-1
    label ".setLevel"
    ldh [hLevel] a
    ldh a [hLevelIndex]
    inc a
    cp a (LEVEL_INDEX_4_3 + 1)
    jr nz ".setIndex"
    ld a LEVEL_1_1
    ldh [hLevel] a
    xor a a
    label ".setIndex"
    ldh [hLevelIndex] a
    label ".showLevel"
    ld hl (wOAMBuffer + 4 * 2)
    ldh a [hLevel]
    ld b 0x78                           -- Y
    ld c a
    and a 0xF0
    swap a
    ld [hl] b
    inc l
    ld [hl] 0x78
    inc l
    ld [hli] a
    inc l
    ld a c
    and a 0x0F
    ld [hl] b
    inc l
    ld [hl] 0x88
    inc l
    ld [hli] a
    inc l
    ld [hl] b
    inc l
    ld [hl] 0x80                        -- the dash between the digits
    inc l
    ld [hl] 0x29
    label ".demoTimer"
    ld a [wDemoDelay]
    and a a
    ret nz
    ld a [wDemoNumber]
    sla a
    ld e a
    ld d 0x00
    ld hl DemoLevels
    add hl de
    ld a [hli]
    ldh [hLevel] a
    ld a [hl]
    ldh [hLevelIndex] a
    ld a 0x50                           -- how long the demo lasts, in units of 16 frames (counted by MainLoop)
    ld [wDemoDelay] a
    ld a GS_GAME_START
    ldh [hGameState] a
    xor a a
    ldh [hCompletions] a                -- demos use the enemies of the first game; TitleSetup restores the value
    ret

-- Leaves the title for a real game: sound driver reset, timer interrupt on. (A demo does not come here, .demoTimer
-- sets its state directly.) Keeps: BC, DE, HL.
titleStartGame :: Asm ()
titleStartGame = do
    label TitleStartGame
    ld a GS_GAME_START
    ldh [hGameState] a
    xor a a
    ldh [rIF] a
    ldh [hAttract] a
    ld [wTimeHidden] a                  -- time digits on
    dec a                               -- SONG_STOP, which has no effect: the silence comes from SoundResetEntry
    ld [wSongRequest] a
    ld a (bank SoundResetEntry)         -- hCurBank does not change
    ld [rROMB] a
    call SoundResetEntry
    ldh a [hCurBank]
    ld [rROMB] a
    xor a a
    ld [wSfxRequest] a
    ld [wWaveSfxRequest] a
    ld [wNoiseSfxRequest] a
    ld a 0x07                           -- VBlank, STAT and timer
    ldh [rIE] a
    ret

-- hLevel and hLevelIndex of each demo.
demoLevels :: Asm ()
demoLevels = do
    label DemoLevels
    db [0x11, 0]                        -- 1-1
    db [0x12, 1]                        -- 1-2
    db [0x33, 8]                        -- 3-3
