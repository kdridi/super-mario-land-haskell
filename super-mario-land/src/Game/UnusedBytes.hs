{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

-- Bytes that nothing in the program seems to use. They are here only because the released game contains them; the game runs
-- without them. Gaps that hold only zeros are not listed: the image is filled with $00 where no section is.

-- In the level data

module Game.UnusedBytes where

import Game.Common

source :: Source
source = sourceFile "unused_bytes"
    [ section "Unused bytes b1_55BA" ROMX
        [ unusedBytesB155BA
        ]
    , section "Unused bytes b2_6072" ROMX
        [ unusedBytesB26072
        ]
    , section "Unused bytes b2_618F" ROMX
        [ unusedBytesB2618F
        ]
    , section "Unused bytes b0_3FE4" ROM0
        [ unusedBytesB03FE4
        ]
    , section "Unused bytes b1_7DAE" ROMX
        [ unusedBytesB17DAE
        ]
    , section "Unused bytes b2_7873" ROMX
        [ unusedBytesB27873
        ]
    , section "Unused bytes b3_6417" ROMX
        [ unusedBytesB36417
        ]
    , section "Unused bytes b3_6499" ROMX
        [ unusedBytesB36499
        ]
    , section "Unused bytes b3_65A1" ROMX
        [ unusedBytesB365A1
        ]
    ]

-- SECTION "Unused bytes b1_55BA"

unusedBytesB155BA :: Asm ()
unusedBytesB155BA = do
    db [0xFF]

-- In the level data

-- SECTION "Unused bytes b2_6072"

unusedBytesB26072 :: Asm ()
unusedBytesB26072 = do
    db [0xFF]

-- In the level data

-- SECTION "Unused bytes b2_618F"

unusedBytesB2618F :: Asm ()
unusedBytesB2618F = do
    db [0xFF]

-- End of bank 0

-- SECTION "Unused bytes b0_3FE4"

unusedBytesB03FE4 :: Asm ()
unusedBytesB03FE4 = do
    dsFill 26 0x00
    db [0xD3]

-- End of bank 1

-- SECTION "Unused bytes b1_7DAE"

unusedBytesB17DAE :: Asm ()
unusedBytesB17DAE = do
    dsFill 592 0x00
    db [0x47]

-- Bank 2, between the bonus game and the graphics

-- SECTION "Unused bytes b2_7873"

unusedBytesB27873 :: Asm ()
unusedBytesB27873 = do
    dsFill 101 0x00
    db [0x02]
    dsFill 11 0x00
    db [0x08]
    dsFill 24 0x00
    db [0x04]
    dsFill 23 0x00
    db [0x10]

-- In the level data

-- SECTION "Unused bytes b3_6417"

unusedBytesB36417 :: Asm ()
unusedBytesB36417 = do
    db [0xFD]

-- In the level data

-- SECTION "Unused bytes b3_6499"

unusedBytesB36499 :: Asm ()
unusedBytesB36499 = do
    db [0xFD]

-- Bank 3, before the sound driver

-- SECTION "Unused bytes b3_65A1"

unusedBytesB365A1 :: Asm ()
unusedBytesB365A1 = do
    db [0xDF, 0xFF, 0x7F, 0xFF, 0xF5, 0xFF, 0xF7, 0xFF, 0xF7, 0xFF, 0xF5, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF]
    db [0xDF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xF7, 0xFF, 0xF7, 0xFF]
    db [0xF5, 0xFF, 0xDF, 0xFF, 0xFF, 0xFF, 0x7F, 0xFF, 0xDF, 0xFF, 0x5D, 0xFF, 0x7F, 0xFF, 0xF7, 0xFF]
    db [0xDD, 0xFF, 0xF7, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x3F, 0xFF, 0x7F, 0xFF, 0xF7, 0xFF, 0x7F, 0xAF]
    db [0x77, 0xFF, 0x75, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x7F, 0xFF, 0xFD, 0xFF, 0xDF, 0xFF, 0xFF, 0xFF]
    db [0xFF, 0xFF, 0xFF, 0xFF, 0xF7, 0xFF, 0xFF, 0xFF, 0xDF, 0xFF, 0xFF, 0xFF, 0xDF, 0xFF, 0xDF]
