{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Animation where

import Game.Common

source :: Source
source = sourceFile "player/animation"
    [ section "Move Player" ROM0
        [ movePlayer
        , drawPlayerRecords
        , landOnLevelEndTile
        ]
    ]

-- SECTION "Move Player"

-- The player's walk pose and the drawing of the player figure.

-- Moves the player for one frame: draws him, steps the walk pose while he is on the ground, then runs PlayerMomentum
-- (the horizontal move). Called by the level frame and by every sequence in which he walks.
-- Clobbers everything.
movePlayer :: Asm ()
movePlayer = do
    label MovePlayer
    call DrawPlayerRecords
    ld a [wPlayerOnGround]
    and a a
    jr z ".move"                        -- in the air: no walk animation
    ld a [wPlayerAnim]
    and a 0x0F
    cp a 0x0A                           -- poses $0A and up are the vehicles
    jr nc ".move"
    ld hl wPlayerMoveTimer
    ld a [wPlayerRunMode]
    -- no code writes $23 (only 0, RUN_MODE_WALK and RUN_MODE_RUN): .everyOther is never reached
    cp a 0x23
    ld a [hl]                           -- walk tick, kept by PlayerMomentum
    jr z ".everyOther"
    and a 0x03                          -- every fourth tick
    jr nz ".move"
    label ".advance"
    ld hl wPlayerAnim
    ld a [hl]
    cp a ANIM_CROUCH
    jr z ".move"
    inc [hl]
    ld a [hl]
    and a 0x0F
    cp a 0x04
    jr c ".move"                        -- the walk poses are 1-3
    ld a [hl]
    and a 0xF0
    or a 0x01                           -- back to pose 1, size nibble kept
    ld [hl] a
    label ".move"
    call PlayerMomentum
    ret
    label ".everyOther"
    and a 0x01
    jr nz ".move"
    jr ".advance"

-- Draws the player and wRecord1-4 into the sprite buffer, from entry 3 on. May be called from any bank.
-- Trap: it uses hSavedBank, so never call it between bank_enter and bank_leave. Clobbers everything.
drawPlayerRecords :: Asm ()
drawPlayerRecords = do
    label DrawPlayerRecords
    ld a (low (wOAMBuffer + 4 * 3))
    ldh [hOAMCursor + 1] a
    ld hl wPlayer
    ld a (high wOAMBuffer)
    ldh [hOAMCursor] a
    ld a 0x05                           -- wPlayer and wRecord1-4
    ldh [hDrawCount] a
    bank_enter (bank DrawObjects)
    call DrawObjects
    bank_leave
    ret

-- The player stands on a level-end tile (jumped to from FloorProbe): ends the level. In the title and sequence states
-- the tile is plain ground.
landOnLevelEndTile :: Asm ()
landOnLevelEndTile = do
    label LandOnLevelEndTile
    ldh a [hGameState]
    cp a GS_TITLE_SETUP
    jp nc FloorSolid
    jp LevelEndTouch
