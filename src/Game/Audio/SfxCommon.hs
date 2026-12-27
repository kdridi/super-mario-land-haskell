{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Audio.SfxCommon where

import Game.Common

-- Names used only in this module
pattern NoiseBreak_Start = Sym "NoiseBreak_Start"
pattern NoiseOneShot_Continue = Sym "NoiseOneShot_Continue"

source :: Source
source = sourceFile "audio/sfx_common"
    [ section "Effect Tables" ROMX
        [ sfxStartTable
        , sfxContinueTable
        , noiseStartTable
        , noiseContinueTable
        ]
    , section "Noise Break Start" ROMX
        [ noiseBreak_Start
        , noiseOneShot_Continue
        , noiseEnd
        , effectStart
        , effectStart_Ch1
        , effectStart_Ch2
        , effectStart_Ch3
        , effectTableWord
        , tableWord
        , effectTick
        , loadWaveRam
        ]
    ]

-- SECTION "Effect Tables"

-- Handlers of the sound effects, indexed by effect number - 1 (SFX_*, NOISE_*). A start handler runs when the effect
-- is requested, a continue handler at each following tick while the effect is running. All of them are entered with DE
-- = the counter of their effect block (wSfxRequest or wNoiseSfxRequest, + FX_COUNTER).

sfxStartTable :: Asm ()
sfxStartTable = do
    label SfxStartTable
    dw [SfxJump_Start]                  -- SFX_JUMP
    dw [SfxFire_Start]                  -- SFX_FIRE
    dw [SfxStomp_Start]                 -- SFX_STOMP
    dw [SfxPowerUp_Start]               -- SFX_POWER_UP
    dw [SfxCoin_Start]                  -- SFX_COIN
    dw [SfxPowerDown_Start]             -- SFX_POWER_DOWN
    dw [SfxBump_Start]                  -- SFX_BUMP
    dw [SfxExtraLife_Start]             -- SFX_EXTRA_LIFE
    dw [SfxLaunch_Start]                -- SFX_LAUNCH
    dw [SfxTally_Start]                 -- SFX_TALLY
    dw [SfxItemOut_Start]               -- SFX_ITEM_OUT

sfxContinueTable :: Asm ()
sfxContinueTable = do
    label SfxContinueTable
    dw [SfxJump_Continue]               -- SFX_JUMP
    dw [SfxOneShot_Continue]            -- SFX_FIRE
    dw [SfxStomp_Continue]              -- SFX_STOMP
    dw [SfxRise_Continue]               -- SFX_POWER_UP
    dw [SfxCoin_Continue]               -- SFX_COIN
    dw [SfxPowerDown_Continue]          -- SFX_POWER_DOWN
    dw [SfxOneShot_Continue]            -- SFX_BUMP
    dw [SfxExtraLife_Continue]          -- SFX_EXTRA_LIFE
    dw [SfxOneShot_Continue]            -- SFX_LAUNCH
    dw [SfxOneShot_Continue]            -- SFX_TALLY
    dw [SfxRise_Continue]               -- SFX_ITEM_OUT

noiseStartTable :: Asm ()
noiseStartTable = do
    label NoiseStartTable
    dw [NoiseExplode_Start]             -- NOISE_EXPLODE
    dw [NoiseBreak_Start]               -- NOISE_BREAK
    dw [NoiseBlink_Start]               -- NOISE_BLINK
    dw [NoiseEnemyFire_Start]           -- NOISE_ENEMY_FIRE

noiseContinueTable :: Asm ()
noiseContinueTable = do
    label NoiseContinueTable
    dw [NoiseOneShot_Continue]          -- NOISE_EXPLODE
    dw [NoiseOneShot_Continue]          -- NOISE_BREAK
    dw [NoiseBlink_Continue]            -- NOISE_BLINK
    dw [NoiseOneShot_Continue]          -- NOISE_ENEMY_FIRE

-- SECTION "Noise Break Start"

-- Helpers shared by the effects. Each effect channel has a block in RAM: the request written by the game, the number
-- of the running effect (FX_PLAYING, 0 = none), a tick counter with its limit (FX_COUNTER, FX_LIMIT) and work bytes
-- that belong to the effect (FX_WORK).

-- NOISE_BREAK, a broken block: 21 ticks of falling noise.
noiseBreak_Start :: Asm ()
noiseBreak_Start = do
    label NoiseBreak_Start
    call NoiseRefused                   -- an explosion is running
    ret z
    ld a 0x15                           -- ticks
    ld hl NoiseBreak_Regs
    jp EffectStart

-- Continue handler of the noise effects that are a single sound: waits for the end of their life.
noiseOneShot_Continue :: Asm ()
noiseOneShot_Continue = do
    label NoiseOneShot_Continue
    call EffectTick
    and a a
    ret nz

-- Silences the noise channel and gives it back to the music.
noiseEnd :: Asm ()
noiseEnd = do
    label NoiseEnd
    xor a a
    ld [wNoiseSfxPlaying] a
    ld a 0x08                           -- volume 0 with the DAC still on: no click
    ldh [rNR42] a
    ld a 0x80                           -- restart, so that the new volume takes effect
    ldh [rNR44] a
    ld hl (wSndCh4 + CH_FLAGS)          -- back to the music
    res 7 [hl]
    ret

-- Starts the effect hSndEffect: initialises its block and writes its register preset to the channel of that block.
-- In: A = life or step length in ticks (FX_LIMIT), HL = register preset, DE = effect block + FX_COUNTER.
-- Keeps: BC. Only the first two bytes of FX_WORK are cleared.
effectStart :: Asm ()
effectStart = do
    label EffectStart
    push af
    dec e                               -- FX_PLAYING
    ldh a [hSndEffect]
    ld [de] a
    inc e
    pop af
    inc e
    ld [de] a                           -- FX_LIMIT
    dec e
    xor a a
    ld [de] a                           -- FX_COUNTER
    inc e
    inc e
    ld [de] a                           -- FX_WORK
    inc e
    ld [de] a                           -- FX_WORK + 1
    ld a e                              -- the low byte of DE tells which block, and so which channel
    cp a ((low wSfxRequest) + FX_WORK + 1)
    jr z EffectStart_Ch1
    cp a ((low wWaveSfxRequest) + FX_WORK + 1)
    jr z EffectStart_Ch3
    cp a ((low wNoiseSfxRequest) + FX_WORK + 1)
    jr z "EffectStart_Ch3.ch4"
    ret

-- Write a register preset to a channel: NR10-NR14, NR21-NR24, NR30-NR34 or (.ch4) NR41-NR44. The last byte goes to
-- NRx4, whose bit 7 starts the sound.
-- In: HL = preset. Keeps: BC, DE.
effectStart_Ch1 :: Asm ()
effectStart_Ch1 = do
    label EffectStart_Ch1
    push bc
    ld c (low rNR10)
    ld b 0x05
    jr "EffectStart_Ch3.copy"

effectStart_Ch2 :: Asm ()
effectStart_Ch2 = do
    label EffectStart_Ch2
    push bc
    ld c (low rNR21)
    ld b 0x04
    jr "EffectStart_Ch3.copy"

effectStart_Ch3 :: Asm ()
effectStart_Ch3 = do
    label EffectStart_Ch3
    push bc
    ld c (low rNR30)
    ld b 0x05
    jr ".copy"
    label ".ch4"
    push bc
    ld c (low rNR41)
    ld b 0x04
    label ".copy"
    ld a [hli]
    ldh [c] a
    inc c
    dec b
    jr nz ".copy"
    pop bc
    ret

-- Looks up the start handler of an effect and records its number in hSndEffect.
-- In: A = effect number, HL = table of handlers, DE = effect block. Out: HL = handler, DE = block + FX_COUNTER.
effectTableWord :: Asm ()
effectTableWord = do
    label EffectTableWord
    inc e
    ldh [hSndEffect] a

-- In: A = index counted from 1, HL = table of words. Out: HL = the word, E + 1. Clobbers A, BC.
tableWord :: Asm ()
tableWord = do
    label TableWord
    -- TableWord: in A = index from 1, HL = table of words. out: HL = A = word; E + 1. Clobbers BC
    inc e
    dec a
    sla a
    ld c a
    ld b 0x00
    add hl bc
    ld c [hl]
    inc hl
    ld b [hl]
    ld l c
    ld h b
    ld a h
    ret

-- Counts one tick of an effect.
-- In: DE = effect block + FX_COUNTER. Out: A = 0 and Z when the counter reached FX_LIMIT and wrapped, else A =
-- counter. Keeps: BC, DE.
effectTick :: Asm ()
effectTick = do
    label EffectTick
    push de
    ld l e
    ld h d
    inc [hl]
    ld a [hli]
    cp a [hl]
    jr nz ".done"
    dec l
    xor a a
    ld [hl] a
    label ".done"
    pop de
    ret

-- Copies the 16 bytes at HL to the wave RAM. Keeps: BC, DE. The wave channel must be off (NR30 = 0).
loadWaveRam :: Asm ()
loadWaveRam = do
    label LoadWaveRam
    push bc
    ld c (low rWAVE)
    label ".loop"
    ld a [hli]
    ldh [c] a
    inc c
    ld a c
    cp a ((low rWAVE) + 16)
    jr nz ".loop"
    pop bc
    ret
