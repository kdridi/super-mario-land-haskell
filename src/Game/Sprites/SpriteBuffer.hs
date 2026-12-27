{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Sprites.SpriteBuffer where

import Game.Common

source :: Source
source = sourceFile "sprites/sprite_buffer"
    [ section "Shift Sprites" ROM0
        [ shiftSprites
        ]
    , section "Clear Sprites" ROM0
        [ clearSprites
        , starTimerTick
        ]
    ]

-- SECTION "Shift Sprites"

-- Follow the scroll: move OAM entries 12-19 (the score popups) B pixels to the left. They have no record or object
-- that would do it for them.
-- In: B = pixels. Clobbers A, C, DE, HL.
shiftSprites :: Asm ()
shiftSprites = do
    label ShiftSprites
    ld hl (wOAMBuffer + 4 * 12 + 1)     -- X byte
    ld de 0x0004
    ld c 0x08
    label ".loop"
    ld a [hl]
    sub a b
    ld [hl] a
    add hl de
    dec c
    jr nz ".loop"
    ret

-- SECTION "Clear Sprites"

-- Remove the shots, the carried and popup sprites (OAM entries 0-2 and 7-19) and hide wRecord1-4. The player
-- (entries 3-6) and the objects (20-39) stay. Clobbers A only.
clearSprites :: Asm ()
clearSprites = do
    label ClearSprites
    push hl
    push bc
    push de
    ld hl (wOAMBuffer + 4 * 7)
    ld b 0x34                           -- 13 entries
    xor a a
    label ".upper"
    ld [hli] a
    dec b
    jr nz ".upper"
    ld hl wOAMBuffer
    ld b 0x0B                           -- entries 0-2, except the flags of the last one
    label ".shots"
    ld [hli] a
    dec b
    jr nz ".shots"
    ldh [hShotFlags] a
    ldh [hShotFlags + 1] a
    ldh [hShotFlags + 2] a
    ld hl wRecord1
    ld de 0x0010
    ld b 0x04
    ld a REC_HIDDEN
    label ".records"
    ld [hl] a
    add hl de
    dec b
    jr nz ".records"
    pop de
    pop bc
    pop hl
    ret

-- Star: count wStarTimer down, one step every 4 frames, and make the player blink. The star ends with its song, or
-- with the count if that comes first; then the song of the level starts again. Clobbers everything.
starTimerTick :: Asm ()
starTimerTick = do
    label StarTimerTick
    ldh a [hFrameCounter]
    and a 0x03
    ret nz
    ld a [wStarTimer]
    and a a
    ret z
    cp a 0x01
    jr z ".end"
    dec a
    ld [wStarTimer] a
    ld a [wPlayer]
    xor a REC_HIDDEN
    ld [wPlayer] a
    ld a [wSongPlaying]
    and a a
    ret nz
    label ".end"
    xor a a
    ld [wStarTimer] a
    ld [wPlayer] a                      -- shown
    call LevelMusic
    ret
