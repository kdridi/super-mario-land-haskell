{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Level.InLevel where

import Game.Common

source :: Source
source = sourceFile "level/in_level"
    [ section "In Level" ROM0
        [ inLevel
        , unusedState3D
        ]
    ]

-- SECTION "In Level"

-- State GS_IN_LEVEL: one frame of normal play. The order is part of the game: contacts are tested before anything
-- moves, DemoPlayback replaces the buttons just before they are used, and the player meets blocks and ground last.
inLevel :: Asm ()
inLevel = do
    label InLevel
    call DecodeNextColumn               -- next level column, if the scroll needs one
    call PlayerContact
    bank_enter (bank ResumeCutArc)
    call ResumeCutArc                   -- a jump released early
    apply_arc wPlayer
    apply_arc wRecord1                  -- debris and other small records
    apply_arc wRecord2
    apply_arc wRecord3
    apply_arc wRecord4
    call DemoPlayback                   -- demo: buttons come from the recording
    call PlayerButtons                  -- jump, run, fire
    call MoveDebris
    call MoveBouncingBlock              -- sprite of a bounced block
    call PitDeath
    call PowerGrow
    call PowerShrink
    bank_leave
    call MoveShot
    call ObjectsFrame                   -- enemy list, scripts, sprites
    bank_enter (bank LevelTimerAndPopups)
    call LevelTimerAndPopups            -- timer, popups
    bank_leave
    call HeadBump
    call MovePlayer                     -- and horizontal movement
    call FloorProbe                     -- ground, pipes, landing
    call StandOnObjects
    call BumpUnderObjects
    call StarTimerTick                  -- invincibility
    ld hl wMultiCoinTimer
    ld a [hl]
    and a a
    ret z
    dec [hl]
    call RestoreRealPad

-- State GS_UNUSED_3D, never entered. Its handler is just the last ret of InLevel.
unusedState3D :: Asm ()
unusedState3D = do
    label UnusedState3D
    ret
