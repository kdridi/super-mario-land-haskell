-- | Read a PNG picture as rows of colours, whatever way an editor saved it: indexed, grey or true colour, with or
-- without transparency, 1 to 16 bits per sample. Decoding is done by JuicyPixels.
module Formats.Png
    ( Picture (..)
    , Colour (..)
    , readPng
    , writeIndexedPng
    ) where

import Codec.Picture hiding (readPng)
import Codec.Picture.Png (decodePngWithPaletteAndMetadata)
import Codec.Picture.Types (Palette' (..), PalettedImage (..), palettedAsImage)
import Data.ByteString qualified as B
import Data.ByteString.Lazy qualified as BL
import Data.Vector.Storable qualified as V
import Data.Word (Word8)

-- | Red, green, blue, opacity: 0 to 255 each.
data Colour = Colour !Word8 !Word8 !Word8 !Word8
    deriving (Eq, Ord, Show)

data Picture = Picture
    { picWidth :: Int
    , picHeight :: Int
    , picRows :: [[Colour]]
    -- ^ top to bottom, left to right
    }

-- | Decode a PNG file. Samples of 16 bits keep their high byte.
readPng :: B.ByteString -> Either String Picture
readPng bytes
    | B.take 8 bytes /= B.pack [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A] = Left "not a PNG file"
    | colourKey = Left "a grey or true-colour PNG with one colour marked transparent is not supported: save it with a palette or with an alpha channel"
    | otherwise = do
        (image, _) <- decodePngWithPaletteAndMetadata bytes
        case image of
            PalettedRGB8 indices palette | outside indices (_paletteSize palette) -> Left "a pixel uses a colour number that the palette does not have"
            PalettedRGBA8 indices palette | outside indices (_paletteSize palette) -> Left "a pixel uses a colour number that the palette does not have"
            PalettedRGB8 indices palette -> Right (rows indices (\i -> opaque (pixelAt (palettedAsImage palette) (fromIntegral i) 0)))
            PalettedRGBA8 indices palette -> Right (rows indices (\i -> rgba (pixelAt (palettedAsImage palette) (fromIntegral i) 0)))
            TrueColorImage dynamic -> case dynamic of
                ImageY8 img -> Right (rows img grey)
                ImageY16 img -> Right (rows img (grey . high))
                ImageYA8 img -> Right (rows img (\(PixelYA8 y a) -> Colour y y y a))
                ImageYA16 img -> Right (rows img (\(PixelYA16 y a) -> Colour (high y) (high y) (high y) (high a)))
                ImageRGB8 img -> Right (rows img opaque)
                ImageRGB16 img -> Right (rows img (\(PixelRGB16 r g b) -> Colour (high r) (high g) (high b) 255))
                ImageRGBA8 img -> Right (rows img rgba)
                ImageRGBA16 img -> Right (rows img (\(PixelRGBA16 r g b a) -> Colour (high r) (high g) (high b) (high a)))
                _ -> Left "a PNG picture of a kind this reader does not know"
            _ -> Left "a PNG picture of a kind this reader does not know"
  where
    outside indices size = V.any (\i -> fromIntegral i >= size) (imageData indices)
    -- colour type 0 (grey) or 2 (true colour) with a tRNS chunk: the decoder does not apply it as the format says
    colourKey = B.length bytes > 25 && B.index bytes 25 `elem` [0, 2] && elem "tRNS" (chunkNames 8)
    chunkNames at
        | at + 8 > B.length bytes = []
        | otherwise =
            let size = B.foldl' (\acc b -> acc * 256 + fromIntegral b) (0 :: Int) (B.take 4 (B.drop at bytes))
             in map (toEnum . fromIntegral) (B.unpack (B.take 4 (B.drop (at + 4) bytes))) : chunkNames (at + 12 + size)
    rows :: Pixel p => Image p -> (p -> Colour) -> Picture
    rows img f = Picture w h [[f (pixelAt img x y) | x <- [0 .. w - 1]] | y <- [0 .. h - 1]]
      where
        w = imageWidth img
        h = imageHeight img
    grey y = Colour y y y 255
    opaque (PixelRGB8 r g b) = Colour r g b 255
    rgba (PixelRGBA8 r g b a) = Colour r g b a
    high v = fromIntegral (v `div` 256)

-- | Write a picture whose pixels are numbers of a palette (8 bits per pixel).
writeIndexedPng :: [(Word8, Word8, Word8)] -> Int -> Int -> [[Int]] -> Either String BL.ByteString
writeIndexedPng palette w h pixels
    | length pixels /= h || any ((/= w) . length) pixels = Left "the rows do not have the announced size"
    | otherwise = encodePalettedPng paletteImage (Image w h (V.fromList (map fromIntegral (concat pixels))))
  where
    paletteImage = generateImage (\x _ -> let (r, g, b) = palette !! x in PixelRGB8 r g b) (length palette) 1
