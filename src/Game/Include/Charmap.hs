-- Text is stored as background tile ids of the common tile set.
module Game.Include.Charmap where

import SM83.Asm
import SM83.Types

charmapInc :: Include
charmapInc = include "charmap.inc" $ do
    mapM_ (\n -> charmap (show n) (Lit n)) [0 .. 9]
    -- A-Y; the tile that would be Z holds the full stop, Z comes later
    mapM_ (\(letter, n) -> charmap [letter] (0x0A + Lit n)) (zip ['A' .. 'Y'] [0 ..])
    charmap "." 0x23
    charmap ":" 0x25
    charmap "Z" 0x27
    charmap "!" 0x28
    charmap "-" 0x29
    charmap "$" 0x2A                    -- coin
    charmap "*" 0x2B                    -- multiplication sign
    charmap " " 0x2C
    charmap "@" 0x84                    -- ornament on both sides of PAUSE
