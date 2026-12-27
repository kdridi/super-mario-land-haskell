-- | Game Boy tiles: pictures of four shades cut into squares of 8 x 8 pixels, two bits per pixel.
module Formats.Tiles
    ( shades
    , ShadedPicture (..)
    , toShades
    , tilesOf
    , pictureOf
    ) where

import Data.Bits (shiftL, shiftR, testBit, (.&.), (.|.))
import Data.List (minimumBy)
import Data.Ord (comparing)
import Data.Word (Word8)
import Formats.Png

-- | The grey of colour numbers 0 to 3 in a picture file: white, light grey, dark grey, black. Which shade the
-- screen shows for a number is decided by the palette registers of the program, not here.
shades :: [(Word8, Word8, Word8)]
shades = [(255, 255, 255), (170, 170, 170), (85, 85, 85), (0, 0, 0)]

data ShadedPicture = ShadedPicture
    { shadedWidth :: Int
    , shadedHeight :: Int
    , shadedRows :: [[Int]]
    -- ^ colour numbers 0 to 3
    }

-- | Colour numbers of a picture. A pixel must be close to one of the four shades; a transparent pixel is colour 0.
-- The error names the first pixel that is not.
toShades :: Picture -> Either String ShadedPicture
toShades (Picture w h rows) = ShadedPicture w h <$> mapM row (zip [0 ..] rows)
  where
    row (y, pixels) = mapM (\(x, colour) -> shade x y colour) (zip [0 :: Int ..] pixels)
    shade :: Int -> Int -> Colour -> Either String Int
    shade x y (Colour r g b a)
        | a < 128 = Right 0
        | distance best > 24000 || spread > 48 =
            Left ("pixel (" ++ show x ++ ", " ++ show y ++ ") colour " ++ show (r, g, b) ++ " is not one of the four shades " ++ show shades)
        | otherwise = Right best
      where
        -- brightness in thousandths, to stay in whole numbers
        lum = 299 * fromIntegral r + 587 * fromIntegral g + 114 * fromIntegral b :: Int
        distance i = abs (1000 * level i - lum)
        level i = let (v, _, _) = shades !! i in fromIntegral v
        best = minimumBy (comparing distance) [0 .. 3]
        spread = fromIntegral (maximum [r, g, b]) - fromIntegral (minimum [r, g, b]) :: Int

-- | The tiles of a picture, left to right then top to bottom, 16 bytes each: for every row of a tile, the low
-- bits of its eight pixels, then the high bits.
tilesOf :: ShadedPicture -> Either String [[Int]]
tilesOf (ShadedPicture w h rows)
    | w `mod` 8 /= 0 || h `mod` 8 /= 0 = Left ("width and height must be multiples of 8 (they are " ++ show w ++ " x " ++ show h ++ ")")
    | otherwise = Right [tile tx ty | ty <- [0, 8 .. h - 8], tx <- [0, 8 .. w - 8]]
  where
    tile tx ty = concat [[plane 0 px, plane 1 px] | y <- [0 .. 7], let px = take 8 (drop tx (rows !! (ty + y)))]
    plane n px = foldl (\acc c -> acc `shiftL` 1 .|. ((c `shiftR` n) .&. 1)) 0 px

-- | The inverse of 'tilesOf': a picture that shows the given tiles, so many per row.
pictureOf :: Int -> [[Int]] -> ShadedPicture
pictureOf columns tiles = ShadedPicture (8 * columns) (8 * count) [[pixel x y | x <- [0 .. 8 * columns - 1]] | y <- [0 .. 8 * count - 1]]
  where
    count = (length tiles + columns - 1) `div` columns
    pixel x y = case drop (y `div` 8 * columns + x `div` 8) tiles of
        t : _ | x `div` 8 < columns ->
            let lo = t !! (2 * (y `mod` 8))
                hi = t !! (2 * (y `mod` 8) + 1)
                bit' v = if testBit v (7 - x `mod` 8) then 1 else 0
             in bit' lo .|. bit' hi `shiftL` 1
        _ -> 0
