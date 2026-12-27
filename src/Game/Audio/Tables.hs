{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Audio.Tables where

import Game.Common

-- Names used only in this module
pattern WaveRampUnused = Sym "WaveRampUnused"

source :: Source
source = sourceFile "audio/tables"
    [ section "Audio Tables" ROMX
        [ pitchModTable
        , noteFrequencyTable
        , noiseTable
        , waveTriangle
        , waveRampUnused
        , waveRounded
        , waveSfx
        ]
    ]

-- SECTION "Audio Tables"

-- Tables of the music driver: vibrato, note frequencies, drums and waves.

-- Vibrato: offsets added to the frequency, one signed nibble per tick since the start of the note, high nibble first.
-- It starts after 12 ticks and settles into a wave of 10 ticks. The 110 steps have no end marker.
pitchModTable :: Asm ()
pitchModTable = do
    label PitchModTable
    db [0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x10, 0x00, 0x0F, 0x00, 0x00, 0x11, 0x00, 0x0F, 0xF0]
    db [0x01, 0x12, 0x10, 0xFF, 0xEF, 0x01, 0x12, 0x10, 0xFF, 0xEF]
    db [0x01, 0x12, 0x10, 0xFF, 0xEF, 0x01, 0x12, 0x10, 0xFF, 0xEF]
    db [0x01, 0x12, 0x10, 0xFF, 0xEF, 0x01, 0x12, 0x10, 0xFF, 0xEF]
    db [0x01, 0x12, 0x10, 0xFF, 0xEF, 0x01, 0x12, 0x10, 0xFF, 0xEF]

-- Frequency words (NRx3, NRx4), indexed by the note value.
noteFrequencyTable :: Asm ()
noteFrequencyTable = do
    label NoteFrequencyTable
    db [0x00, 0x0F]                     -- not a note
    db [0x2C, 0x00]                     -- C_2
    db [0x9C, 0x00]                     -- Cs2
    db [0x06, 0x01]                     -- D_2
    db [0x6B, 0x01]                     -- Ds2
    db [0xC9, 0x01]                     -- E_2
    db [0x23, 0x02]                     -- F_2
    db [0x77, 0x02]                     -- Fs2
    db [0xC6, 0x02]                     -- G_2
    db [0x12, 0x03]                     -- Gs2
    db [0x56, 0x03]                     -- A_2
    db [0x9B, 0x03]                     -- As2
    db [0xDA, 0x03]                     -- B_2
    db [0x16, 0x04]                     -- C_3
    db [0x4E, 0x04]                     -- Cs3
    db [0x83, 0x04]                     -- D_3
    db [0xB5, 0x04]                     -- Ds3
    db [0xE5, 0x04]                     -- E_3
    db [0x11, 0x05]                     -- F_3
    db [0x3B, 0x05]                     -- Fs3
    db [0x63, 0x05]                     -- G_3
    db [0x89, 0x05]                     -- Gs3
    db [0xAC, 0x05]                     -- A_3
    db [0xCE, 0x05]                     -- As3
    db [0xED, 0x05]                     -- B_3
    db [0x0A, 0x06]                     -- C_4
    db [0x27, 0x06]                     -- Cs4
    db [0x42, 0x06]                     -- D_4
    db [0x5B, 0x06]                     -- Ds4
    db [0x72, 0x06]                     -- E_4
    db [0x89, 0x06]                     -- F_4
    db [0x9E, 0x06]                     -- Fs4
    db [0xB2, 0x06]                     -- G_4
    db [0xC4, 0x06]                     -- Gs4
    db [0xD6, 0x06]                     -- A_4
    db [0xE7, 0x06]                     -- As4
    db [0xF7, 0x06]                     -- B_4
    db [0x06, 0x07]                     -- C_5
    db [0x14, 0x07]                     -- Cs5
    db [0x21, 0x07]                     -- D_5
    db [0x2D, 0x07]                     -- Ds5
    db [0x39, 0x07]                     -- E_5
    db [0x44, 0x07]                     -- F_5
    db [0x4F, 0x07]                     -- Fs5
    db [0x59, 0x07]                     -- G_5
    db [0x62, 0x07]                     -- Gs5
    db [0x6B, 0x07]                     -- A_5
    db [0x73, 0x07]                     -- As5
    db [0x7B, 0x07]                     -- B_5
    db [0x83, 0x07]                     -- C_6
    db [0x8A, 0x07]                     -- Cs6
    db [0x90, 0x07]                     -- D_6
    db [0x97, 0x07]                     -- Ds6
    db [0x9D, 0x07]                     -- E_6
    db [0xA2, 0x07]                     -- F_6
    db [0xA7, 0x07]                     -- Fs6
    db [0xAC, 0x07]                     -- G_6
    db [0xB1, 0x07]                     -- Gs6
    db [0xB6, 0x07]                     -- A_6
    db [0xBA, 0x07]                     -- As6
    db [0xBE, 0x07]                     -- B_6
    db [0xC1, 0x07]                     -- C_7
    db [0xC4, 0x07]                     -- Cs7
    db [0xC8, 0x07]                     -- D_7
    db [0xCB, 0x07]                     -- Ds7
    db [0xCE, 0x07]                     -- E_7
    db [0xD1, 0x07]                     -- F_7
    db [0xD4, 0x07]                     -- Fs7
    db [0xD6, 0x07]                     -- G_7
    db [0xD9, 0x07]                     -- Gs7
    db [0xDB, 0x07]                     -- A_7
    db [0xDD, 0x07]                     -- As7
    db [0xDF, 0x07]                     -- B_7

-- Drums of the noise channel, indexed by DRUM_*: NR42, 0, NR41, NR43, NR44.
noiseTable :: Asm ()
noiseTable = do
    label NoiseTable
    db [0x00]                           -- not a drum
    db [0x00, 0x00, 0x00, 0x00, 0xC0]   -- DRUM_0: silent
    db [0xA1, 0x00, 0x3A, 0x00, 0xC0]   -- DRUM_1
    db [0xB1, 0x00, 0x29, 0x01, 0xC0]   -- DRUM_2
    db [0x81, 0x00, 0x29, 0x04, 0xC0]   -- DRUM_3

-- Wave tables: 32 samples of 4 bits.
waveTriangle :: Asm ()
waveTriangle = do
    label WaveTriangle
    db [0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF, 0xFE, 0xDC, 0xBA, 0x98, 0x76, 0x54, 0x32, 0x10]

-- Not used by any song.
waveRampUnused :: Asm ()
waveRampUnused = do
    label WaveRampUnused
    db [0x01, 0x12, 0x23, 0x34, 0x45, 0x56, 0x67, 0x78, 0x89, 0x9A, 0xAB, 0xBC, 0xCD, 0xDD, 0xEE, 0xFF]

waveRounded :: Asm ()
waveRounded = do
    label WaveRounded
    db [0x01, 0x23, 0x56, 0x78, 0x99, 0x98, 0x76, 0x67, 0x9A, 0xDF, 0xFE, 0xC9, 0x85, 0x42, 0x11, 0x00]

-- Wave of WAVE_SFX_HIT.
waveSfx :: Asm ()
waveSfx = do
    label WaveSfx
    db [0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCC, 0xCD, 0x00, 0x0C, 0xB0, 0xBB, 0x00, 0xFB, 0xBB, 0xBB]
