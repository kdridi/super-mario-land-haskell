{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.System.Vectors where

import Game.Common

-- Names used only in this module
pattern ResetVector = Sym "ResetVector"
pattern JumpTable = Sym "JumpTable"
pattern VBlankVector = Sym "VBlankVector"
pattern StatVector = Sym "StatVector"
pattern TimerInterrupt = Sym "TimerInterrupt"

source :: Source
source = sourceFile "system/vectors"
    [ section "Restart Vectors" ROM0
        [ resetVector
        , jumpTable
        ]
    , section "VBlank Vector" ROM0
        [ vBlankVector
        , statVector
        , timerInterrupt
        ]
    ]

-- SECTION "Restart Vectors"

-- Restart vectors $00 and $08 restart the program; $10 to $20 are unused.
resetVector :: Asm ()
resetVector = do
    label ResetVector
    jp Init
    nop
    nop
    nop
    nop
    nop
    label ".rst08"
    jp Init
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    -- falls through
    assert (here .==. JumpTable)

-- RST $28: jump to entry A of the table of addresses that follows the `rst`. The return address is used up as the
-- table pointer, so the handler returns to the caller of the routine that holds the `rst`. The index is not checked.
-- In: A = index (0-127). Clobbers A, DE, HL.
jumpTable :: Asm ()
jumpTable = do
    label JumpTable
    add a a
    pop hl                              -- HL = table
    ld e a
    ld d 0x00
    add hl de
    ld e [hl]
    inc hl
    ld d [hl]                           -- restart vector $30 falls here and is not usable
    push de                             -- HL = handler
    pop hl
    jp hl

-- SECTION "VBlank Vector"

-- Interrupt vectors.
vBlankVector :: Asm ()
vBlankVector = do
    label VBlankVector
    jp VBlankHandler
    nop
    nop
    nop
    nop
    nop

statVector :: Asm ()
statVector = do
    label StatVector
    jp StatHandler
    nop
    nop
    nop
    nop
    nop
    -- falls through
    assert (here .==. TimerInterrupt)

timerInterrupt :: Asm ()
timerInterrupt = do
    label TimerInterrupt
    -- Music. SoundUpdateEntry saves the other registers itself.
    push af
    ld a (bank SoundUpdateEntry)
    ld [rROMB] a                        -- hCurBank keeps the interrupted bank
    call SoundUpdateEntry
    ldh a [hCurBank]
    ld [rROMB] a
    pop af
    reti
