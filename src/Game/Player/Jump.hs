{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Jump where

import Game.Common

source :: Source
source = sourceFile "player/jump"
    [ section "Jump Arc Table" ROM0
        [ jumpArcTable
        ]
    , section "Resume Cut Arc" ROMX
        [ resumeCutArc
        , applyArc
        ]
    ]

-- SECTION "Jump Arc Table"

-- The jump: a walk through a table of vertical steps, up the table while rising and back down it while falling, so
-- that the fall mirrors the rise. The player, block pieces and the actors of the ending all use it.

-- Pixels per frame, by arc index. A standing jump starts at index 2 and rises 33 px, a running jump at index 0 and
-- rises 41 px.
jumpArcTable :: Asm ()
jumpArcTable = do
    label JumpArcTable
    db [0x04, 0x04]                     -- 0-1: running jump only
    db [0x03, 0x03]                     -- 2-3: a standing jump starts here
    db [0x02, 0x02, 0x02, 0x02, 0x02, 0x02, 0x02, 0x02, 0x02] -- 4-12
    db [0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01] -- 13-19: a cut jump continues from index 15
    db [0x00, 0x01, 0x00, 0x01, 0x00, 0x00] -- 20-25: hanging at the top
    db [ARC_END]

-- SECTION "Resume Cut Arc"

-- Player only. When a jump was cut short (CutJump), the index moved on to the slow steps near the top. Once the fall
-- has passed them, puts the saved index back, so that the fall is as long as the rise really was.
-- Clobbers A, B, HL.
resumeCutArc :: Asm ()
resumeCutArc = do
    label ResumeCutArc
    ld hl wPlayerArcResume
    ld a [hl]
    ld b a
    and a a
    ret z
    dec l                               -- REC_ARC_INDEX
    ld a [hl]
    cp a ARC_CUT_INDEX                  -- not yet below the slow steps
    ret nc
    ld [hl] b
    inc l
    ld [hl] 0x00
    ret

-- Moves a sprite record by one frame of its jump arc; does nothing when its jump state is JUMP_NONE. Use the function
-- apply_arc (Game/Macros.hs).
-- In: BC = record + REC_ARC_INDEX, HL = step table ended by ARC_END. Clobbers A, C, DE, HL.
-- The runs of `inc c` / `dec c` move BC between REC_Y, REC_JUMP_STATE and REC_ARC_INDEX.
applyArc :: Asm ()
applyArc = do
    label ApplyArc
    ld a [bc]                           -- E = arc index
    ld e a
    ld d 0x00
    dec c                               -- REC_JUMP_STATE
    ld a [bc]
    dec c                               -- REC_Y
    dec c
    dec c
    dec c
    dec c
    dec c
    and a a
    ret z
    cp a JUMP_FALLING
    jr z ".falling"
    add hl de
    ld a [hl]
    cp a ARC_APEX
    jr z ".apex"
    ld a [bc]
    sub a [hl]
    ld [bc] a
    inc e
    label ".storeIndex"
    ld a e
    inc c                               -- REC_ARC_INDEX
    inc c
    inc c
    inc c
    inc c
    inc c
    inc c
    ld [bc] a
    ret
    label ".falling"
    ld a e
    cp a 0xFF                           -- gone below index 0: the arc is over
    jr z ".done"
    add hl de
    ld a [hl]
    cp a ARC_APEX
    jr z ".stepBack"                    -- on the marker: use the entry before it
    label ".addStep"
    ld a [bc]
    add a [hl]
    ld [bc] a
    dec e
    jr ".storeIndex"
    label ".stepBack"
    dec hl
    dec e
    jr ".addStep"
    label ".apex"
    dec de                              -- the fall starts with the last real step
    dec hl
    ld a JUMP_FALLING
    inc c                               -- REC_JUMP_STATE
    inc c
    inc c
    inc c
    inc c
    inc c
    ld [bc] a
    dec c                               -- REC_Y
    dec c
    dec c
    dec c
    dec c
    dec c
    jr ".addStep"
    label ".done"
    xor a a                             -- JUMP_NONE, index 0
    inc c                               -- REC_JUMP_STATE
    inc c
    inc c
    inc c
    inc c
    inc c
    ld [bc] a
    inc c                               -- REC_ARC_INDEX
    ld [bc] a
    ret
