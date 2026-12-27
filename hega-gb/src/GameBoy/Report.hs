-- | What a linked image can tell: its symbol file, its memory map, and which source line every address comes from.
module GameBoy.Report
    ( symbolFile
    , mapFile
    , addressTable
    , Found (..)
    , findAddress
    , findOffset
    , fileOffset
    , offsetAddress
    , sectionAtOffset
    , parseAddress
    , hex
    ) where

import Data.Char (digitToInt, isHexDigit, toLower)
import Data.List (intercalate, sortOn)
import GameBoy.Link
import SM83.Types

hex :: Int -> Integer -> String
hex width v
    | v < 0 = '-' : hex width (negate v)
    | otherwise = replicate (width - length digits) '0' ++ digits
  where
    digits = go v ""
    go n acc
        | n < 16 = digit n : acc
        | otherwise = go (n `div` 16) (digit (n `mod` 16) : acc)
    digit n = "0123456789abcdef" !! fromInteger n

-- | One line per label, @bank:address name@, in the format emulators and debuggers read.
symbolFile :: Linked -> String
symbolFile l = unlines ("; bank:address label" : [hex 2 (toInteger (symBank s)) ++ ":" ++ hex 4 (symAddress s) ++ " " ++ symName s | s <- linkedSymbols l])

-- | The sections of each bank in order of address, with the gaps between them.
mapFile :: Linked -> String
mapFile l = unlines (concatMap bank banks ++ ram)
  where
    romSections = [s | s <- linkedSections l, psRegion s `elem` [ROM0, ROMX]]
    banks = [0 .. maximum (1 : map psBank romSections)]
    bank b =
        let mine = sortOn psAddress [s | s <- romSections, psBank s == b]
            region = if b == 0 then ROM0 else ROMX
            used = sum (map psSize mine)
         in [show region ++ " bank " ++ show b ++ ": " ++ show used ++ " bytes in " ++ show (length mine) ++ " sections, " ++ show (bankSize - used) ++ " bytes outside any section"]
                ++ rows (regionStart region) (regionEnd region) mine
                ++ [""]
    rows cursor end [] = gap cursor end
    rows cursor end (s : rest) = gap cursor (psAddress s) ++ [row s] ++ rows (psAddress s + toInteger (psSize s)) end rest
    gap a b
        | b > a = ["    $" ++ hex 4 a ++ "-$" ++ hex 4 (b - 1) ++ "  " ++ pad 6 (show (b - a)) ++ "  (no section: fill value)"]
        | otherwise = []
    row s
        | psSize s == 0 = "    $" ++ hex 4 (psAddress s) ++ "        " ++ pad 6 "0" ++ "  " ++ show (psName s) ++ "  [" ++ psModule s ++ "]"
        | otherwise = "    $" ++ hex 4 (psAddress s) ++ "-$" ++ hex 4 (psAddress s + toInteger (psSize s) - 1) ++ "  " ++ pad 6 (show (psSize s)) ++ "  " ++ show (psName s) ++ "  [" ++ psModule s ++ "]"
    pad n s = replicate (n - length s) ' ' ++ s
    ram = "RAM" : [row s | s <- linkedSections l, psRegion s `notElem` [ROM0, ROMX]]

-- | A table with one row per statement of the image: bank, address, size, section, kind, source file, line, and
-- the calls that led to the statement when it was written through a function.
addressTable :: Linked -> String
addressTable l = unlines (intercalate "\t" ["bank", "address", "size", "section", "statement", "file", "line", "called_from"] : map row (linkedStatements l))
  where
    row (PlacedStmt sec b a size (Stmt (Loc file line) callers item)) =
        intercalate "\t" [hex 2 (toInteger b), hex 4 a, show size, sec, kind item, file, show line, intercalate " < " [f ++ ":" ++ show n | Loc f n <- callers]]

kind :: Item -> String
kind item = case item of
    Op (Instr m _) -> map toLower (show m)
    Label name -> "label " ++ name
    Db _ -> "db"
    Dw _ -> "dw"
    Ds _ _ -> "ds"
    Assert _ _ -> "assert"
    Equ name _ -> "equ " ++ name
    Charmap _ _ -> "charmap"

-- | What is at an address.
data Found = Found
    { foundSection :: PlacedSection
    , foundStmt :: Maybe PlacedStmt
    -- ^ the statement whose bytes cover the address
    , foundLabel :: Maybe (Symbol, Integer)
    -- ^ the label before it, and the distance from that label
    }

findAddress :: Linked -> Int -> Integer -> Maybe Found
findAddress l b a = case [s | s <- linkedSections l, psBank s == b, psRegion s `elem` [ROM0, ROMX], a >= psAddress s, a < psAddress s + toInteger (psSize s)] of
    [] -> Nothing
    sec : _ ->
        let stmt = case [st | st <- linkedStatements l, stBank st == b, stSize st > 0, a >= stAddress st, a < stAddress st + toInteger (stSize st)] of
                st : _ -> Just st
                [] -> Nothing
            before = [s | s <- linkedSymbols l, symBank s == b, symAddress s <= a, symAddress s >= psAddress sec]
            label = case reverse (sortOn symAddress before) of
                s : _ -> Just (s, a - symAddress s)
                [] -> Nothing
         in Just (Found sec stmt label)

-- | Offset in the image file of an address in a bank.
fileOffset :: Int -> Integer -> Int
fileOffset b a = b * bankSize + fromInteger (if b == 0 then a else a - 0x4000)

-- | Bank and address of an offset in the image file.
offsetAddress :: Int -> (Int, Integer)
offsetAddress o = let (b, r) = o `divMod` bankSize in (b, toInteger r + (if b == 0 then 0 else 0x4000))

findOffset :: Linked -> Int -> Maybe Found
findOffset l o = uncurry (findAddress l) (offsetAddress o)

-- | The name of the section that covers an offset of the image file, or a few words when none does.
sectionAtOffset :: Linked -> Int -> String
sectionAtOffset l o
    | o >= 0x104 && o < 0x150 = "cartridge header"
    | otherwise = maybe "no section (fill value)" (psName . foundSection) (findOffset l o)

-- | @268F@, @0x268F@, @$268F@ (an offset in the file), or @03:6600@ (bank and address).
parseAddress :: String -> Maybe (Int, Integer)
parseAddress s = case break (== ':') s of
    (b, ':' : a) -> do
        bank <- number b
        addr <- number a
        if (bank == 0 && addr < 0x4000) || (bank > 0 && addr >= 0x4000 && addr < 0x8000) then Just (fromInteger bank, addr) else Nothing
    _ -> offsetAddress . fromInteger <$> number s
  where
    number t = case dropPrefix t of
        ds | not (null ds), all isHexDigit ds -> Just (foldl (\acc d -> acc * 16 + toInteger (digitToInt d)) 0 ds)
        _ -> Nothing
    dropPrefix t = case t of
        '$' : r -> r
        '0' : 'x' : r -> r
        '0' : 'X' : r -> r
        r -> r
