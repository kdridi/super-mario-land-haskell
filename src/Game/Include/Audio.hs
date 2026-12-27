{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

-- Sound: effect and song numbers, fields of the sound blocks, song data.

module Game.Include.Audio where

import SM83

pattern SFX_JUMP = Sym "SFX_JUMP"
pattern SFX_FIRE = Sym "SFX_FIRE"
pattern SFX_STOMP = Sym "SFX_STOMP"
pattern SFX_POWER_UP = Sym "SFX_POWER_UP"
pattern SFX_COIN = Sym "SFX_COIN"
pattern SFX_POWER_DOWN = Sym "SFX_POWER_DOWN"
pattern SFX_BUMP = Sym "SFX_BUMP"
pattern SFX_EXTRA_LIFE = Sym "SFX_EXTRA_LIFE"
pattern SFX_LAUNCH = Sym "SFX_LAUNCH"
pattern SFX_TALLY = Sym "SFX_TALLY"
pattern SFX_ITEM_OUT = Sym "SFX_ITEM_OUT"
pattern SFX_REQUEST_END = Sym "SFX_REQUEST_END"
pattern NOISE_EXPLODE = Sym "NOISE_EXPLODE"
pattern NOISE_BREAK = Sym "NOISE_BREAK"
pattern NOISE_BLINK = Sym "NOISE_BLINK"
pattern NOISE_ENEMY_FIRE = Sym "NOISE_ENEMY_FIRE"
pattern NOISE_REQUEST_END = Sym "NOISE_REQUEST_END"
pattern WAVE_SFX_HIT = Sym "WAVE_SFX_HIT"
pattern SONG_LEVEL_END = Sym "SONG_LEVEL_END"
pattern SONG_DEATH = Sym "SONG_DEATH"
pattern SONG_RUINS = Sym "SONG_RUINS"
pattern SONG_PIPE_ROOM = Sym "SONG_PIPE_ROOM"
pattern SONG_VEHICLE = Sym "SONG_VEHICLE"
pattern SONG_WORLD4 = Sym "SONG_WORLD4"
pattern SONG_OVERWORLD = Sym "SONG_OVERWORLD"
pattern SONG_WORLD2 = Sym "SONG_WORLD2"
pattern SONG_BONUS = Sym "SONG_BONUS"
pattern SONG_BONUS_WALK = Sym "SONG_BONUS_WALK"
pattern SONG_BOSS = Sym "SONG_BOSS"
pattern SONG_STAR = Sym "SONG_STAR"
pattern SONG_BONUS_PRIZE = Sym "SONG_BONUS_PRIZE"
pattern SONG_BONUS_NO_PRIZE = Sym "SONG_BONUS_NO_PRIZE"
pattern SONG_WORLD_END = Sym "SONG_WORLD_END"
pattern SONG_GAME_OVER = Sym "SONG_GAME_OVER"
pattern SONG_ENDING = Sym "SONG_ENDING"
pattern SONG_MESSAGE = Sym "SONG_MESSAGE"
pattern SONG_FINAL_BOSS = Sym "SONG_FINAL_BOSS"
pattern SONG_REQUEST_END = Sym "SONG_REQUEST_END"
pattern SONG_STOP = Sym "SONG_STOP"
pattern FX_PLAYING = Sym "FX_PLAYING"
pattern FX_COUNTER = Sym "FX_COUNTER"
pattern FX_LIMIT = Sym "FX_LIMIT"
pattern FX_WORK = Sym "FX_WORK"
pattern CH_LENGTH = Sym "CH_LENGTH"
pattern CH_LENGTH_RELOAD = Sym "CH_LENGTH_RELOAD"
pattern CH_READ_POS = Sym "CH_READ_POS"
pattern CH_ENVELOPE = Sym "CH_ENVELOPE"
pattern CH_SKIP_ENVELOPE = Sym "CH_SKIP_ENVELOPE"
pattern CH_DUTY = Sym "CH_DUTY"
pattern CH_FREQ = Sym "CH_FREQ"
pattern CH_REST = Sym "CH_REST"
pattern CH_NOTE_TICKS = Sym "CH_NOTE_TICKS"
pattern CH_FLAGS = Sym "CH_FLAGS"
pattern SND_CH_WAVE = Sym "SND_CH_WAVE"
pattern SND_CH_NOISE = Sym "SND_CH_NOISE"
pattern SND_ORDER_STOP = Sym "SND_ORDER_STOP"
pattern SND_ORDER_LOOP = Sym "SND_ORDER_LOOP"
pattern SND_END = Sym "SND_END"
pattern REST = Sym "REST"
pattern SND_SET = Sym "SND_SET"
pattern SND_LEN = Sym "SND_LEN"
pattern REST_ENVELOPE = Sym "REST_ENVELOPE"
pattern C_2 = Sym "C_2"
pattern Cs2 = Sym "Cs2"
pattern D_2 = Sym "D_2"
pattern Ds2 = Sym "Ds2"
pattern E_2 = Sym "E_2"
pattern F_2 = Sym "F_2"
pattern Fs2 = Sym "Fs2"
pattern G_2 = Sym "G_2"
pattern Gs2 = Sym "Gs2"
pattern A_2 = Sym "A_2"
pattern As2 = Sym "As2"
pattern B_2 = Sym "B_2"
pattern C_3 = Sym "C_3"
pattern Cs3 = Sym "Cs3"
pattern D_3 = Sym "D_3"
pattern Ds3 = Sym "Ds3"
pattern E_3 = Sym "E_3"
pattern F_3 = Sym "F_3"
pattern Fs3 = Sym "Fs3"
pattern G_3 = Sym "G_3"
pattern Gs3 = Sym "Gs3"
pattern A_3 = Sym "A_3"
pattern As3 = Sym "As3"
pattern B_3 = Sym "B_3"
pattern C_4 = Sym "C_4"
pattern Cs4 = Sym "Cs4"
pattern D_4 = Sym "D_4"
pattern Ds4 = Sym "Ds4"
pattern E_4 = Sym "E_4"
pattern F_4 = Sym "F_4"
pattern Fs4 = Sym "Fs4"
pattern G_4 = Sym "G_4"
pattern Gs4 = Sym "Gs4"
pattern A_4 = Sym "A_4"
pattern As4 = Sym "As4"
pattern B_4 = Sym "B_4"
pattern C_5 = Sym "C_5"
pattern Cs5 = Sym "Cs5"
pattern D_5 = Sym "D_5"
pattern Ds5 = Sym "Ds5"
pattern E_5 = Sym "E_5"
pattern F_5 = Sym "F_5"
pattern Fs5 = Sym "Fs5"
pattern G_5 = Sym "G_5"
pattern Gs5 = Sym "Gs5"
pattern A_5 = Sym "A_5"
pattern As5 = Sym "As5"
pattern B_5 = Sym "B_5"
pattern C_6 = Sym "C_6"
pattern Cs6 = Sym "Cs6"
pattern D_6 = Sym "D_6"
pattern Ds6 = Sym "Ds6"
pattern E_6 = Sym "E_6"
pattern F_6 = Sym "F_6"
pattern Fs6 = Sym "Fs6"
pattern G_6 = Sym "G_6"
pattern Gs6 = Sym "Gs6"
pattern A_6 = Sym "A_6"
pattern As6 = Sym "As6"
pattern B_6 = Sym "B_6"
pattern C_7 = Sym "C_7"
pattern Cs7 = Sym "Cs7"
pattern D_7 = Sym "D_7"
pattern Ds7 = Sym "Ds7"
pattern E_7 = Sym "E_7"
pattern F_7 = Sym "F_7"
pattern Fs7 = Sym "Fs7"
pattern G_7 = Sym "G_7"
pattern Gs7 = Sym "Gs7"
pattern A_7 = Sym "A_7"
pattern As7 = Sym "As7"
pattern B_7 = Sym "B_7"
pattern DRUM_0 = Sym "DRUM_0"
pattern DRUM_1 = Sym "DRUM_1"
pattern DRUM_2 = Sym "DRUM_2"
pattern DRUM_3 = Sym "DRUM_3"

audioInc :: Include
audioInc = include "audio.inc" $ do
    -- Square-channel effects (wSfxRequest)
    equ SFX_JUMP            0x01
    equ SFX_FIRE            0x02        -- the player shoots
    equ SFX_STOMP           0x03        -- an object is stomped or destroyed by a shot
    equ SFX_POWER_UP        0x04        -- item taken; also entering a pipe
    equ SFX_COIN            0x05
    equ SFX_POWER_DOWN      0x06        -- the big player is hit
    equ SFX_BUMP            0x07        -- head against a block
    equ SFX_EXTRA_LIFE      0x08
    equ SFX_LAUNCH          0x09        -- Gira launcher, Roketon
    equ SFX_TALLY           0x0A        -- time bonus tick
    equ SFX_ITEM_OUT        0x0B        -- an item leaves its block; a gate cell opens
    equ SFX_REQUEST_END     0x0C        -- first invalid number

    -- Noise-channel effects (wNoiseSfxRequest)
    equ NOISE_EXPLODE       0x01
    equ NOISE_BREAK         0x02        -- block broken
    equ NOISE_BLINK         0x03        -- object knocked off; world-end blink
    equ NOISE_ENEMY_FIRE    0x04        -- an enemy shoots
    equ NOISE_REQUEST_END   0x05        -- first invalid number

    -- Wave-channel effect (wWaveSfxRequest)
    equ WAVE_SFX_HIT        0x01        -- a boss takes a hit

    -- Songs (wSongRequest)
    equ SONG_LEVEL_END      0x01
    equ SONG_DEATH          0x02
    equ SONG_RUINS          0x03        -- levels 1-3, 3-2, 3-3
    equ SONG_PIPE_ROOM      0x04
    equ SONG_VEHICLE        0x05        -- levels 2-3, 4-3
    equ SONG_WORLD4         0x06        -- levels 4-1, 4-2
    equ SONG_OVERWORLD      0x07        -- levels 1-1, 1-2, 3-1
    equ SONG_WORLD2         0x08        -- levels 2-1, 2-2
    equ SONG_BONUS          0x09
    equ SONG_BONUS_WALK     0x0A
    equ SONG_BOSS           0x0B
    equ SONG_STAR           0x0C
    equ SONG_BONUS_PRIZE    0x0D
    equ SONG_BONUS_NO_PRIZE 0x0E        -- flower prize when the player already has the fire power
    equ SONG_WORLD_END      0x0F
    equ SONG_GAME_OVER      0x10
    equ SONG_ENDING         0x11
    equ SONG_MESSAGE        0x12        -- world-end message
    equ SONG_FINAL_BOSS     0x13
    equ SONG_REQUEST_END    0x14        -- first invalid number
    equ SONG_STOP           0xFF        -- does not stop the music: the driver ignores every number from SONG_REQUEST_END up

    -- Fields of an effect block: offsets from wSfxRequest, wWaveSfxRequest, wNoiseSfxRequest
    equ FX_PLAYING          1           -- effect being played, 0 = none
    equ FX_COUNTER          2           -- ticks since the start
    equ FX_LIMIT            3           -- length in ticks
    equ FX_WORK             4           -- free for the effect

    -- Fields of a music channel block (wSndCh1-wSndCh4); bytes 0-1 are the position in the order list
    equ CH_LENGTH           2           -- ticks left for the current note
    equ CH_LENGTH_RELOAD    3           -- length of the following notes
    equ CH_READ_POS         4           -- address in the current pattern (2 bytes)
    equ CH_ENVELOPE         6           -- NRx2; wave channel: address of the wave (2 bytes)
    equ CH_SKIP_ENVELOPE    7           -- modulation mode; when it is not 0 the envelope is not loaded
    equ CH_DUTY             8           -- duty and length (NRx1); wave channel: output level (NR32)
    equ CH_FREQ             9           -- frequency (2 bytes)
    equ CH_REST             11          -- 1 = the current note is a rest
    equ CH_NOTE_TICKS       14          -- ticks since the note started, for the vibrato
    equ CH_FLAGS            15          -- bit 7: an effect owns the channel

    equ SND_CH_WAVE         0x03        -- hSndChannel: wave channel
    equ SND_CH_NOISE        0x04        -- hSndChannel: noise channel, the last one

    -- Song data: order lists
    equ SND_ORDER_STOP      0x0000      -- end of the song
    equ SND_ORDER_LOOP      0xFFFF      -- the next word is the place to continue from

    -- Song data: patterns
    equ SND_END             0x00        -- end of the pattern
    equ REST                0x01        -- silent note
    equ SND_SET             0x9D        -- envelope, modulation mode, duty/length follow (wave channel: wave address, output level)
    equ SND_LEN             0xA0        -- SND_LEN + n: length n of the song's note-length table for the following notes

    equ REST_ENVELOPE       0x08        -- NRx2 during a rest: volume 0 with the DAC on, so no click

    -- Notes of the square and wave channels (s = sharp)
    equ C_2                 0x02
    equ Cs2                 0x04
    equ D_2                 0x06
    equ Ds2                 0x08
    equ E_2                 0x0A
    equ F_2                 0x0C
    equ Fs2                 0x0E
    equ G_2                 0x10
    equ Gs2                 0x12
    equ A_2                 0x14
    equ As2                 0x16
    equ B_2                 0x18
    equ C_3                 0x1A
    equ Cs3                 0x1C
    equ D_3                 0x1E
    equ Ds3                 0x20
    equ E_3                 0x22
    equ F_3                 0x24
    equ Fs3                 0x26
    equ G_3                 0x28
    equ Gs3                 0x2A
    equ A_3                 0x2C
    equ As3                 0x2E
    equ B_3                 0x30
    equ C_4                 0x32
    equ Cs4                 0x34
    equ D_4                 0x36
    equ Ds4                 0x38
    equ E_4                 0x3A
    equ F_4                 0x3C
    equ Fs4                 0x3E
    equ G_4                 0x40
    equ Gs4                 0x42
    equ A_4                 0x44
    equ As4                 0x46
    equ B_4                 0x48
    equ C_5                 0x4A
    equ Cs5                 0x4C
    equ D_5                 0x4E
    equ Ds5                 0x50
    equ E_5                 0x52
    equ F_5                 0x54
    equ Fs5                 0x56
    equ G_5                 0x58
    equ Gs5                 0x5A
    equ A_5                 0x5C
    equ As5                 0x5E
    equ B_5                 0x60
    equ C_6                 0x62
    equ Cs6                 0x64
    equ D_6                 0x66
    equ Ds6                 0x68
    equ E_6                 0x6A
    equ F_6                 0x6C
    equ Fs6                 0x6E
    equ G_6                 0x70
    equ Gs6                 0x72
    equ A_6                 0x74
    equ As6                 0x76
    equ B_6                 0x78
    equ C_7                 0x7A
    equ Cs7                 0x7C
    equ D_7                 0x7E
    equ Ds7                 0x80
    equ E_7                 0x82
    equ F_7                 0x84
    equ Fs7                 0x86
    equ G_7                 0x88
    equ Gs7                 0x8A
    equ A_7                 0x8C
    equ As7                 0x8E
    equ B_7                 0x90

    -- Notes of the noise channel
    equ DRUM_0              0x01
    equ DRUM_1              0x06
    equ DRUM_2              0x0B
    equ DRUM_3              0x10
