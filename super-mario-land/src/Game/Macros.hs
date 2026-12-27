{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

-- | Instruction sequences that the game repeats. They were assembler macros; here they are ordinary functions, and
-- each instruction they write is still one expression.
module Game.Macros where

import Game.Include
import Game.Labels
import Game.Ram
import GHC.Stack (HasCallStack)
import SM83

-- | Map ROM bank @n@ after saving the current bank number (9 bytes). Not re-entrant: hSavedBank holds one level.
bank_enter :: HasCallStack => Operand -> Asm ()
bank_enter n = do
    ldh a [hCurBank]
    ldh [hSavedBank] a
    ld a n
    ldh [hCurBank] a
    ld [rROMB] a

-- | Map again the bank saved by 'bank_enter' (7 bytes).
bank_leave :: HasCallStack => Asm ()
bank_leave = do
    ldh a [hSavedBank]
    ldh [hCurBank] a
    ld [rROMB] a

-- | One frame of the jump arc of sprite record @record@.
apply_arc :: HasCallStack => Operand -> Asm ()
apply_arc record = do
    ld bc (record + REC_ARC_INDEX)
    ld hl JumpArcTable
    call ApplyArc
