{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Audio.Driver where

import Game.Common

-- Names used only in this module
pattern SoundUpdate = Sym "SoundUpdate"
pattern SoundUpdate_channels = Sym "SoundUpdate_channels"
pattern SoundUpdate_clearRequests = Sym "SoundUpdate_clearRequests"
pattern SoundUpdate_Exit = Sym "SoundUpdate_Exit"
pattern PauseJingle_Start = Sym "PauseJingle_Start"
pattern PauseJingle_Stop = Sym "PauseJingle_Stop"
pattern PauseJingle_Step = Sym "PauseJingle_Step"
pattern PauseNoteA = Sym "PauseNoteA"
pattern PauseNoteB = Sym "PauseNoteB"
pattern WaveEffect = Sym "WaveEffect"
pattern WaveHit_Regs = Sym "WaveHit_Regs"
pattern WaveEffect_start = Sym "WaveEffect_start"
pattern WaveEffect_tick = Sym "WaveEffect_tick"

source :: Source
source = sourceFile "audio/driver"
    [ section "Sound Update" ROMX
        [ soundUpdate
        , soundUpdate_channels
        , soundUpdate_clearRequests
        , soundUpdate_Exit
        , pauseJingle_Start
        , pauseJingle_Stop
        , pauseJingle_Step
        , pauseNoteA
        , waveEffect
        , waveHit_Regs
        , waveEffect_start
        , waveEffect_tick
        ]
    , section "Sound Update Entry" ROMX
        [ soundUpdateEntry
        , soundResetEntry
        ]
    ]

-- SECTION "Sound Update"

-- The sound driver: music sequencer (Game/Audio/Sequencer.hs, Game/Audio/Songs.hs) and sound effects (Game/Audio/Sfx*.hs). The timer interrupt
-- calls it 64 times per second, faster when the level time runs out (rTMA). The game never calls it directly: it
-- writes a number into wSongRequest, wSfxRequest, wNoiseSfxRequest, wWaveSfxRequest or hPauseRequest, and the next
-- tick consumes it.

-- One tick of the driver. Keeps all registers. Ends with its own reti and runs with interrupts enabled, so VBlank and
-- STAT are not delayed.
-- Order: pause jingle, square effects, noise effects, wave effect, song request, music, panning. All requests are then
-- cleared, so of two requests made for one channel between two ticks only the last one is heard.
soundUpdate :: Asm ()
soundUpdate = do
    label SoundUpdate
    push af
    push bc
    push de
    push hl
    -- Probably meant for rIE ($FFFF): $03 would keep the timer out during the tick, $07 below would let it in again.
    -- As written it reaches the MBC1 RAM-enable area, where neither value does anything
    ld a 0x03
    ld [0x00FF] a
    ei
    ldh a [hPauseRequest]
    cp a 0x01                           -- the game was just paused
    jr z PauseJingle_Start
    cp a 0x02                           -- the pause just ended
    jr z PauseJingle_Stop
    ldh a [hPauseJingle]
    and a a
    jr nz PauseJingle_Step              -- jingle running: nothing else plays
    -- UpdateLives also sets a latch, so that the extra-life sound survives a pause: post the request again
    ld c (low hExtraLifeLatch)
    ldh a [c]
    and a a
    jr z SoundUpdate_channels
    xor a a
    ldh [c] a
    ld a SFX_EXTRA_LIFE
    ld [wSfxRequest] a

soundUpdate_channels :: Asm ()
soundUpdate_channels = do
    label SoundUpdate_channels
    call Channel1EffectDispatch
    call NoiseEffectDispatch
    call WaveEffect
    call SongRequest
    call SeqTick                        -- music
    call StereoStep

soundUpdate_clearRequests :: Asm ()
soundUpdate_clearRequests = do
    label SoundUpdate_clearRequests
    xor a a
    ld [wSfxRequest] a
    ld [wSongRequest] a
    ld [wWaveSfxRequest] a
    ld [wNoiseSfxRequest] a
    ldh [hPauseRequest] a
    ld a 0x07
    ld [0x00FF] a
    -- falls through
    assert (here .==. SoundUpdate_Exit)

soundUpdate_Exit :: Asm ()
soundUpdate_Exit = do
    label SoundUpdate_Exit
    pop hl
    pop de
    pop bc
    pop af
    reti

-- The pause jingle: four notes on channel 2 (A B A B, 8 ticks each) while everything else is silent. hPauseJingle
-- counts down from $30 and is held at $11 until the pause ends; while it is not 0 the rest of the driver does not run.
-- These are pieces of SoundUpdate, not callable routines.
pauseJingle_Start :: Asm ()
pauseJingle_Start = do
    label PauseJingle_Start
    call SilenceChannels
    xor a a
    ld [wSfxPlaying] a
    ld [wWaveSfxPlaying] a
    ld [wNoiseSfxPlaying] a
    ld a 0x30                           -- 48 ticks
    ldh [hPauseJingle] a
    label ".noteA"
    ld hl PauseNoteA
    label ".send"
    call EffectStart_Ch2
    jr SoundUpdate_clearRequests
    label ".noteB"
    ld hl PauseNoteB
    jr ".send"

pauseJingle_Stop :: Asm ()
pauseJingle_Stop = do
    label PauseJingle_Stop
    xor a a
    ldh [hPauseJingle] a
    jr SoundUpdate_channels

pauseJingle_Step :: Asm ()
pauseJingle_Step = do
    label PauseJingle_Step
    ld hl hPauseJingle
    dec [hl]
    ld a [hl]
    cp a 0x28
    jr z "PauseJingle_Start.noteB"
    cp a 0x20
    jr z "PauseJingle_Start.noteA"
    cp a 0x18
    jr z "PauseJingle_Start.noteB"
    cp a 0x10
    jr nz SoundUpdate_clearRequests
    inc [hl]                            -- held here until the pause ends
    jr SoundUpdate_clearRequests

-- NR21-NR24 for the two notes of the jingle.
pauseNoteA :: Asm ()
pauseNoteA = do
    label PauseNoteA
    db [0xB2, 0xE3, 0x83, 0xC7]
    label PauseNoteB
    db [0xB2, 0xE3, 0xC1, 0xC7]

-- The only effect of the wave channel, WAVE_SFX_HIT: an object that needs several hits is hit. Its pitch starts at a
-- random value, rises for 13 ticks, then falls until tick 30, with a random jitter from rDIV on every write.
waveEffect :: Asm ()
waveEffect = do
    label WaveEffect
    ld a [wWaveSfxRequest]
    cp a WAVE_SFX_HIT
    jr z WaveEffect_start
    ld a [wWaveSfxPlaying]
    cp a 0x01
    jr z WaveEffect_tick
    ret

-- NR30-NR34 at the start of the effect; the pitch is rewritten at each tick.
waveHit_Regs :: Asm ()
waveHit_Regs = do
    label WaveHit_Regs
    db [0x80, 0x3A, 0x20, 0xB0, 0xC6]

-- Takes the wave channel from the music (bit 7 of CH_FLAGS) and loads the wave of the effect.
-- In: A = WAVE_SFX_HIT.
waveEffect_start :: Asm ()
waveEffect_start = do
    label WaveEffect_start
    ld [wWaveSfxPlaying] a
    ld hl (wSndCh3 + CH_FLAGS)
    set 7 [hl]
    xor a a
    ld [wWaveSfxTick] a
    ldh [rNR30] a                       -- wave RAM may only be written while the channel is off
    ld hl WaveSfx
    call LoadWaveRam
    ldh a [rDIV]                        -- random start pitch, $D0-$EF
    and a 0x1F
    ld b a
    ld a 0xD0
    add a b
    ld [wWaveSfxPitch] a
    ld hl WaveHit_Regs
    jp EffectStart_Ch3

-- One tick of the running effect. At the end the channel goes back to the music, with the wave table of the song.
waveEffect_tick :: Asm ()
waveEffect_tick = do
    label WaveEffect_tick
    ldh a [rDIV]
    and a 0x07                          -- random jitter for the 3 low bits of the pitch
    ld b a
    ld hl wWaveSfxTick
    inc [hl]
    ld a [hl]
    ld hl wWaveSfxPitch
    cp a 0x0E
    jr nc ".fall"
    inc [hl]
    inc [hl]
    label ".write"
    ld a [hl]
    and a 0xF8
    or a b
    ld c (low rNR33)
    ldh [c] a
    ret
    label ".fall"
    cp a 0x1E
    jr z ".stop"
    dec [hl]
    dec [hl]
    dec [hl]
    jr ".write"
    label ".stop"
    xor a a
    ld [wWaveSfxPlaying] a
    ldh [rNR30] a
    ld hl (wSndCh3 + CH_FLAGS)
    res 7 [hl]                          -- back to the music
    -- on the wave channel CH_ENVELOPE holds the address of the wave table
    ld bc (wSndCh3 + CH_ENVELOPE)
    ld a [bc]
    ld l a
    inc c
    ld a [bc]
    ld h a
    jp LoadWaveRam                      -- the next note switches the channel on again

-- SECTION "Sound Update Entry"

-- Entry points of the driver for the other banks, at a fixed address at the end of bank 3. Bank 3 must be mapped.

-- One tick of the driver; called by the timer interrupt.
soundUpdateEntry :: Asm ()
soundUpdateEntry = do
    label SoundUpdateEntry
    jp SoundUpdate

-- Stops the music and every effect. Clobbers A. This is how the game asks for silence: there is no song number for it.
soundResetEntry :: Asm ()
soundResetEntry = do
    label SoundResetEntry
    jp SoundReset
