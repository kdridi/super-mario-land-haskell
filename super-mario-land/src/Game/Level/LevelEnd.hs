{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Level.LevelEnd where

import Game.Common

source :: Source
source = sourceFile "level/level_end"
    [ section "Level End Wait" ROM0
        [ levelEndWait
        , timeBonus
        , levelEndChoice
        ]
    , section "Level End Touch" ROM0
        [ levelEndTouch
        ]
    ]

-- SECTION "Level End Wait"

-- End of a level: LevelEndTouch ends it, LevelEndWait lets the song play, TimeBonus turns the remaining time into
-- points, LevelEndChoice picks what comes next.

-- State GS_LEVEL_END_WAIT. After hTimer frames, goes to the time bonus. In the third level of a world all objects
-- vanish; in 4-3 the time bonus is skipped.
levelEndWait :: Asm ()
levelEndWait = do
    label LevelEndWait
    ld hl hTimer
    ld a [hl]
    and a a
    jr z ".over"
    call DrawPlayerRecords
    ret
    label ".over"
    ld a [wLevelWon]
    and a a                             -- last boss beaten: no extra wait
    jr nz ".toTally"
    ld a 0x40                           -- frames before the count
    ldh [hTimer] a
    label ".toTally"
    ld a GS_TIME_BONUS
    ldh [hGameState] a
    xor a a                             -- normal music tempo
    ld [wHurry] a
    ldh [rTMA] a
    ldh a [hLevel]
    and a 0x0F
    cp a LEVEL_NUM_LAST
    ret nz
    call AllObjectsVanish
    ldh a [hLevel]
    cp a LEVEL_4_3
    ret nz
    ld a GS_LEVEL_END_CHOICE
    ldh [hGameState] a
    ret

-- State GS_TIME_BONUS: one unit of time per frame becomes 10 points. In the third level of a world the objects still
-- run, so that their vanishing animation can finish.
timeBonus :: Asm ()
timeBonus = do
    label TimeBonus
    ldh a [hLevel]
    and a 0x0F
    cp a LEVEL_NUM_LAST
    jr nz ".step"
    xor a a                             -- no object of the enemy list appears at block 0
    ld [wLevelBlock] a
    call ObjectsFrame
    label ".step"
    ldh a [hTimer]
    and a a
    ret nz
    ld hl wTime
    ld a [hli]
    ld b [hl]
    or a b
    jr z ".done"
    ld a 0x01                           -- LevelTimer takes a whole unit on this call
    ld [wTimeDivider] a
    ldh a [hCurBank]
    ldh [hSavedBank] a
    ld a (bank LevelTimerAndPopups)
    ldh [hCurBank] a
    ld [rROMB] a
    call LevelTimerAndPopups
    ldh a [hSavedBank]
    ldh [hCurBank] a
    ld [rROMB] a
    ld de 0x0010                        -- 10 points
    call AddScore
    ld a 0x01
    ldh [hTimer] a
    xor a a
    ld [wHurry] a
    ld a [wTime]                        -- a sound on even units only
    and a 0x01
    ret nz
    ld a SFX_TALLY
    ld [wSfxRequest] a
    ret
    label ".done"
    ld a GS_LEVEL_END_CHOICE
    ldh [hGameState] a
    ld a 0x26                           -- frames before the choice
    ldh [hTimer] a
    ret

-- State GS_LEVEL_END_CHOICE. Third level of a world: world-end sequence. Otherwise the exit taken decides: the one on
-- the ground leads to the next level, the upper one to the bonus game.
-- hCurBank stays on bank 2 for the bonus game, whose state handlers are there.
levelEndChoice :: Asm ()
levelEndChoice = do
    label LevelEndChoice
    ldh a [hTimer]
    and a a
    ret nz
    xor a a
    ld [wHurry] a
    ldh [rTMA] a
    ldh a [hLevel]
    and a 0x0F
    cp a LEVEL_NUM_LAST
    ld a GS_WORLD_END_WAIT              -- the state WorldEndEntry expects in A
    jr z WorldEndEntry
    ld a [wPlayerY]                     -- height of the exit
    cp a 0x60
    jr c ".toBonus"
    cp a 0xA0
    jr nc ".toBonus"
    ld a GS_NEXT_LEVEL
    jr ".setState"
    label ".toBonus"
    ld a (bank LevelTimerAndPopups)
    ldh [hCurBank] a
    ld [rROMB] a
    ld a GS_BONUS_CLEAR
    label ".setState"
    ldh [hGameState] a
    ret

-- SECTION "Level End Touch"

-- The player reaches the end of the level, or has beaten the last boss (wLevelWon). Jumped to from the player's
-- probes; clobbers everything. A player who is not POWER_BIG becomes small.
levelEndTouch :: Asm ()
levelEndTouch = do
    label LevelEndTouch
    ldh a [hPower]
    cp a POWER_BIG                      -- keep the size bit of the pose
    ld b 0xFF
    jr z ".frame"
    ld b 0x0F
    xor a a
    ldh [hPower] a
    label ".frame"
    ld a [wPlayerAnim]
    and a b
    ld [wPlayerAnim] a
    ld b a
    and a 0x0F
    cp a 0x0A
    jr nc ".state"                      -- vehicle poses are kept, the others become standing
    ld a b
    and a 0xF0
    ld [wPlayerAnim] a
    label ".state"
    ld a GS_LEVEL_END_WAIT
    ldh [hGameState] a
    ld a [wLevelWon]
    and a a
    jr nz ".clear"
    ld a SONG_LEVEL_END
    ld [wSongRequest] a
    ld a 0xF0                           -- frames
    ldh [hTimer] a
    label ".clear"
    call ClearSprites
    xor a a
    ld [wPlayer] a                      -- visible
    ld [wHurry] a                       -- normal music tempo
    ldh [rTMA] a
    ret
