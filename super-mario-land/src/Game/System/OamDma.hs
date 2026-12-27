{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.System.OamDma where

import Game.Common

source :: Source
source = sourceFile "system/oam_dma"
    [ section "OAM DMA Routine" ROM0
        [ dMARoutineSource
        ]
    ]

-- SECTION "OAM DMA Routine"

-- OAM DMA routine, run from its HRAM copy (hDMARoutine): during the 160 cycles of the transfer the CPU can read
-- nothing but HRAM. Clobbers A.
dMARoutineSource :: Asm ()
dMARoutineSource = do
    label DMARoutineSource
    ld a (high wOAMBuffer)
    ldh [rDMA] a
    ld a 40                             -- 40 x 4 cycles
    label ".wait"
    dec a
    jr nz ".wait"
    ret
