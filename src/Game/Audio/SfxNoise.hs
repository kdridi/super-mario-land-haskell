{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Audio.SfxNoise where

import Game.Common

-- Names used only in this module
pattern NoiseExplode_Regs = Sym "NoiseExplode_Regs"
pattern NoiseBlink_Regs = Sym "NoiseBlink_Regs"
pattern NoiseBlink_Pitches = Sym "NoiseBlink_Pitches"
pattern NoiseEnemyFire_Regs = Sym "NoiseEnemyFire_Regs"

source :: Source
source = sourceFile "audio/sfx_noise"
    [ section "Noise Effects" ROMX
        [ noiseExplode_Regs
        , noiseExplode_Start
        , noiseRefused
        , noiseBlink_Regs
        , noiseBlink_Pitches
        , noiseBlink_Start
        , noiseBlink_Continue
        , noiseEnemyFire_Regs
        , noiseEnemyFire_Start
        , noiseBreak_Regs
        ]
    ]

-- SECTION "Noise Effects"

-- Effects of the noise channel. Handlers are entered with DE = wNoiseSfxRequest + FX_COUNTER; each preset (_Regs)
-- holds the bytes for NR41-NR44. NOISE_BREAK is in Game/Audio/SfxCommon.hs, its preset at the end of this file.

noiseExplode_Regs :: Asm ()
noiseExplode_Regs = do
    label NoiseExplode_Regs
    db [0x00, 0xF4, 0x57, 0x80]

-- NOISE_EXPLODE: 48 ticks. Never refused, and no other effect but NOISE_EXPLODE and NOISE_ENEMY_FIRE replaces it.
noiseExplode_Start :: Asm ()
noiseExplode_Start = do
    label NoiseExplode_Start
    ld a 0x30                           -- ticks
    ld hl NoiseExplode_Regs
    jp EffectStart

-- Out: Z = an explosion is running, the caller must drop its effect. Clobbers A.
noiseRefused :: Asm ()
noiseRefused = do
    label NoiseRefused
    ld a [wNoiseSfxPlaying]
    cp a NOISE_EXPLODE
    ret z                               -- both returns do the same: only Z matters
    ret

noiseBlink_Regs :: Asm ()
noiseBlink_Regs = do
    label NoiseBlink_Regs
    db [0x00, 0x2C, 0x1E, 0x80]

-- NR43 values of NOISE_BLINK, one every 6 ticks; 0 = end.
noiseBlink_Pitches :: Asm ()
noiseBlink_Pitches = do
    label NoiseBlink_Pitches
    db [0x1F, 0x2D, 0x2F, 0x3D, 0x3F, 0x00]

-- NOISE_BLINK: a noise that changes pitch every 6 ticks, along NoiseBlink_Pitches.
noiseBlink_Start :: Asm ()
noiseBlink_Start = do
    label NoiseBlink_Start
    call NoiseRefused
    ret z
    ld a 0x06                           -- ticks per pitch
    ld hl NoiseBlink_Regs
    jp EffectStart

noiseBlink_Continue :: Asm ()
noiseBlink_Continue = do
    label NoiseBlink_Continue
    call EffectTick
    and a a
    ret nz
    ld hl (wNoiseSfxRequest + FX_WORK)
    ld c [hl]                           -- position in the list
    inc [hl]
    ld b 0x00
    ld hl NoiseBlink_Pitches
    add hl bc
    ld a [hl]
    and a a
    jr z NoiseEnd
    ldh [rNR43] a
    ret

noiseEnemyFire_Regs :: Asm ()
noiseEnemyFire_Regs = do
    label NoiseEnemyFire_Regs
    db [0x00, 0x6D, 0x54, 0x80]

-- NOISE_ENEMY_FIRE, an enemy shoots: 22 ticks. Unlike the others it also replaces an explosion.
noiseEnemyFire_Start :: Asm ()
noiseEnemyFire_Start = do
    label NoiseEnemyFire_Start
    ld a 0x16                           -- ticks
    ld hl NoiseEnemyFire_Regs
    jp EffectStart

noiseBreak_Regs :: Asm ()
noiseBreak_Regs = do
    label NoiseBreak_Regs
    db [0x00, 0xF2, 0x55, 0x80]
