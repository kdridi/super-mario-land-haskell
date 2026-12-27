{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Sprites.Records where

import Game.Common

source :: Source
source = sourceFile "sprites/records"
    [ section "Move Debris" ROMX
        [ moveDebris
        , moveBouncingBlock
        , pitDeath
        ]
    ]

-- SECTION "Move Debris"

-- Move wRecord1-4, the block debris, 1 px sideways per frame in the direction given by REC_FLIP (0 = right), while
-- keeping them in place on the scrolling background. The vertical movement is done elsewhere (ApplyArc). A record
-- lives as long as its arc: once REC_JUMP_STATE is 0 it is hidden, and freed at the next call.
-- Clobbers everything.
moveDebris :: Asm ()
moveDebris = do
    label MoveDebris
    ld b 0x04
    ld de 0x0010
    ld hl wRecord1
    label ".one"
    push hl
    ld a [hl]
    cp a REC_HIDDEN                     -- hidden last time: now free
    jr nz ".test"
    ld [hl] 0xFF                        -- (A is still REC_HIDDEN: skipped below)
    label ".test"
    and a a
    jr nz ".next"
    push de
    ld de REC_JUMP_STATE
    add hl de
    pop de
    ld a [hl]                           -- REC_JUMP_STATE
    and a a
    jr z ".end"
    dec l                               -- REC_FLIP
    dec l
    ld a [hl]
    dec l                               -- REC_X
    dec l
    dec l
    and a a
    jr nz ".left"
    inc [hl]
    ldh a [hRecordsScrollX]
    ld c a
    ldh a [hScrollX]                    -- pixels scrolled since the last call
    sub a c
    ld c a
    ld a [hl]
    sub a c
    ld [hl] a
    label ".next"
    pop hl
    add hl de
    dec b
    jr nz ".one"
    ldh a [hScrollX]
    ldh [hRecordsScrollX] a
    ret
    label ".left"
    dec [hl]
    ldh a [hRecordsScrollX]
    ld c a
    ldh a [hScrollX]
    sub a c
    ld c a
    ld a [hl]
    sub a c
    ld [hl] a
    jr ".next"
    label ".end"
    pop hl
    push hl
    ld [hl] REC_HIDDEN
    inc l
    inc l
    ld [hl] 0xFF                        -- off screen
    jr ".next"

-- While a bumped block bounces (BLOCK_REQ_BOUNCING), its sprite (OAM entry 11) rides on the head of the player. Once
-- it has risen 4 px the jump is cut; when it is back below the height of the hit, or the player has landed, the
-- block tile is put back (BLOCK_REQ_BOUNCE_END). Clobbers A, B, HL.
moveBouncingBlock :: Asm ()
moveBouncingBlock = do
    label MoveBouncingBlock
    ldh a [hBlockRequest]
    cp a BLOCK_REQ_BOUNCING
    ret nz
    ld hl (wOAMBuffer + 4 * 11 + 1)     -- X byte
    ldh a [hScrollX]
    ld b a
    ldh a [hBounceX]                    -- level X at the hit
    sub a b
    ld [hld] a
    ld a [wPlayerY]
    sub a 0x0B
    ld [hl] a
    ld a [wPlayerOnGround]
    and a a
    jr nz ".drop"
    ldh a [hBounceY]
    ld b a
    sub a 0x04
    cp a [hl]
    jr nc ".set"
    ld a b
    cp a [hl]
    ret nc
    label ".drop"
    ld [hl] 0x00                        -- sprite off screen
    ld a BLOCK_REQ_BOUNCE_END
    ldh [hBlockRequest] a
    ret
    label ".set"
    ld a JUMP_FALLING
    ld [wPlayerJumpState] a
    ret

-- Take a life when the player has fallen below the screen (Y $B4-$BF). Clobbers A, HL.
pitDeath :: Asm ()
pitDeath = do
    label PitDeath
    ld hl wPlayerY
    ld a [hl]
    cp a 0xB4
    ret c
    cp a 0xC0
    ret nc
    xor a a
    ldh [hPower] a                      -- POWER_SMALL, no fire power
    ldh [hFirePower] a
    inc a                               -- GS_RESTART_WAIT
    ldh [hGameState] a
    inc a                               -- SONG_DEATH
    ld [wSongRequest] a
    ld a 0x90                           -- 144 frames before the restart
    ldh [hTimer] a
    ret
