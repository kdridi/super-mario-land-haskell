{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Bonus.Game where

import Game.Common

-- Names used only in this module
pattern BonusSetup = Sym "BonusSetup"
pattern BonusSelect = Sym "BonusSelect"
pattern BonusWalk = Sym "BonusWalk"
pattern BonusLadderDown = Sym "BonusLadderDown"
pattern BonusLadderUp = Sym "BonusLadderUp"
pattern BonusWalkFrames = Sym "BonusWalkFrames"

source :: Source
source = sourceFile "bonus/game"
    [ section "Bonus Setup Entry" ROMX
        [ bonusSetupEntry
        , bonusSelectEntry
        , bonusWalkEntry
        , bonusLadderDownEntry
        , bonusLadderUpEntry
        , bonusPrizeEntry
        ]
    , section "Bonus Setup" ROMX
        [ bonusSetup
        , bonusSelect
        , bonusWalk
        , bonusLadderDown
        , bonusLadderUp
        , bonusWalkFrames
        ]
    ]

-- SECTION "Bonus Setup Entry"

-- The bonus game, played when a level is left through its upper exit: a ladder jumps between four floors, A sends
-- the figure walking, and the prize waits at the right end of the floor where the walk ends.
-- GameStateTable (bank 0) points at these jumps, not at the handlers. LevelEndChoice maps bank 2 before the first
-- bonus state.
bonusSetupEntry :: Asm ()
bonusSetupEntry = do
    label BonusSetupEntry
    jp BonusSetup

bonusSelectEntry :: Asm ()
bonusSelectEntry = do
    label BonusSelectEntry
    jp BonusSelect

bonusWalkEntry :: Asm ()
bonusWalkEntry = do
    label BonusWalkEntry
    jp BonusWalk

bonusLadderDownEntry :: Asm ()
bonusLadderDownEntry = do
    label BonusLadderDownEntry
    jp BonusLadderDown

bonusLadderUpEntry :: Asm ()
bonusLadderUpEntry = do
    label BonusLadderUpEntry
    jp BonusLadderUp

bonusPrizeEntry :: Asm ()
bonusPrizeEntry = do
    label BonusPrizeEntry
    jp BonusPrize

-- SECTION "Bonus Setup"

-- GS_BONUS_SETUP: stand the figure at the left end of a random floor (taken from the divider register).
-- The figure is OAM entries 12-15: top left, top right, bottom left, bottom right. Its tile ids are base, +1, +$10,
-- +$11, with BONUS_TILES_BIG added for the big player. The attribute bytes are already 0 (BonusClearScreen).
bonusSetup :: Asm ()
bonusSetup = do
    label BonusSetup
    ld hl (wOAMBuffer + 4 * 12)         -- the figure
    ldh a [rDIV]
    and a 0x03
    inc a                               -- floor 1-4
    ld b a
    ld a (BONUS_ROW1_Y - BONUS_ROW_STEP)
    label ".row"
    add a BONUS_ROW_STEP
    dec b
    jr nz ".row"
    ld b a                              -- B = Y of the row being written
    ld [hli] a                          -- top left
    ld a BONUS_FIGURE_X
    ld c a
    ld [hli] a
    xor a a
    ld d a
    ldh a [hPower]
    cp a POWER_BIG
    jr nz ".tiles"
    ld a BONUS_TILES_BIG
    ld d a
    label ".tiles"
    ld a d                              -- D = tile id
    ld [hli] a
    inc l
    ld a b                              -- top right
    ld [hli] a
    ld a c
    add a 0x08
    ld [hli] a
    ld a d
    inc a
    ld [hli] a
    inc l
    ld a b
    add a 0x08                          -- bottom left
    ld b a
    ld [hli] a
    ld a c
    ld [hli] a
    ld a d
    add a 0x10
    ld d a
    ld [hli] a
    inc l
    ld a b
    ld [hli] a
    ld a c
    add a 0x08                          -- bottom right
    ld [hli] a
    inc d
    ld a d
    ld [hl] a
    ld a GS_BONUS_SELECT
    ldh [hGameState] a
    ret

-- GS_BONUS_SELECT: the moving choice. Every third call wBonusSelectStep advances through 1-6. An odd step shows a
-- ladder between two floors (1: floors 1-2, 3: floors 2-3, 5: floors 3-4), the even step after it erases that
-- ladder. Each time an odd step ends the figure goes one floor down, or from the lowest floor back to the top.
-- Only the four tiles and their address are prepared here; BonusDrawLadder writes them in the next state and comes
-- back.
-- A starts the walk, but only while a ladder is on screen. It is tested as held, not as newly pressed, so keeping A
-- down takes the first ladder shown. The step restarts at 0 then, so that ladder stays on screen for the walk.
bonusSelect :: Asm ()
bonusSelect = do
    label BonusSelect
    ld a [wBonusSelectStep]             -- odd = a ladder is shown
    bit 0 a
    jr z ".tick"
    ldh a [hJoyHeld]
    bit JOY_A a
    jp nz ".go"
    label ".tick"
    ld hl wBonusSelectDivider
    ld a [hl]
    inc a
    ld [hl] a
    cp a 0x03                           -- one step every third call
    ret nz
    xor a a
    ld [hl] a
    ld a [wBonusSelectStep]             -- the step that is ending
    bit 0 a
    jr z ".tiles"                       -- an even step ends: the figure stays
    ld hl (wOAMBuffer + 4 * 12)
    ld b 0x04
    ld a [hl]
    cp a BONUS_ROW4_Y
    jr z ".toTop"
    label ".rowDown"
    ld a BONUS_ROW_STEP                 -- one floor down
    add a [hl]
    ld [hli] a
    inc l
    inc l
    inc l
    dec b
    jr nz ".rowDown"
    jr ".tiles"
    label ".toTop"
    ld b 0x02                           -- upper pair
    ld a BONUS_ROW1_Y
    label ".topUpper"
    ld [hli] a
    inc l
    inc l
    inc l
    dec b
    jr nz ".topUpper"
    ld b 0x02                           -- lower pair
    ld a (BONUS_ROW1_Y + 8)
    label ".topLower"
    ld [hli] a
    inc l
    inc l
    inc l
    dec b
    jr nz ".topLower"
    label ".tiles"
    -- The ladders all stand in column 10; this is their top cell on floor 1 (map row 7).
    ld hl (vBGMap0 + 32 * 7 + 10)
    ld bc (32 * 3)                      -- three map rows: the next gap
    ld de wBonusSelectStep
    ld a [de]
    inc a
    ld [de] a
    cp a 0x03                           -- steps 1-2: first gap
    jr c ".storeAddr"
    add hl bc                           -- steps 3-4: second gap
    cp a 0x05
    jr c ".storeAddr"
    add hl bc                           -- steps 5-6: third gap
    cp a 0x07
    jr c ".storeAddr"
    ld hl (vBGMap0 + 32 * 7 + 10)       -- past step 6: back to step 1
    xor a a
    inc a
    ld [de] a
    label ".storeAddr"
    ld a h                              -- high byte first
    ld [wBonusMapAddr] a
    ld a l
    ld [wBonusMapAddr + 1] a
    ld hl wBonusLadderTiles
    ld a [de]
    bit 0 a
    jr z ".gapTiles"
    ld a TILE_BONUS_LADDER_TOP          -- odd step: a ladder
    ld [hli] a
    ld a TILE_BONUS_LADDER
    ld [hli] a
    ld a TILE_BONUS_LADDER
    ld [hli] a
    ld a TILE_BONUS_LADDER_BOTTOM
    ld [hl] a
    jr ".draw"
    label ".gapTiles"
    ld a TILE_BONUS_FLOOR               -- even step: the gap without it
    ld [hli] a
    ld a TILE_BLANK
    ld [hli] a
    ld a TILE_BLANK
    ld [hli] a
    ld a TILE_BONUS_FLOOR
    ld [hl] a
    label ".draw"
    ld a GS_BONUS_LADDER_DRAW
    ldh [hGameState] a
    ret
    label ".go"
    xor a a                             -- ready for the next bonus game
    ld [wBonusSelectDivider] a
    ld [wBonusSelectStep] a
    ld [wBonusUnused1A] a
    ld a GS_BONUS_WALK
    ldh [hGameState] a
    ret

-- GS_BONUS_WALK: the figure walks right, 1 px and one animation group per call, until sprite X reaches $80; then
-- GS_BONUS_PRIZE. The map tile under its feet decides on the way: TILE_BONUS_LADDER_TOP = go down,
-- TILE_BONUS_LADDER_BOTTOM = go up, so it always takes a ladder it meets.
-- wBonusWalkTimer delays that test: 1 normally (test on every call), 8 after a ladder, to let the figure leave the
-- cell where the ladder ends.
bonusWalk :: Asm ()
bonusWalk = do
    label BonusWalk
    ld hl wBonusMusicOn                 -- first call only
    ld a [hl]
    and a a
    jr nz ".step"
    inc [hl]
    ld hl wSongRequest
    ld a SONG_BONUS_WALK
    ld [hl] a
    label ".step"
    ld hl (wOAMBuffer + 4 * 12 + 1)     -- X byte of the first sprite
    ld de BonusWalkFrames
    ld b 0x04
    ld a [wBonusAnimIndex]
    and a a
    jr z ".sprite"
    label ".seek"
    inc de
    dec a
    jr nz ".seek"
    label ".sprite"
    inc [hl]
    inc l                               -- tile byte
    ld a [de]
    ld c a
    cp a BONUS_ANIM_END                 -- end of the list: back to the first group
    jr nz ".tile"
    ld de BonusWalkFrames
    xor a a
    ld [wBonusAnimIndex] a
    ld a [de]
    ld c a
    label ".tile"
    ldh a [hPower]
    cp a POWER_BIG
    jr nz ".store"
    ld a c
    add a BONUS_TILES_BIG
    ld c a
    label ".store"
    ld a c
    ld [hli] a
    inc de
    inc l                               -- X byte of the next sprite
    inc l
    dec b
    jr nz ".sprite"
    ld a [wBonusAnimIndex]
    add a 0x04
    ld [wBonusAnimIndex] a
    ld hl (wOAMBuffer + 4 * 12 + 1)
    ld a [hld]
    cp a 0x80                           -- the prize cell is 24 px further right (BonusPrize)
    jr nc ".end"
    add a 0x04                          -- probe: 4 px inside, 16 px below the top of the figure
    ldh [hProbeX] a
    ld a [hl]
    add a 0x10
    ldh [hProbeY] a
    ld bc wBonusWalkTimer
    ld a [bc]
    dec a
    ld [bc] a
    ret nz
    ld a 0x01
    ld [bc] a
    call ReadTileAtProbe
    -- HL = map address left by ReadTileAtProbe; this second read does not wait for HBlank
    ld a [hl]
    cp a TILE_BONUS_LADDER_TOP
    jr z ".toDown"
    cp a TILE_BONUS_LADDER_BOTTOM
    jr z ".toUp"
    ret
    label ".toDown"
    ld a GS_BONUS_LADDER_DOWN
    ldh [hGameState] a
    ret
    label ".toUp"
    ld a GS_BONUS_LADDER_UP
    ldh [hGameState] a
    ret
    label ".end"
    xor a a                             -- for the next bonus game
    ld [wBonusMusicOn] a
    ld a GS_BONUS_PRIZE
    ldh [hGameState] a
    ret

-- GS_BONUS_LADDER_DOWN: 1 px down per call with the walk animation, until the figure stands on floor 2, 3 or 4.
bonusLadderDown :: Asm ()
bonusLadderDown = do
    label BonusLadderDown
    ld hl (wOAMBuffer + 4 * 12)
    ld b 0x04
    ld de BonusWalkFrames
    ld a [wBonusAnimIndex]
    and a a
    jr z ".sprite"
    ld c a
    label ".seek"
    inc de
    dec c
    jr nz ".seek"
    label ".sprite"
    inc [hl]
    inc l                               -- tile byte
    inc l
    ld a [de]
    ld c a
    cp a BONUS_ANIM_END
    jr nz ".tile"
    ld de BonusWalkFrames
    xor a a
    ld [wBonusAnimIndex] a
    ld a [de]
    ld c a
    label ".tile"
    ldh a [hPower]
    cp a POWER_BIG
    jr nz ".store"
    ld a c
    add a BONUS_TILES_BIG
    ld c a
    label ".store"
    ld a c
    ld [hli] a
    inc de
    inc l
    dec b
    jr nz ".sprite"
    ld a [wBonusAnimIndex]
    add a 0x04
    ld [wBonusAnimIndex] a
    ld hl (wOAMBuffer + 4 * 12)
    ld a [hl]
    cp a BONUS_ROW2_Y
    jr z ".end"
    cp a BONUS_ROW3_Y
    jr z ".end"
    cp a BONUS_ROW4_Y
    jr z ".end"
    ret
    label ".end"
    ld a 0x08                           -- no ladder test for 8 calls
    ld [wBonusWalkTimer] a
    ld a GS_BONUS_WALK
    ldh [hGameState] a
    ret

-- GS_BONUS_LADDER_UP: the same upwards, until floor 1, 2 or 3.
bonusLadderUp :: Asm ()
bonusLadderUp = do
    label BonusLadderUp
    ld hl (wOAMBuffer + 4 * 12)
    ld b 0x04
    ld de BonusWalkFrames
    ld a [wBonusAnimIndex]
    and a a
    jr z ".sprite"
    ld c a
    label ".seek"
    inc de
    dec c
    jr nz ".seek"
    label ".sprite"
    dec [hl]
    inc l                               -- tile byte
    inc l
    ld a [de]
    ld c a
    cp a BONUS_ANIM_END
    jr nz ".tile"
    ld de BonusWalkFrames
    xor a a
    ld [wBonusAnimIndex] a
    ld a [de]
    ld c a
    label ".tile"
    ldh a [hPower]
    cp a POWER_BIG
    jr nz ".store"
    ld a c
    add a BONUS_TILES_BIG
    ld c a
    label ".store"
    ld a c
    ld [hli] a
    inc de
    inc l
    dec b
    jr nz ".sprite"
    ld a [wBonusAnimIndex]
    add a 0x04
    ld [wBonusAnimIndex] a
    ld hl (wOAMBuffer + 4 * 12)
    ld a [hl]
    cp a BONUS_ROW1_Y
    jr z ".end"
    cp a BONUS_ROW2_Y
    jr z ".end"
    cp a BONUS_ROW3_Y
    jr z ".end"
    ret
    label ".end"
    ld a 0x08                           -- no ladder test for 8 calls
    ld [wBonusWalkTimer] a
    ld a GS_BONUS_WALK
    ldh [hGameState] a
    ret

-- Walk animation: groups of four tile ids, one per sprite of the figure, one group per call. wBonusAnimIndex is the
-- byte offset of the current group; it restarts on BONUS_ANIM_END, so the list must hold whole groups.
bonusWalkFrames :: Asm ()
bonusWalkFrames = do
    label BonusWalkFrames
    db [0x02, 0x03, 0x12, 0x13]
    db [0x02, 0x03, 0x12, 0x13]
    db [0x02, 0x03, 0x12, 0x13]
    db [0x02, 0x03, 0x12, 0x13]
    db [0x04, 0x05, 0x14, 0x15]
    db [0x04, 0x05, 0x14, 0x15]
    db [0x04, 0x05, 0x14, 0x15]
    db [0x04, 0x05, 0x14, 0x15]
    db [0x00, 0x01, 0x16, 0x17]
    db [0x00, 0x01, 0x16, 0x17]
    db [0x00, 0x01, 0x16, 0x17]
    db [0x00, 0x01, 0x16, 0x17]
    db [0x04, 0x05, 0x14, 0x15]
    db [0x04, 0x05, 0x14, 0x15]
    db [0x04, 0x05, 0x14, 0x15]
    db [0x04, 0x05, 0x14, 0x15]
    db [BONUS_ANIM_END]
