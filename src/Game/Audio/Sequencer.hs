{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Audio.Sequencer where

import Game.Common

-- Names used only in this module
pattern SeqLoadWave = Sym "SeqLoadWave"
pattern SeqParams = Sym "SeqParams"
pattern SeqIncWord = Sym "SeqIncWord"
pattern SeqStoreWord = Sym "SeqStoreWord"
pattern SeqInc2Word = Sym "SeqInc2Word"
pattern SeqReadByte = Sym "SeqReadByte"
pattern SeqWaiting_skip = Sym "SeqWaiting_skip"
pattern SeqWaiting = Sym "SeqWaiting"
pattern SeqChannelDone = Sym "SeqChannelDone"
pattern SeqNextPattern = Sym "SeqNextPattern"
pattern SeqChannel = Sym "SeqChannel"
pattern SeqFetch_atLength = Sym "SeqFetch_atLength"
pattern SeqFetch = Sym "SeqFetch"
pattern SeqNextChannel = Sym "SeqNextChannel"
pattern SeqOut_keepEnvelope = Sym "SeqOut_keepEnvelope"
pattern SeqTableNibbleByte = Sym "SeqTableNibbleByte"
pattern SeqVibrato = Sym "SeqVibrato"

source :: Source
source = sourceFile "audio/sequencer"
    [ section "Sequencer" ROMX
        [ seqLoadWave
        , seqParams
        , seqIncWord
        , seqInc2Word
        , seqReadByte
        , seqWaiting_skip
        , seqWaiting
        , seqChannelDone
        , seqNextPattern
        , seqTick
        , seqChannel
        , seqFetch_atLength
        , seqFetch
        , seqNextChannel
        , seqOut_keepEnvelope
        , seqTableNibbleByte
        , seqVibrato
        ]
    ]

-- SECTION "Sequencer"

-- The music sequencer. Each channel has a 16-byte block (wSndCh1-4, fields CH_*). It walks an order list of pattern
-- addresses, then the bytes of each pattern:
--   SND_END      end of the pattern: next word of the order list, which is a pattern address,
--                SND_ORDER_LOOP + the place to go on from, or SND_ORDER_STOP
--   SND_SET      three bytes: envelope, 0, duty and vibrato; or, on the wave channel, wave address and level
--   SND_LEN + n  from here on, notes last entry n of the song's length table; a note always follows
--   other        a note: REST, C_2-B_7, or DRUM_* on the noise channel
-- SeqTick is the entry; the routines above it are reached by jumps from its loop. HL walks through the block of the
-- current channel and is never reloaded: the line comments give the field it points to.

-- SND_SET on the wave channel: loads the wave table at DE.
seqLoadWave :: Asm ()
seqLoadWave = do
    label SeqLoadWave
    push hl
    xor a a
    ldh [rNR30] a                       -- wave RAM may only be written while the channel is off
    ld l e
    ld h d
    call LoadWaveRam
    pop hl
    jr "SeqParams.done"

-- SND_SET: copies the three setting bytes to CH_ENVELOPE, CH_SKIP_ENVELOPE and CH_DUTY.
-- In: HL = CH_READ_POS.
seqParams :: Asm ()
seqParams = do
    label SeqParams
    call SeqIncWord
    call SeqReadByte
    ld e a
    call SeqIncWord
    call SeqReadByte
    ld d a
    call SeqIncWord
    call SeqReadByte
    ld c a
    inc l                               -- CH_ENVELOPE
    inc l
    ld [hl] e                           -- envelope; wave: address, low
    inc l
    ld [hl] d                           -- 0; wave: address, high
    inc l
    ld [hl] c                           -- duty and vibrato; wave: output level
    dec l                               -- CH_READ_POS
    dec l
    dec l
    dec l
    push hl
    ld hl hSndChannel
    ld a [hl]
    pop hl
    cp a SND_CH_WAVE
    jr z SeqLoadWave
    label ".done"
    call SeqIncWord
    jp SeqFetch

-- Add 1 (SeqIncWord) or 2 (SeqInc2Word) to the word at HL. Clobbers A.
seqIncWord :: Asm ()
seqIncWord = do
    label SeqIncWord
    push de
    ld a [hli]
    ld e a
    ld a [hld]
    ld d a
    inc de
    label SeqStoreWord
    ld a e
    ld [hli] a
    ld a d
    ld [hld] a
    pop de
    ret

seqInc2Word :: Asm ()
seqInc2Word = do
    label SeqInc2Word
    push de
    ld a [hli]
    ld e a
    ld a [hld]
    ld d a
    inc de
    inc de
    jr SeqStoreWord

-- Reads the byte that the word at HL points to. Out: A = B = the byte. Clobbers C.
seqReadByte :: Asm ()
seqReadByte = do
    label SeqReadByte
    ld a [hli]
    ld c a
    ld a [hld]
    ld b a
    ld a [bc]
    ld b a
    ret

seqWaiting_skip :: Asm ()
seqWaiting_skip = do
    label SeqWaiting_skip
    pop hl
    jr SeqChannelDone

-- The note of this channel is still sounding: vibrato, and the fade of long wave notes. In: HL = CH_LENGTH.
seqWaiting :: Asm ()
seqWaiting = do
    label SeqWaiting
    -- bit 7 of the wave level: the note fades to half volume for its last 6 ticks
    ldh a [hSndChannel]
    cp a SND_CH_WAVE
    jr nz ".vibrato"
    ld a [wSndCh3 + CH_DUTY]
    bit 7 a
    jr z ".vibrato"
    ld a [hl]
    cp a 0x06
    jr nz ".vibrato"
    ld a NR32_HALF
    ldh [rNR32] a
    label ".vibrato"
    push hl
    ld a l
    add a 0x09                          -- CH_REST
    ld l a
    ld a [hl]
    and a a
    jr nz SeqWaiting_skip               -- a rest
    ld a l
    add a 0x04                          -- CH_FLAGS
    ld l a
    bit 7 [hl]                          -- an effect owns the channel
    jr nz SeqWaiting_skip
    pop hl
    call SeqVibrato

seqChannelDone :: Asm ()
seqChannelDone = do
    label SeqChannelDone
    dec l                               -- block + 0
    dec l
    jp SeqNextChannel

-- End of a pattern: takes the next word of the order list. In: HL = CH_READ_POS.
seqNextPattern :: Asm ()
seqNextPattern = do
    label SeqNextPattern
    dec l                               -- order-list position
    dec l
    dec l
    dec l
    call SeqInc2Word
    label ".patternLoad"
    ld a l
    add a 0x04                          -- CH_READ_POS
    ld e a
    ld d h
    call CopyWordAtPointer              -- CH_READ_POS = address of the next pattern; A = its high byte
    cp a (high SND_ORDER_STOP)
    jr z ".songEnd"
    cp a (high SND_ORDER_LOOP)
    jr z ".loop"
    inc l
    jp SeqFetch_atLength
    label ".loop"
    dec l                               -- the word after the marker is the new order-list position
    push hl
    call SeqInc2Word
    call SeqReadByte
    ld e a
    call SeqIncWord
    call SeqReadByte
    ld d a
    pop hl
    ld a e
    ld [hli] a
    ld a d
    ld [hld] a
    jr ".patternLoad"
    label ".songEnd"
    ld hl wSongPlaying
    ld [hl] 0x00
    ld a NR51_ALL
    ldh [rNR51] a
    call SilenceChannels
    ret

-- One tick of the music; does nothing when no song plays. Clobbers everything.
seqTick :: Asm ()
seqTick = do
    label SeqTick
    ld hl wSongPlaying
    ld a [hl]
    and a a
    ret z
    ld a 0x01
    ldh [hSndChannel] a
    ld hl wSndCh1

-- One channel. In: HL = its block.
seqChannel :: Asm ()
seqChannel = do
    label SeqChannel
    inc l                               -- high byte of the order-list position: 0 = the song does not use this channel
    ld a [hli]
    and a a
    jp z SeqChannelDone
    dec [hl]
    jp nz SeqWaiting

seqFetch_atLength :: Asm ()
seqFetch_atLength = do
    label SeqFetch_atLength
    inc l                               -- CH_READ_POS
    inc l

-- Reads pattern bytes up to the next note and plays it. In: HL = CH_READ_POS.
seqFetch :: Asm ()
seqFetch = do
    label SeqFetch
    call SeqReadByte
    cp a SND_END
    jp z SeqNextPattern
    cp a SND_SET
    jp z SeqParams
    and a 0xF0
    cp a SND_LEN
    jr nz ".note"
    ld a b
    and a 0x0F
    ld c a
    ld b 0x00
    push hl
    ld de wSongLengthTable              -- the song's length table
    ld a [de]
    ld l a
    inc de
    ld a [de]
    ld h a
    add hl bc
    ld a [hl]
    pop hl
    dec l                               -- CH_LENGTH_RELOAD
    ld [hli] a
    call SeqIncWord
    call SeqReadByte                    -- always a note
    label ".note"
    ld a b
    ld c a
    ld b 0x00
    call SeqIncWord
    ldh a [hSndChannel]
    cp a SND_CH_NOISE
    jp z ".noiseNote"
    push hl
    ld a l
    add a 0x05                          -- CH_FREQ
    ld l a
    ld e l
    ld d h
    inc l                               -- CH_REST
    inc l
    ld a c
    cp a REST                           -- rest
    jr z ".noteRest"
    ld [hl] 0x00
    ld hl NoteFrequencyTable
    add hl bc                           -- a note is its own byte offset in the table
    ld a [hli]
    ld [de] a
    inc e
    ld a [hl]
    ld [de] a
    pop hl
    jp ".noteOut"
    label ".noteRest"
    ld [hl] 0x01                        -- the frequency is left as it was
    pop hl
    jr ".noteOut"
    label ".noiseNote"
    push hl
    ld de (wSndCh4 + CH_ENVELOPE)
    ld hl NoiseTable
    add hl bc
    label ".noiseNoteCopy"
    ld a [hli]
    ld [de] a
    inc e
    ld a e
    cp a (low (wSndCh4 + CH_REST))
    jr nz ".noiseNoteCopy"
    ld c (low rNR41)
    ld hl (wSndCh4 + CH_READ_POS)
    jr ".outParams"                     -- from here the noise channel is written like a square channel
    label ".noteOut"
    push hl
    ldh a [hSndChannel]
    cp a 0x01
    jr z ".outCh1"
    cp a 0x02
    jr z ".outCh2"
    ld c (low rNR30)
    ld a [wSndCh3 + CH_FLAGS]           -- the wave restarts from its first sample, unless an effect owns the channel
    bit 7 a
    jr nz ".outWave"
    xor a a
    ldh [c] a
    ld a NRX4_TRIGGER
    ldh [c] a
    label ".outWave"
    inc c                               -- NR31
    inc l                               -- CH_DUTY
    inc l
    inc l
    inc l
    ld a [hli]                          -- wave output level, for NR32
    ld e a
    ld d 0x00                           -- NR31, length
    jr ".outWrite"
    label ".outCh2"
    ld c (low rNR21)
    jr ".outParams"
    label ".outCh1"
    ld c (low rNR10)
    ld a 0x00                           -- not used
    inc c
    label ".outParams"
    inc l                               -- CH_SKIP_ENVELOPE
    inc l
    inc l
    ld a [hld]
    and a a
    jr nz SeqOut_keepEnvelope
    ld a [hli]                          -- CH_ENVELOPE
    ld e a
    label ".outDuty"
    inc l
    ld a [hli]                          -- CH_DUTY
    ld d a
    label ".outWrite"
    push hl
    inc l                               -- CH_REST
    inc l
    ld a [hli]                          -- CH_REST
    and a a
    jr z ".outNotRest"
    ld e REST_ENVELOPE                  -- silent, DAC on
    label ".outNotRest"
    inc l                               -- CH_NOTE_TICKS
    inc l
    ld [hl] 0x00
    inc l                               -- CH_FLAGS
    ld a [hl]
    pop hl                              -- CH_FREQ
    bit 7 a                             -- an effect owns the channel: leave the registers alone
    jr nz ".outDone"
    ld a d                              -- NRx1
    ldh [c] a
    inc c
    ld a e                              -- NRx2
    ldh [c] a
    inc c
    ld a [hli]                          -- NRx3
    ldh [c] a
    inc c
    ld a [hl]                           -- NRx4
    or a NRX4_TRIGGER
    ldh [c] a
    ld a l                              -- CH_FLAGS
    or a 0x05                           -- from CH_FREQ + 1 ($xA) to CH_FLAGS ($xF)
    ld l a
    res 0 [hl]                          -- no reader of this bit is known
    label ".outDone"
    pop hl
    dec l                               -- CH_LENGTH_RELOAD
    ld a [hld]
    ld [hld] a                          -- CH_LENGTH
    dec l                               -- block + 0

-- In: HL = block of the channel just done.
seqNextChannel :: Asm ()
seqNextChannel = do
    label SeqNextChannel
    ld de hSndChannel
    ld a [de]
    cp a SND_CH_NOISE
    jr z ".tickEnd"
    inc a
    ld [de] a
    ld de 0x0010
    add hl de
    jp SeqChannel
    label ".tickEnd"
    ld hl (wSndCh1 + CH_NOTE_TICKS)     -- the vibrato advances one step
    inc [hl]
    ld hl (wSndCh2 + CH_NOTE_TICKS)
    inc [hl]
    ld hl (wSndCh3 + CH_NOTE_TICKS)
    inc [hl]
    ret

-- CH_SKIP_ENVELOPE is not 0: NRx2 gets whatever E holds. All square settings have 0 there; it only happens in
-- SONG_BONUS_WALK, when channel 2 runs into a pattern of the wave channel.
seqOut_keepEnvelope :: Asm ()
seqOut_keepEnvelope = do
    label SeqOut_keepEnvelope
    ld b 0x00
    inc l
    jr "SeqFetch.outDuty"

-- In: B = step, DE = table with two steps per byte. Out: E = the byte. Clobbers A, HL.
seqTableNibbleByte :: Asm ()
seqTableNibbleByte = do
    label SeqTableNibbleByte
    ld a b
    srl a
    ld l a
    ld h 0x00
    add hl de
    ld e [hl]
    ret

-- Vibrato of a held note: rewrites the frequency with a small signed offset from PitchModTable, one step per tick
-- since the note began, without restarting the sound. Off when the low nibble of CH_DUTY is 0; any other value gives
-- the same vibrato.
-- In: HL = CH_LENGTH. Keeps: HL. hSndEffect serves as a scratch byte.
seqVibrato :: Asm ()
seqVibrato = do
    label SeqVibrato
    push hl
    ld a l
    add a 0x06                          -- CH_DUTY
    ld l a
    ld a [hl]
    and a 0x0F
    jr z ".done"
    ldh [hSndEffect] a
    ldh a [hSndChannel]
    ld c (low rNR13)
    cp a 0x01
    jr z ".go"
    ld c (low rNR23)
    cp a 0x02
    jr z ".go"
    ld c (low rNR33)
    cp a 0x03                           -- the noise channel has no frequency
    jr z ".go"
    label ".done"
    pop hl
    ret
    label ".go"
    inc l                               -- CH_FREQ
    ld a [hli]
    ld e a
    ld a [hl]
    ld d a
    push de
    ld a l
    add a 0x04                          -- CH_NOTE_TICKS
    ld l a
    ld b [hl]
    ldh a [hSndEffect]
    cp a 0x01                           -- leftover: the result is not used
    jr ".table"
    label ".unreachable"
    cp a 0x03
    jr ".unreachableMinus1"
    label ".unreachableMinus1"
    ld hl (-1)                          -- offset -1: an older kind of vibrato, never reached
    jr ".write"
    label ".table"
    ld de PitchModTable
    call SeqTableNibbleByte
    -- even step: upper half of the byte, odd step: lower half
    bit 0 b
    jr nz ".nibble"
    swap e
    label ".nibble"
    ld a e
    and a 0x0F
    bit 3 a
    jr z ".positive"
    ld h 0xFF
    or a 0xF0
    jr ".offset"
    label ".positive"
    ld h 0x00
    label ".offset"
    ld l a
    label ".write"
    pop de
    add hl de
    ld a l
    ldh [c] a
    inc c
    ld a h
    ldh [c] a                           -- no restart bit: the note goes on
    jr ".done"
