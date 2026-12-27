{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Audio.Songs where

import Game.Common

-- Names used only in this module
pattern SongTable = Sym "SongTable"
pattern SongRequest_reset = Sym "SongRequest_reset"
pattern StereoNoiseEffect = Sym "StereoNoiseEffect"
pattern StereoStep_ret = Sym "StereoStep_ret"
pattern StereoStep_Write = Sym "StereoStep_Write"
pattern SongPanTable = Sym "SongPanTable"
pattern CopyWord = Sym "CopyWord"
pattern SongStart = Sym "SongStart"

source :: Source
source = sourceFile "audio/songs"
    [ section "Song Table" ROMX
        [ songTable
        ]
    , section "Sound Reset" ROMX
        [ soundReset
        , silenceChannels
        , channel1EffectDispatch
        , noiseEffectDispatch
        , songRequest_reset
        , songRequest
        , stereoNoiseEffect
        , stereoStep_ret
        , stereoStep
        , stereoStep_Write
        , songPanTable
        , copyWordAtPointer
        , copyWord
        , songStart
        ]
    ]

-- SECTION "Song Table"

-- Songs in the order of their numbers (SONG_*). A song header is a byte that nothing reads, the address of the note-
-- length table, then the address of the order list of each channel (0 = channel not used). The songs themselves are
-- generated from assets/music.

songTable :: Asm ()
songTable = do
    label SongTable
    dw [Song_LevelClear]                -- 1 SONG_LEVEL_END
    dw [Song_LifeLost]                  -- 2 SONG_DEATH
    dw [Song_Ruins]                     -- 3 SONG_RUINS
    dw [Song_PipeRoom]                  -- 4 SONG_PIPE_ROOM
    dw [Song_Vehicle]                   -- 5 SONG_VEHICLE
    dw [Song_World4]                    -- 6 SONG_WORLD4
    dw [Song_Overworld]                 -- 7 SONG_OVERWORLD
    dw [Song_World2]                    -- 8 SONG_WORLD2
    dw [Song_BonusGame]                 -- 9 SONG_BONUS
    dw [Song_BonusWalk]                 -- 10 SONG_BONUS_WALK
    dw [Song_Boss]                      -- 11 SONG_BOSS
    dw [Song_Star]                      -- 12 SONG_STAR
    dw [Song_BonusPrize]                -- 13 SONG_BONUS_PRIZE
    dw [Song_BonusNoPrize]              -- 14 SONG_BONUS_NO_PRIZE
    dw [Song_WorldEnd]                  -- 15 SONG_WORLD_END
    dw [Song_GameOver]                  -- 16 SONG_GAME_OVER
    dw [Song_Ending]                    -- 17 SONG_ENDING
    dw [Song_WorldEndMessage]           -- 18 SONG_MESSAGE
    dw [Song_FinalBoss]                 -- 19 SONG_FINAL_BOSS

-- SECTION "Sound Reset"

-- Reset of the driver, dispatch of the effect requests, start of a song, and stereo panning.

-- Stops the music and every effect, and forgets a pause. Clobbers A.
soundReset :: Asm ()
soundReset = do
    label SoundReset
    xor a a
    ld [wSfxPlaying] a
    ld [wSongPlaying] a
    ld [wWaveSfxPlaying] a
    ld [wNoiseSfxPlaying] a
    ld [wSndCh1 + CH_FLAGS] a
    ld [wSndCh2 + CH_FLAGS] a
    ld [wSndCh3 + CH_FLAGS] a
    ld [wSndCh4 + CH_FLAGS] a
    ldh [hPauseRequest] a
    ldh [hPauseJingle] a
    ld a NR51_ALL
    ldh [rNR51] a

-- Silences the four channels without touching the state of the driver. Clobbers A.
silenceChannels :: Asm ()
silenceChannels = do
    label SilenceChannels
    ld a 0x08                           -- volume 0 with the DAC still on: no click
    ldh [rNR12] a
    ldh [rNR22] a
    ldh [rNR42] a
    ld a 0x80                           -- restart, so that the new volume takes effect
    ldh [rNR14] a
    ldh [rNR24] a
    ldh [rNR44] a
    xor a a
    ldh [rNR10] a                       -- sweep off, wave DAC off
    ldh [rNR30] a
    ret

-- Starts the requested square effect, or else continues the one that is playing. A start handler may refuse (see
-- Game/Audio/SfxSquare.hs). While an effect plays, bit 7 of CH_FLAGS keeps the music off the channel.
channel1EffectDispatch :: Asm ()
channel1EffectDispatch = do
    label Channel1EffectDispatch
    ld de wSfxRequest
    ld a [de]
    and a a
    jr z ".continue"
    cp a SFX_REQUEST_END
    jr nc ".continue"
    ld hl (wSndCh1 + CH_FLAGS)          -- the channel now belongs to the effect
    set 7 [hl]
    ld hl SfxStartTable
    call EffectTableWord
    jp hl
    label ".continue"
    inc e
    ld a [de]
    and a a
    jr z ".none"
    ld hl SfxContinueTable
    call TableWord
    jp hl
    label ".none"
    ret

-- The same for the noise channel.
noiseEffectDispatch :: Asm ()
noiseEffectDispatch = do
    label NoiseEffectDispatch
    ld de wNoiseSfxRequest
    ld a [de]
    and a a
    jr z ".continue"
    cp a NOISE_REQUEST_END
    jr nc ".continue"
    ld hl (wSndCh4 + CH_FLAGS)          -- the channel now belongs to the effect
    set 7 [hl]
    ld hl NoiseStartTable
    call EffectTableWord
    jp hl
    label ".continue"
    inc e
    ld a [de]
    and a a
    jr z ".none"
    ld hl NoiseContinueTable
    call TableWord
    jp hl
    label ".none"
    ret

songRequest_reset :: Asm ()
songRequest_reset = do
    label SongRequest_reset
    jp SoundReset

-- Starts the requested song and loads its panning record. 0 and numbers from SONG_REQUEST_END up are ignored; that
-- includes SONG_STOP, so the test for $FF below never succeeds.
songRequest :: Asm ()
songRequest = do
    label SongRequest
    ld hl wSongRequest
    ld a [hli]
    and a a
    ret z
    cp a SONG_REQUEST_END
    ret nc
    ld [hl] a                           -- wSongPlaying
    cp a 0xFF                           -- never true, see above
    jr z SongRequest_reset
    ld b a
    ld hl SongTable
    ld a b
    and a 0x1F
    call TableWord
    call SongStart
    jp ".record"
    label ".record"
    ld a [wSongPlaying]
    ld hl SongPanTable
    label ".recordSeek"
    dec a
    jr z ".recordLoad"
    inc hl
    inc hl
    inc hl
    inc hl
    jr ".recordSeek"
    label ".recordLoad"
    ld a [hli]
    ldh [hPanMode] a
    ld a [hli]
    ldh [hPanPeriod] a
    ld a [hli]
    ldh [hPanA] a
    ldh [rNR51] a
    ld a [hli]
    ldh [hPanB] a
    xor a a
    ldh [hPanCounter] a
    ldh [hPanPhase] a
    ret

-- While an explosion sounds, it jumps from one side to the other every 2 ticks. Only reached during a song that pans.
-- In: HL = hPanCounter. Keeps: HL.
stereoNoiseEffect :: Asm ()
stereoNoiseEffect = do
    label StereoNoiseEffect
    ld a [wNoiseSfxPlaying]
    cp a NOISE_EXPLODE
    ret nz
    ld a [hl]
    bit 1 a
    ld a NR51_NOISE_OFF_RIGHT
    jr z ".write"
    ld a NR51_NOISE_OFF_LEFT
    label ".write"
    call StereoStep_Write

stereoStep_ret :: Asm ()
stereoStep_ret = do
    label StereoStep_ret
    ret

-- One tick of panning: every hPanPeriod ticks, NR51 changes from hPanA to hPanB or back.
stereoStep :: Asm ()
stereoStep = do
    label StereoStep
    ld a [wSongPlaying]
    and a a
    ret z
    ldh a [hPanMode]
    cp a 0x01
    jr z StereoStep_ret                 -- no panning
    ld hl hPanCounter
    call StereoNoiseEffect
    inc [hl]
    ld a [hli]
    cp a [hl]
    ret nz
    dec l
    ld [hl] 0x00
    inc l
    inc l                               -- hPanPhase
    inc [hl]
    ldh a [hPanA]
    bit 0 [hl]                          -- even: hPanA, odd: hPanB
    jr z StereoStep_Write
    ldh a [hPanB]

stereoStep_Write :: Asm ()
stereoStep_Write = do
    label StereoStep_Write
    ldh [rNR51] a
    ret

-- For each song: mode (1 = no panning, only the first NR51 value is used), period in ticks, the two NR51 values.
songPanTable :: Asm ()
songPanTable = do
    label SongPanTable
    db [0x02, 0x24, 0xED, 0xDE]         -- 1 SONG_LEVEL_END
    db [0x01, 0x18, 0xBD, 0x00]         -- 2 SONG_DEATH
    db [0x02, 0x20, 0x7F, 0xB7]         -- 3 SONG_RUINS
    db [0x01, 0x18, 0xED, 0x7F]         -- 4 SONG_PIPE_ROOM
    db [0x01, 0x18, 0xFF, 0xF7]         -- 5 SONG_VEHICLE
    db [0x02, 0x40, 0x7F, 0xF7]         -- 6 SONG_WORLD4
    db [0x02, 0x40, 0x7F, 0xF7]         -- 7 SONG_OVERWORLD
    db [0x01, 0x18, 0xFF, 0xF7]         -- 8 SONG_WORLD2
    db [0x01, 0x10, 0xFF, 0xA5]         -- 9 SONG_BONUS
    db [0x01, 0x00, 0x65, 0x00]         -- 10 SONG_BONUS_WALK
    db [0x01, 0x00, 0xFF, 0x00]         -- 11 SONG_BOSS
    db [0x02, 0x08, 0x7F, 0xB5]         -- 12 SONG_STAR
    db [0x01, 0x00, 0xED, 0x00]         -- 13 SONG_BONUS_PRIZE
    db [0x01, 0x00, 0xED, 0x00]         -- 14 SONG_BONUS_NO_PRIZE
    db [0x01, 0x00, 0xFF, 0x00]         -- 15 SONG_WORLD_END
    db [0x01, 0x00, 0xED, 0x00]         -- 16 SONG_GAME_OVER
    db [0x02, 0x18, 0x7E, 0xE7]         -- 17 SONG_ENDING
    db [0x01, 0x18, 0xED, 0xE7]         -- 18 SONG_MESSAGE
    db [0x01, 0x00, 0xDE, 0x00]         -- 19 SONG_FINAL_BOSS

-- Copies the word that the pointer at HL points to.
-- In: DE = destination. Out: A = high byte of the word, HL + 1, E + 1. Clobbers BC.
copyWordAtPointer :: Asm ()
copyWordAtPointer = do
    label CopyWordAtPointer
    ld a [hli]
    ld c a
    ld a [hl]
    ld b a
    -- for an unused channel the pointer is 0, and the two bytes read at $0000 are never used
    ld a [bc]
    ld [de] a
    inc e
    inc bc
    ld a [bc]
    ld [de] a
    ret

-- In: HL = source, DE = destination. Out: HL + 2, E + 1. Clobbers A.
copyWord :: Asm ()
copyWord = do
    label CopyWord
    ld a [hli]
    ld [de] a
    inc e
    ld a [hli]
    ld [de] a
    ret

-- Sets up the four channel blocks for a song; its first notes sound at the next music tick.
-- In: HL = song header. Clobbers everything.
songStart :: Asm ()
songStart = do
    label SongStart
    call SilenceChannels
    xor a a
    ldh [hPanCounter] a
    ldh [hPanPhase] a
    ld de wSongByte0
    ld b 0x00                           -- not used
    ld a [hli]
    ld [de] a
    inc e
    call CopyWord                       -- wSongLengthTable
    ld de wSndCh1
    call CopyWord                       -- order-list position
    ld de wSndCh2
    call CopyWord
    ld de wSndCh3
    call CopyWord
    ld de wSndCh4
    call CopyWord
    ld hl wSndCh1
    ld de (wSndCh1 + CH_READ_POS)
    call CopyWordAtPointer              -- CH_READ_POS
    ld hl wSndCh2
    ld de (wSndCh2 + CH_READ_POS)
    call CopyWordAtPointer
    ld hl wSndCh3
    ld de (wSndCh3 + CH_READ_POS)
    call CopyWordAtPointer
    ld hl wSndCh4
    ld de (wSndCh4 + CH_READ_POS)
    call CopyWordAtPointer
    ld bc 0x0410                        -- one tick left on each channel: B = 4 channels, C = size of a block
    ld hl (wSndCh1 + CH_LENGTH)
    label ".counter"
    ld [hl] 0x01
    ld a c
    add a l
    ld l a
    dec b
    jr nz ".counter"
    xor a a
    ld [wSndCh1 + CH_NOTE_TICKS] a
    ld [wSndCh2 + CH_NOTE_TICKS] a
    ld [wSndCh3 + CH_NOTE_TICKS] a
    ret
