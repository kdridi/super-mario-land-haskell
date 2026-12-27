{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Level.Music where

import Game.Common

-- Names used only in this module
pattern LevelSongs = Sym "LevelSongs"

source :: Source
source = sourceFile "level/music"
    [ section "Level Music" ROM0
        [ levelMusic
        , levelSongs
        ]
    ]

-- SECTION "Level Music"

-- (Re)starts the song of the level, or of the pipe room. Does nothing while the invincibility song plays.
-- Keeps: BC. Trap: the sound driver is mapped without updating hCurBank, and the timer interrupt restores the bank
-- from hCurBank: if it hits during SoundResetEntry, the driver goes on in the wrong bank.
levelMusic :: Asm ()
levelMusic = do
    label LevelMusic
    ld a [wStarTimer]
    and a a
    ret nz
    ld a (bank SoundResetEntry)
    ld [rROMB] a
    call SoundResetEntry
    ldh a [hCurBank]
    ld [rROMB] a
    ldh a [hPipeRoomScreen]
    and a a
    jr nz ".pipeRoom"
    ldh a [hLevelIndex]
    ld hl LevelSongs
    ld e a
    ld d 0x00
    add hl de
    ld a [hl]
    ld [wSongRequest] a
    ret
    label ".pipeRoom"
    ld a SONG_PIPE_ROOM
    ld [wSongRequest] a
    ret

-- Song number of each level.
levelSongs :: Asm ()
levelSongs = do
    label LevelSongs
    db [SONG_OVERWORLD, SONG_OVERWORLD, SONG_RUINS] -- 1-1, 1-2, 1-3
    db [SONG_WORLD2, SONG_WORLD2, SONG_VEHICLE] -- 2-1, 2-2, 2-3
    db [SONG_OVERWORLD, SONG_RUINS, SONG_RUINS] -- 3-1, 3-2, 3-3
    db [SONG_WORLD4, SONG_WORLD4, SONG_VEHICLE] -- 4-1, 4-2, 4-3
