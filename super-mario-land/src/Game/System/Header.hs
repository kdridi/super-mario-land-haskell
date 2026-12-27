{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.System.Header where

import Game.Common

-- Names used only in this module
pattern EntryJump = Sym "EntryJump"

source :: Source
source = sourceFile "system/header"
    [ section "Header" ROM0
        [ header
        , entryJump
        ]
    ]

-- SECTION "Header"

-- Entry point of the cartridge, after the boot ROM.
header :: Asm ()
header = do
    nop
    jp EntryJump

    -- Logo, title, cartridge type and checksums: Game/Cartridge.hs gives the values, hega-gb writes them.
    ds (0x150 - 0x104)

entryJump :: Asm ()
entryJump = do
    label EntryJump
    jp Init
