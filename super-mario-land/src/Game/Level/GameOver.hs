{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Level.GameOver where

import Game.Common

-- Names used only in this module
pattern GameOverText = Sym "GameOverText"

source :: Source
source = sourceFile "level/game_over"
    [ section "Game Over" ROM0
        [ gameOver
        , gameOverText
        , gameOverWait
        ]
    ]

-- SECTION "Game Over"

-- End of the game: a GAME OVER banner climbs over the frozen picture, then the title screen comes back.

-- State GS_GAME_OVER. Writes the text to the window map, starts the song and grants the continues: one per 100,000
-- points, 9 at most. The STAT handler then raises the window one line per frame and lets it rest for hWork frames.
gameOver :: Asm ()
gameOver = do
    label GameOver
    ld hl vBGMap1
    ld de GameOverText
    ld b 0x11                           -- tiles
    label ".tile"
    ld a [de]
    ld c a
    label ".wait1"
    ldh a [rSTAT]
    and a STAT_MODE_MASK
    jr nz ".wait1"
    label ".wait2"
    ldh a [rSTAT]
    and a STAT_MODE_MASK
    jr nz ".wait2"
    ld [hl] c
    inc l
    inc de
    dec b
    jr nz ".tile"
    ld a SONG_GAME_OVER
    ld [wSongRequest] a
    ldh a [hLevel]
    ld [wContinueLevel] a
    ld a [wScore + 2]                   -- the 100,000s digit
    and a 0xF0
    swap a
    ld b a
    ld a [wContinues]
    add a b
    cp a 0x0A                           -- at most 9
    jr c ".store"
    ld a 0x09
    label ".store"
    ld [wContinues] a
    ld hl wOAMBuffer
    xor a a
    ld b 0xA0                           -- the whole sprite buffer
    label ".clear"
    ld [hli] a
    dec b
    jr nz ".clear"
    ld [wHurry] a                       -- normal music tempo
    ldh [rTMA] a
    ld hl rWY                           -- window at the left edge, only its first line visible
    ld [hl] 0x8F
    inc hl
    ld [hl] 0x07
    ld a 0xFF                           -- frames the banner rests at the top
    ldh [hWork] a
    ld hl hGameState                    -- GS_GAME_OVER_WAIT
    inc [hl]
    ret

-- 17 tiles.
gameOverText :: Asm ()
gameOverText = do
    label GameOverText
    db [str "     GAME  OVER  "]

-- State GS_GAME_OVER_WAIT: back to the title when the banner is finished (the STAT handler sets wBannerDone).
gameOverWait :: Asm ()
gameOverWait = do
    label GameOverWait
    ld a [wBannerDone]
    and a a
    call nz ReturnToTitle
    ret
