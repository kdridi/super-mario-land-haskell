{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Audio.SfxSquare where

import Game.Common

-- Names used only in this module
pattern SfxTally_Regs = Sym "SfxTally_Regs"
pattern SfxLaunch_Regs = Sym "SfxLaunch_Regs"
pattern SfxJump_Regs = Sym "SfxJump_Regs"
pattern SfxFire_Regs = Sym "SfxFire_Regs"
pattern SfxRefused_ByMajor = Sym "SfxRefused_ByMajor"
pattern SfxRefused_ByStomp = Sym "SfxRefused_ByStomp"
pattern SfxRefused_ByCoin = Sym "SfxRefused_ByCoin"
pattern SfxRefused_TestMajor = Sym "SfxRefused_TestMajor"
pattern SfxEnd = Sym "SfxEnd"
pattern SfxCoin_Note1 = Sym "SfxCoin_Note1"
pattern SfxCoin_Note2 = Sym "SfxCoin_Note2"
pattern SfxStomp_Note1 = Sym "SfxStomp_Note1"
pattern SfxStomp_Note2 = Sym "SfxStomp_Note2"
pattern SfxItemOut_Regs = Sym "SfxItemOut_Regs"
pattern SfxPowerUp_Regs = Sym "SfxPowerUp_Regs"
pattern SfxBump_Regs = Sym "SfxBump_Regs"
pattern SfxPowerDown_Regs = Sym "SfxPowerDown_Regs"
pattern SfxPowerDown_Volumes = Sym "SfxPowerDown_Volumes"
pattern SfxExtraLife_Note1 = Sym "SfxExtraLife_Note1"
pattern SfxExtraLife_Note2 = Sym "SfxExtraLife_Note2"
pattern SfxExtraLife_Note3 = Sym "SfxExtraLife_Note3"
pattern SfxExtraLife_Note4 = Sym "SfxExtraLife_Note4"
pattern SfxExtraLife_Note5 = Sym "SfxExtraLife_Note5"
pattern SfxExtraLife_Note6 = Sym "SfxExtraLife_Note6"

source :: Source
source = sourceFile "audio/sfx_square"
    [ section "Square Effects" ROMX
        [ sfxTally_Regs
        , sfxTally_Start
        , sfxLaunch_Regs
        , sfxLaunch_Start
        , sfxJump_Regs
        , sfxFire_Regs
        , sfxRefused_ByMajor
        , sfxRefused_ByStomp
        , sfxRefused_ByCoin
        , sfxRefused_TestMajor
        , sfxJump_Start
        , sfxJump_Continue
        , sfxFire_Start
        , sfxOneShot_Continue
        , sfxEnd
        , sfxCoin_Note1
        , sfxCoin_Start
        , sfxCoin_Continue
        , sfxStomp_Note1
        , sfxStomp_Start
        , sfxStomp_Continue
        , sfxItemOut_Regs
        , sfxItemOut_Start
        , sfxPowerUp_Regs
        , sfxPowerUp_Start
        , sfxRise_Continue
        , sfxBump_Regs
        , sfxBump_Start
        , sfxPowerDown_Regs
        , sfxPowerDown_Volumes
        , sfxPowerDown_Start
        , sfxPowerDown_Continue
        , sfxExtraLife_Start
        , sfxExtraLife_Note1
        , sfxExtraLife_Continue
        ]
    ]

-- SECTION "Square Effects"

-- Effects of square channel 1. Handlers are entered with DE = wSfxRequest + FX_COUNTER; each register preset (_Regs,
-- _Note) holds the bytes for NR10-NR14. A start handler that finds a more important effect running returns at once,
-- and its request is lost.

sfxTally_Regs :: Asm ()
sfxTally_Regs = do
    label SfxTally_Regs
    db [0x00, 0xB0, 0x53, 0x80, 0xC7]

-- SFX_TALLY, a unit of time is paid out: a 3-tick beep. Never refused.
sfxTally_Start :: Asm ()
sfxTally_Start = do
    label SfxTally_Start
    ld a 0x03                           -- ticks
    ld hl SfxTally_Regs
    jp EffectStart

sfxLaunch_Regs :: Asm ()
sfxLaunch_Regs = do
    label SfxLaunch_Regs
    db [0x3C, 0x80, 0xA0, 0x50, 0x84]

-- SFX_LAUNCH, an enemy launches something (Gira launcher, Roketon): 14 ticks.
sfxLaunch_Start :: Asm ()
sfxLaunch_Start = do
    label SfxLaunch_Start
    call SfxRefused_ByCoin
    ret z
    ld a 0x0E                           -- ticks
    ld hl SfxLaunch_Regs
    jp EffectStart

sfxJump_Regs :: Asm ()
sfxJump_Regs = do
    label SfxJump_Regs
    db [0x00, 0x80, 0xD2, 0x0A, 0x86]

sfxFire_Regs :: Asm ()
sfxFire_Regs = do
    label SfxFire_Regs
    db [0x3D, 0x80, 0xA3, 0x09, 0x87]

-- Tests which effects may not be interrupted. The major ones (power up, power down, extra life, item out) are
-- protected in all three tests.
-- Out: Z = such an effect is running, the caller must drop its own. Clobbers A.
--   SfxRefused_ByMajor  the major effects only
--   SfxRefused_ByCoin   and the coin
--   SfxRefused_ByStomp  and the stomp
sfxRefused_ByMajor :: Asm ()
sfxRefused_ByMajor = do
    label SfxRefused_ByMajor
    ld a [wSfxPlaying]
    jr SfxRefused_TestMajor

sfxRefused_ByStomp :: Asm ()
sfxRefused_ByStomp = do
    label SfxRefused_ByStomp
    ld a [wSfxPlaying]
    cp a SFX_STOMP
    ret z

sfxRefused_ByCoin :: Asm ()
sfxRefused_ByCoin = do
    label SfxRefused_ByCoin
    ld a [wSfxPlaying]
    cp a SFX_COIN
    ret z

sfxRefused_TestMajor :: Asm ()
sfxRefused_TestMajor = do
    label SfxRefused_TestMajor
    cp a SFX_POWER_UP
    ret z
    cp a SFX_POWER_DOWN
    ret z
    cp a SFX_EXTRA_LIFE
    ret z
    cp a SFX_ITEM_OUT
    ret z
    ret

-- SFX_JUMP: 16 ticks. The pitch word in FX_WORK rises by $0F at each tick, without restarting the sound.
sfxJump_Start :: Asm ()
sfxJump_Start = do
    label SfxJump_Start
    call SfxRefused_ByStomp
    ret z
    ld a 0x10                           -- ticks
    ld hl SfxJump_Regs
    call EffectStart
    ld hl (wSfxRequest + FX_WORK)       -- pitch word
    ld [hl] 0x0A                        -- $860A: frequency $60A, bit 15 = NR14 restart bit
    inc l
    ld [hl] 0x86
    ret

sfxJump_Continue :: Asm ()
sfxJump_Continue = do
    label SfxJump_Continue
    call EffectTick
    and a a
    jp z SfxEnd
    ld hl (wSfxRequest + FX_WORK)
    ld e [hl]
    inc l
    ld d [hl]
    push hl                             -- back at the high byte below
    ld hl 0x000F
    add hl de
    ld c (low rNR13)
    ld a l
    ldh [c] a
    ld b a
    inc c
    ld a h
    and a 0x3F                          -- without the restart bit
    ldh [c] a
    pop hl
    ld [hld] a
    ld [hl] b
    ret

-- SFX_FIRE: 3 ticks.
sfxFire_Start :: Asm ()
sfxFire_Start = do
    label SfxFire_Start
    call SfxRefused_ByStomp
    ret z
    ld a 0x03                           -- ticks
    ld hl SfxFire_Regs
    jp EffectStart

-- Continue handler of the effects that are a single sound: waits for the end of their life.
sfxOneShot_Continue :: Asm ()
sfxOneShot_Continue = do
    label SfxOneShot_Continue
    call EffectTick
    and a a
    ret nz

-- Silences channel 1 and gives it back to the music.
sfxEnd :: Asm ()
sfxEnd = do
    label SfxEnd
    xor a a
    ld [wSfxPlaying] a
    ldh [rNR10] a                       -- sweep off
    ld a 0x08                           -- volume 0 with the DAC still on: no click
    ldh [rNR12] a
    ld a 0x80                           -- restart, so that the new volume takes effect
    ldh [rNR14] a
    ld hl (wSndCh1 + CH_FLAGS)          -- back to the music
    res 7 [hl]
    ret

sfxCoin_Note1 :: Asm ()
sfxCoin_Note1 = do
    label SfxCoin_Note1
    db [0x00, 0x80, 0xE2, 0x06, 0x87]
    label SfxCoin_Note2
    db [0x00, 0x80, 0xE2, 0x83, 0x87]

-- SFX_COIN: a short note, then a longer one from tick 4 to tick 24. It counts in FX_WORK and ignores FX_LIMIT, so A is
-- not set for EffectStart.
sfxCoin_Start :: Asm ()
sfxCoin_Start = do
    label SfxCoin_Start
    call SfxRefused_ByMajor
    ret z
    ld hl SfxCoin_Note1
    jp EffectStart

sfxCoin_Continue :: Asm ()
sfxCoin_Continue = do
    label SfxCoin_Continue
    ld hl (wSfxRequest + FX_WORK)       -- tick counter of this effect
    inc [hl]
    ld a [hl]
    cp a 4
    jr z ".secondNote"
    cp a 24
    jp z SfxEnd
    ret
    label ".secondNote"
    ld hl SfxCoin_Note2
    call EffectStart_Ch1
    ret

sfxStomp_Note1 :: Asm ()
sfxStomp_Note1 = do
    label SfxStomp_Note1
    db [0x57, 0x96, 0x8C, 0x30, 0xC7]
    label SfxStomp_Note2
    db [0x57, 0x96, 0x8C, 0x35, 0xC7]

-- SFX_STOMP: two notes of 8 ticks.
sfxStomp_Start :: Asm ()
sfxStomp_Start = do
    label SfxStomp_Start
    call SfxRefused_ByCoin
    ret z
    ld a 0x08                           -- ticks per note
    ld hl SfxStomp_Note1
    jp EffectStart

sfxStomp_Continue :: Asm ()
sfxStomp_Continue = do
    label SfxStomp_Continue
    call EffectTick
    and a a
    ret nz
    ld hl (wSfxRequest + FX_WORK)
    ld a [hl]
    inc [hl]
    cp a 0x00
    jr z ".secondNote"
    cp a 0x01
    jp z SfxEnd
    ret                                 -- never reached
    label ".secondNote"
    ld hl SfxStomp_Note2
    jp EffectStart_Ch1

sfxItemOut_Regs :: Asm ()
sfxItemOut_Regs = do
    label SfxItemOut_Regs
    db [0x54, 0x00, 0x9A, 0x20, 0x87]

-- SFX_ITEM_OUT: a rising series of short notes, from pitch $60; shares SfxRise_Continue with SFX_POWER_UP. The pitch
-- is kept in FX_WORK + 2.
sfxItemOut_Start :: Asm ()
sfxItemOut_Start = do
    label SfxItemOut_Start
    ld a 0x60
    ld [wSfxRequest + FX_WORK + 2] a
    ld a 0x05                           -- ticks per note
    ld hl SfxItemOut_Regs
    jp EffectStart

sfxPowerUp_Regs :: Asm ()
sfxPowerUp_Regs = do
    label SfxPowerUp_Regs
    db [0x27, 0x80, 0x8A, 0x10, 0x86]

-- SFX_POWER_UP: a rising series of 13 short notes, from pitch $10.
sfxPowerUp_Start :: Asm ()
sfxPowerUp_Start = do
    label SfxPowerUp_Start
    ld a 0x10
    ld [wSfxRequest + FX_WORK + 2] a
    ld a 0x05                           -- ticks per note
    ld hl SfxPowerUp_Regs
    jp EffectStart

-- Every 5 ticks, plays the next note, $10 higher; the effect ends at pitch $E0.
sfxRise_Continue :: Asm ()
sfxRise_Continue = do
    label SfxRise_Continue
    call EffectTick
    and a a
    ret nz
    ld hl (wSfxRequest + FX_WORK + 2)
    ld a 0x10
    add a [hl]
    ld [hl] a
    cp a 0xE0
    jp z SfxEnd
    ld c (low rNR13)
    ldh [c] a
    inc c
    ld a 0x86                           -- NR14: restart, frequency high bits 6
    ldh [c] a
    ret

sfxBump_Regs :: Asm ()
sfxBump_Regs = do
    label SfxBump_Regs
    db [0x2C, 0x80, 0xD3, 0x40, 0x84]

-- SFX_BUMP: 8 ticks.
sfxBump_Start :: Asm ()
sfxBump_Start = do
    label SfxBump_Start
    call SfxRefused_ByCoin
    ret z
    ld a 0x08                           -- ticks
    ld hl SfxBump_Regs
    jp EffectStart

sfxPowerDown_Regs :: Asm ()
sfxPowerDown_Regs = do
    label SfxPowerDown_Regs
    db [0x3A, 0x80, 0xE3, 0x20, 0x86]

-- NR12 values of SFX_POWER_DOWN, one every 6 ticks; 0 = end.
sfxPowerDown_Volumes :: Asm ()
sfxPowerDown_Volumes = do
    label SfxPowerDown_Volumes
    db [0xF3, 0xB3, 0xA3, 0x93, 0x83, 0x73, 0x63, 0x53, 0x43, 0x33, 0x23, 0x23, 0x13, 0x00]

-- SFX_POWER_DOWN: the same sound restarted every 6 ticks, each time softer (SfxPowerDown_Volumes).
sfxPowerDown_Start :: Asm ()
sfxPowerDown_Start = do
    label SfxPowerDown_Start
    ld a [wSfxPlaying]
    cp a SFX_EXTRA_LIFE
    ret z                               -- only the extra life is more important
    ld a 0x06                           -- ticks per volume
    ld hl SfxPowerDown_Regs
    jp EffectStart

sfxPowerDown_Continue :: Asm ()
sfxPowerDown_Continue = do
    label SfxPowerDown_Continue
    call EffectTick
    and a a
    ret nz
    ld hl (wSfxRequest + FX_WORK)
    ld c [hl]                           -- position in the list
    inc [hl]
    ld b 0x00
    ld hl SfxPowerDown_Volumes
    add hl bc
    ld a [hl]
    and a a
    jp z SfxEnd
    ld c (low rNR12)
    ldh [c] a                           -- NR12
    inc c
    inc c
    ld a 0x87                           -- NR14: restart, frequency high bits 7
    ldh [c] a
    ret

-- SFX_EXTRA_LIFE: a tune of six notes, 6 ticks each. Never refused.
sfxExtraLife_Start :: Asm ()
sfxExtraLife_Start = do
    label SfxExtraLife_Start
    ld a 0x06                           -- ticks per note
    ld hl SfxExtraLife_Note1
    jp EffectStart

sfxExtraLife_Note1 :: Asm ()
sfxExtraLife_Note1 = do
    label SfxExtraLife_Note1
    db [0x00, 0x30, 0xF0, 0xA7, 0xC7]
    label SfxExtraLife_Note2
    db [0x00, 0x30, 0xF0, 0xB1, 0xC7]
    label SfxExtraLife_Note3
    db [0x00, 0x30, 0xF0, 0xBA, 0xC7]
    label SfxExtraLife_Note4
    db [0x00, 0x30, 0xF0, 0xC4, 0xC7]
    label SfxExtraLife_Note5
    db [0x00, 0x30, 0xF0, 0xD4, 0xC7]
    label SfxExtraLife_Note6
    db [0x00, 0x30, 0xF0, 0xCB, 0xC7]

sfxExtraLife_Continue :: Asm ()
sfxExtraLife_Continue = do
    label SfxExtraLife_Continue
    call EffectTick
    and a a
    ret nz
    ld a [wSfxRequest + FX_WORK]
    inc a                               -- notes played so far, 1-6
    ld [wSfxRequest + FX_WORK] a
    cp a 0x01
    jr z ".note2"
    cp a 0x02
    jr z ".note3"
    cp a 0x03
    jr z ".note4"
    cp a 0x04
    jr z ".note5"
    cp a 0x05
    jr z ".note6"
    jp SfxEnd
    label ".note2"
    ld hl SfxExtraLife_Note2
    jr ".send"
    label ".note3"
    ld hl SfxExtraLife_Note3
    jr ".send"
    label ".note4"
    ld hl SfxExtraLife_Note4
    jr ".send"
    label ".note5"
    ld hl SfxExtraLife_Note5
    jr ".send"
    label ".note6"
    ld hl SfxExtraLife_Note6
    label ".send"
    jp EffectStart_Ch1
