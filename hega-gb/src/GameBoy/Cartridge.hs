-- | The header of a Game Boy cartridge ($0104-$014F): logo, title, hardware description and the two checksums.
--
-- The program reserves these bytes (@ds@); 'writeHeader' fills them in once the rest of the image is known.
module GameBoy.Cartridge
    ( Header (..)
    , plainHeader
    , writeHeader
    , headerChecksum
    , globalChecksum
    , logo
    ) where

import Data.Bits (shiftR, (.&.))
import Data.ByteString qualified as B
import Data.Char (ord)
import Data.Word (Word8)

-- | What a cartridge says about itself. The ROM size is not here: it follows from the size of the image.
data Header = Header
    { hdrTitle :: String
    -- ^ upper-case ASCII, 16 characters at most (15 when 'hdrColour' is not 0)
    , hdrColour :: Word8
    -- ^ $0143: 0 on a cartridge made before the Game Boy Color
    , hdrNewLicensee :: String
    -- ^ $0144-$0145: two characters, or empty for two zero bytes
    , hdrSuper :: Word8
    -- ^ $0146: $03 when the program uses Super Game Boy functions
    , hdrType :: Word8
    -- ^ $0147: mapper and extra hardware ($00 none, $01 MBC1, ...)
    , hdrRamSize :: Word8
    -- ^ $0149
    , hdrDestination :: Word8
    -- ^ $014A: $00 Japan (and world-wide releases of that time), $01 elsewhere
    , hdrOldLicensee :: Word8
    -- ^ $014B
    , hdrVersion :: Word8
    -- ^ $014C: revision of the program
    }
    deriving (Eq, Show)

-- | A cartridge without mapper, with the given title.
plainHeader :: String -> Header
plainHeader title = Header title 0 "" 0 0 0 0 0 0

-- | The picture the boot program compares with its own copy before it starts a cartridge. Every cartridge holds
-- these 48 bytes; they are the same for all.
logo :: B.ByteString
logo =
    B.pack
        [ 0xCE, 0xED, 0x66, 0x66, 0xCC, 0x0D, 0x00, 0x0B, 0x03, 0x73, 0x00, 0x83, 0x00, 0x0C, 0x00, 0x0D
        , 0x00, 0x08, 0x11, 0x1F, 0x88, 0x89, 0x00, 0x0E, 0xDC, 0xCC, 0x6E, 0xE6, 0xDD, 0xDD, 0xD9, 0x99
        , 0xBB, 0xBB, 0x67, 0x63, 0x6E, 0x0E, 0xEC, 0xCC, 0xDD, 0xDC, 0x99, 0x9F, 0xBB, 0xB9, 0x33, 0x3E
        ]

-- | Write the header into an image. The image must be 32 KiB times a power of two, and the 76 bytes where the
-- header goes must be a reserved area (one same value throughout, as @ds@ leaves it): a program that put code or
-- data there would lose it silently otherwise. Every one of these bytes is then written.
writeHeader :: Header -> B.ByteString -> Either String B.ByteString
writeHeader h image
    | size < 0x8000 || size `mod` 0x8000 /= 0 || not (powerOfTwo (size `div` 0x8000)) =
        Left ("the image is " ++ show size ++ " bytes; a cartridge is 32 KiB times a power of two")
    | length title > maxTitle = Left ("the title " ++ show title ++ " is longer than " ++ show maxTitle ++ " characters")
    | any (\ch -> ord ch < 0x20 || ord ch > 0x5F) title = Left ("the title " ++ show title ++ " must be upper-case ASCII")
    | length (hdrNewLicensee h) `notElem` [0, 2] = Left "the new licensee code is two characters, or empty"
    | B.any (/= B.index image 0x104) (B.take 0x4C (B.drop 0x104 image)) =
        Left "the program has bytes of its own at $0104-$014F: reserve the header with ds (0x150 - 0x104)"
    | otherwise = Right withGlobal
  where
    size = B.length image
    title = hdrTitle h
    maxTitle = if hdrColour h == 0 then 16 else 15 :: Int
    powerOfTwo n = n > 0 && n .&. (n - 1) == (0 :: Int)
    romCode = fromIntegral (length (takeWhile (< size `div` 0x8000) (iterate (* 2) 1))) :: Word8
    fields =
        B.concat
            [ logo
            , B.pack (take 15 (map (fromIntegral . ord) title ++ repeat 0))
            , B.singleton (if hdrColour h /= 0 then hdrColour h else case drop 15 title of
                ch : _ -> fromIntegral (ord ch)
                [] -> 0)
            , B.pack (take 2 (map (fromIntegral . ord) (hdrNewLicensee h) ++ repeat 0))
            , B.pack [hdrSuper h, hdrType h, romCode, hdrRamSize h, hdrDestination h, hdrOldLicensee h, hdrVersion h]
            ]
    withFields = B.concat [B.take 0x104 image, fields, B.drop (0x104 + B.length fields) image]
    withHeaderSum = B.concat [B.take 0x14D withFields, B.singleton (headerChecksum withFields), B.drop 0x14E withFields]
    g = globalChecksum withHeaderSum
    withGlobal = B.concat [B.take 0x14E withHeaderSum, B.pack [fromIntegral (g `shiftR` 8), fromIntegral (g .&. 0xFF)], B.drop 0x150 withHeaderSum]

-- | $014D: computed over $0134-$014C; the boot program refuses a cartridge whose value is wrong.
headerChecksum :: B.ByteString -> Word8
headerChecksum image = B.foldl' (\acc b -> acc - b - 1) 0 (B.take 0x19 (B.drop 0x134 image))

-- | $014E-$014F, high byte first: the sum of every byte of the image except these two.
globalChecksum :: B.ByteString -> Int
globalChecksum image = (total - at 0x14E - at 0x14F) .&. 0xFFFF
  where
    total = B.foldl' (\acc b -> acc + fromIntegral b) 0 image
    at i = fromIntegral (B.index image i)
