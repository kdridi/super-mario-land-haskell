{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Hud.StatusBar where

import Game.Common

source :: Source
source = sourceFile "hud/status_bar"
    [ section "Status Bar Rows" ROM0
        [ statusBarRows
        , worldTilePatch
        ]
    ]

-- SECTION "Status Bar Rows"

-- The two rows of the status bar, copied by DrawStatusBarRows.
statusBarRows :: Asm ()
statusBarRows = do
    label StatusBarRows
    db [str "MARIO*    WORLD TIME"]
    db [str "       $*   1-1  000"]

-- One bit plane of the animated background tile $5D in its second position, per world (AnimateTile).
worldTilePatch :: Asm ()
worldTilePatch = do
    label WorldTilePatch
    db [0x00, 0x00, 0x00, 0x10, 0x38, 0x38, 0x28, 0x10] -- world 1
    db [0x00, 0xE0, 0xB1, 0x5B, 0xFF, 0xFF, 0xFF, 0xFF] -- world 2
    db [0x7E, 0x3C, 0x18, 0x00, 0x00, 0x81, 0x42, 0xA5] -- world 3
    db [0x00, 0xE1, 0x33, 0xDE, 0xFF, 0xE7, 0xDB, 0xFF] -- world 4
