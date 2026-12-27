-- | What the cartridge of Super Mario Land (World, Rev A) says about itself, and how the released image is known.
module Game.Cartridge
    ( header
    , fillByte
    , referenceSize
    ) where

import GameBoy.Cartridge

-- | The header of the released cartridge. The title has no space between MARIO and LAND, as on the original.
header :: Header
header =
    (plainHeader "SUPER MARIOLAND")
        { hdrType = 0x01 -- MBC1: the program switches ROM banks by writing to $2000
        , hdrOldLicensee = 0x01 -- Nintendo
        , hdrVersion = 1 -- "Rev A"; the first release has 0
        , hdrDestination = 0x00
        , hdrRamSize = 0x00 -- no save memory
        }

-- | The value of every byte the program does not define.
fillByte :: Int
fillByte = 0x00

-- | Size of the released image: four banks of 16 KiB.
referenceSize :: Int
referenceSize = 65536
