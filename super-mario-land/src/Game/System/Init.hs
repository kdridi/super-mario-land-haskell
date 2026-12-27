{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.System.Init where

import Game.Common

source :: Source
source = sourceFile "system/init"
    [ section "Init" ROM0
        [ init
        ]
    ]

-- SECTION "Init"

-- Start of the program, at power-on, on a restart vector or on the four-button reset. Clears all the memory (so a
-- reset also loses the top score and the count of completed games), copies the OAM DMA routine to HRAM, prepares the
-- title screen and falls into MainLoop with the interrupts still off; TitleSetup turns them on.
-- The display is turned on first because LY only counts while it is on, and it may be turned off only during VBlank.
init :: Asm ()
init = do
    label Init
    ld a IE_VBLANK_STAT
    di
    ldh [rIF] a
    ldh [rIE] a
    ld a STAT_LYC_INT
    ldh [rSTAT] a
    xor a a
    ldh [rSCY] a
    ldh [rSCX] a
    ldh [hScrollX] a
    ld a LCDC_ON
    ldh [rLCDC] a
    label ".waitLY"
    ldh a [rLY]
    cp a 148                            -- a few lines into VBlank
    jr nz ".waitLY"
    ld a LCDC_OFF_BG_OBJ
    ldh [rLCDC] a
    ld a PAL_NORMAL
    ldh [rBGP] a
    ldh [rOBP0] a
    ld a PAL_OBJ1
    ldh [rOBP1] a
    ld hl rNR52
    ld a 0x80                           -- sound on
    ld [hld] a
    ld a NR51_ALL
    ld [hld] a
    ld [hl] 0x77                        -- both sides at full volume
    ld sp wStackTop
    xor a a
    ld hl (wNoiseSfxRequest + 7)        -- $DFFF down to $A000, cartridge RAM area included (there is none)
    ld c 0x40                           -- pages
    ld b 0x00                           -- 256 bytes per page
    label ".clearRAM"
    ld [hld] a
    dec b
    jr nz ".clearRAM"
    dec c
    jr nz ".clearRAM"
    ld hl (vBGMap1 + 32 * 31 + 31)      -- $9FFF down to $8000
    ld c 0x20                           -- pages
    xor a a
    ld b 0x00
    label ".clearVRAM"
    ld [hld] a
    dec b
    jr nz ".clearVRAM"
    dec c
    jr nz ".clearVRAM"
    ld hl 0xFEFF
    ld b 0x00                           -- OAM and the unused area above it
    label ".clearOAM"
    ld [hld] a
    dec b
    jr nz ".clearOAM"
    ld hl hCoinRequest
    ld b 0x80                           -- $FFFE down to $FF7F
    label ".clearHRAM"
    ld [hld] a
    dec b
    jr nz ".clearHRAM"
    ld c (low hDMARoutine)
    ld b 12                             -- two more than the routine needs
    ld hl DMARoutineSource
    label ".copyDMA"
    ld a [hli]
    ldh [c] a
    inc c
    dec b
    jr nz ".copyDMA"
    xor a a
    ldh [hLevelIndex] a
    ld a LEVEL_1_1
    ldh [hLevel] a
    ld [wContinueLevel] a
    ld a 0x02
    ld [wDemoNumber] a
    ld a GS_TITLE_SETUP
    ldh [hGameState] a
    ld a (bank SoundResetEntry)
    ld [rROMB] a
    ld [wTimeHidden] a                  -- any non-zero value
    ld a 0x00
    ld [wCompletionsSaved] a
    ldh [hCompletions] a
    call SoundResetEntry
    ld a (bank LevelTimerAndPopups)
    ld [rROMB] a
    ldh [hCurBank] a
    -- falls through
    assert (here .==. MainLoop)
