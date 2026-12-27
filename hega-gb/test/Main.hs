{-# LANGUAGE OverloadedLists #-}
{-# LANGUAGE OverloadedStrings #-}

-- | Tests of the generic Game Boy modules: placement, symbols, banks, the cartridge header, the reports, and every
-- error a wrong program or a wrong placement must give. An error must say what is wrong and where.
module Main (main) where

import Data.Bits ((.&.))
import Data.ByteString qualified as B
import Data.List (isInfixOf)
import GameBoy.Cartridge
import GameBoy.Link
import GameBoy.Report
import SM83.Asm
import SM83.Types
import Test.Tasty
import Test.Tasty.HUnit hiding (assert)
import Prelude hiding (and, or)

-- | A program of one module, with two constants shared by all.
program :: [Section] -> [BankPlan] -> Program
program sections plan =
    Program
        { progIncludes = [include "constants" (equ "PORT" 0xFF40 >> equ "TEN" 10)]
        , progSources = [sourceFile "test" sections]
        , progLayout = plan
        , progFill = 0xFF
        }

-- | The usual placement: the sections named, in bank 0.
inBank0 :: [String] -> [BankPlan]
inBank0 names = [BankPlan ROM0 0 (map Place names)]

one :: Asm () -> Program
one body = program [section "Code" ROM0 [body]] (inBank0 ["Code"])

romOf :: Program -> IO B.ByteString
romOf p = case link p of
    Right linked -> pure (linkedRom linked)
    Left problems -> assertFailure (unlines (map renderDiag problems))

-- | The program must be refused, with a message that holds the fragment and names a line of this file.
refused :: String -> String -> Program -> TestTree
refused name fragment p = testCase name $ case link p of
    Right _ -> assertFailure "the program was accepted"
    Left problems -> do
        let text = unlines (map renderDiag problems)
        assertBool ("messages were:\n" ++ text) (fragment `isInfixOf` text)

-- | Same, and the message must point at this file.
refusedHere :: String -> String -> Program -> TestTree
refusedHere name fragment p = testCase name $ case link p of
    Right _ -> assertFailure "the program was accepted"
    Left problems -> do
        let text = unlines (map renderDiag problems)
        assertBool ("messages were:\n" ++ text) (fragment `isInfixOf` text)
        assertBool ("no source line in:\n" ++ text) (not (null [() | Diag (Loc file line : _) _ <- problems, line > 0, "test/Main.hs" `isInfixOf` file]))

bytesAt :: Int -> Int -> B.ByteString -> [Int]
bytesAt offset n = map fromIntegral . B.unpack . B.take n . B.drop offset

main :: IO ()
main = defaultMain (testGroup "hega-gb" [linking, errors, cartridge, reports])

linking :: TestTree
linking =
    testGroup
        "linking"
        [ testCase "sections follow one another, labels get their addresses" $ do
            rom <-
                romOf $
                    program
                        [ section "First" ROM0 [label "Start" >> nop >> jp "Second"]
                        , section "Second" ROM0 [label "Second" >> ld a "TEN" >> jr "Second"]
                        ]
                        (inBank0 ["First", "Second"])
            bytesAt 0 8 rom @?= [0x00, 0xC3, 0x04, 0x00, 0x3E, 0x0A, 0x18, 0xFC]
        , testCase "the image is two banks at least, and the fill value is everywhere else" $ do
            rom <- romOf (one nop)
            B.length rom @?= 0x8000
            bytesAt 1 3 rom @?= [0xFF, 0xFF, 0xFF]
        , testCase "a section of bank 3 makes an image of four banks; its labels are in $4000-$7FFF" $ do
            let p = program [section "Low" ROM0 [dw ["Far"] >> db [bank "Far"]], section "High" ROMX [label "Far" >> ret]] [BankPlan ROM0 0 [Place "Low"], BankPlan ROMX 3 [Place "High"]]
            rom <- romOf p
            B.length rom @?= 0x10000
            bytesAt 0 3 rom @?= [0x00, 0x40, 0x03]
            bytesAt 0xC000 1 rom @?= [0xC9]
        , testCase "a fixed address leaves a gap of fill value" $ do
            rom <- romOf (program [section "A" ROM0 [nop], section "B" ROM0 [halt]] [BankPlan ROM0 0 [Place "A", Org 0x40 Fixed "a vector", Place "B"]])
            bytesAt 0x3F 2 rom @?= [0xFF, 0x76]
        , testCase "local labels belong to the global label before them" $ do
            rom <- romOf (one (label "One" >> label ".loop" >> jr ".loop" >> label "Two" >> label ".loop" >> jr ".loop" >> jp "One.loop"))
            bytesAt 0 7 rom @?= [0x18, 0xFE, 0x18, 0xFE, 0xC3, 0x00, 0x00]
        , testCase "ds reserves bytes, with the fill value or a given one" $ do
            rom <- romOf (one (ds 2 >> dsFill 2 0x11 >> db [1]))
            bytesAt 0 5 rom @?= [0xFF, 0xFF, 0x11, 0x11, 0x01]
        , testCase "labels of RAM sections are addresses, and take no room in the image" $ do
            let ram = sectionAt "Variables" WRAM0 0xC000 [label "wFirst" >> ds 2 >> label "wSecond" >> ds 1]
            rom <- romOf (program [section "Code" ROM0 [ld a ["wSecond"]], ram] (inBank0 ["Code"]))
            bytesAt 0 4 rom @?= [0xFA, 0x02, 0xC0, 0xFF]
        , testCase "an assertion that holds emits nothing" $ do
            rom <- romOf (one (label "A" >> nop >> label "B" >> assert (("B" - "A") .==. 1)))
            bytesAt 0 2 rom @?= [0x00, 0xFF]
        , testCase "without historic addresses, sections close up" $ do
            let plan = [BankPlan ROM0 0 [Place "A", Org 0x40 Historic "a gap of the released image", Place "B"]]
                p = program [section "A" ROM0 [nop], section "B" ROM0 [halt]] plan
            rom <- romOf p {progLayout = withoutHistoricAddresses plan}
            bytesAt 0 2 rom @?= [0x00, 0x76]
        ]

errors :: TestTree
errors =
    testGroup
        "errors"
        [ refusedHere "undefined label" "undefined name: Nowhere" (one (jp "Nowhere"))
        , refusedHere "label defined twice" "is defined twice" (one (label "Twice" >> nop >> label "Twice"))
        , refusedHere "a name that is a label and a constant" "both a label and a constant" (one (label "TEN"))
        , refusedHere "jr out of reach" "the reach is -128 to 127" (one (label "Far" >> ds 200 >> jr "Far"))
        , refusedHere "a value too large for a byte" "does not fit in a byte" (one (ld a "PORT"))
        , refusedHere "a db value too large" "does not fit in a byte" (one (db [0x100]))
        , refusedHere "a dw value too large" "does not fit in 16 bits" (one (dw [0x10000]))
        , refusedHere "ldh outside the high page" "outside $FF00-$FFFF" (one (ldh a [0x1234]))
        , refusedHere "operands that fit no instruction" "" (one (ld [hl] [hl]))
        , refusedHere "a failed assertion gives its reason" "assertion failed: the table must hold 4 entries" (one (label "T" >> db [1, 2, 3] >> label "TEnd" >> assertMsg (("TEnd" - "T") .==. 4) "the table must hold 4 entries"))
        , refusedHere "a local label before any global label" "comes before any global label" (one (label ".alone"))
        , refusedHere "an instruction in RAM" "a RAM section can only hold" (program [sectionAt "Variables" WRAM0 0xC000 [nop]] [])
        , refused "a bank that is full" "is full" (program [section "A" ROM0 [ds 0x3000], section "B" ROM0 [ds 0x1001]] (inBank0 ["A", "B"]))
        , refused "a section that runs past the fixed address after it" "past the fixed address" (program [section "A" ROM0 [ds 0x41], section "B" ROM0 [nop]] [BankPlan ROM0 0 [Place "A", Org 0x40 Fixed "a vector", Place "B"]])
        , refused "a fixed address outside the bank" "is outside the bank" (program [section "A" ROM0 [nop]] [BankPlan ROM0 0 [Org 0x5000 Fixed "too far", Place "A"]])
        , refused "a placement that names a section nobody defines" "which no module defines" (program [section "A" ROM0 [nop]] (inBank0 ["A", "Ghost"]))
        , refused "a section without place" "has no place" (program [section "A" ROM0 [nop], section "B" ROM0 [nop]] (inBank0 ["A"]))
        , refused "a section defined twice" "is defined more than once" (program [section "A" ROM0 [nop], section "A" ROM0 [nop]] (inBank0 ["A"]))
        , refused "a section declared for a switchable bank, placed in bank 0" "but placed in" (program [section "A" ROMX [nop]] (inBank0 ["A"]))
        , refused "a section placed twice" "is placed 2 times" (program [section "A" ROM0 [nop]] [BankPlan ROM0 0 [Place "A"], BankPlan ROMX 1 [Place "A"]])
        , refused "a section declared at an address, placed at another" "is declared at $0040, but its place" (program [sectionAt "A" ROM0 0x40 [nop]] (inBank0 ["A"]))
        , refusedHere "a constant of a module with the name of a label" "both a label and a constant of module" (program [section "A" ROM0 [equ "Twin" 3 >> label "Twin" >> jp "Twin"]] (inBank0 ["A"]))
        , refusedHere "a character map entry that is not a byte" "is not a byte" (one (charmap "e" 0x1E9 >> db [str "e"]))
        , refusedHere "a value for reserved RAM" "RAM cannot be given a value" (program [sectionAt "V" WRAM0 0xC000 [dsFill 4 0xFF]] [])
        , refused "a fill value that is not a byte" "is not a byte" (one nop) {progFill = 0x100}
        , refused "a negative bank" "cannot be bank -1" (program [section "A" ROMX [nop]] [BankPlan ROMX (-1) [Place "A"]])
        , refused "a bank planned twice" "is planned twice" (program [section "A" ROM0 [nop]] [BankPlan ROM0 0 [Place "A"], BankPlan ROM0 0 []])
        , refused "RAM sections that overlap" "overlaps section" (program [sectionAt "V1" WRAM0 0xC000 [ds 4], sectionAt "V2" WRAM0 0xC002 [ds 4]] [])
        , refused "a RAM section outside its region" "is not within" (program [sectionAt "V" HRAM 0xFFF0 [ds 0x20]] [])
        , refused "a RAM section without address" "needs an address" (program [section "V" WRAM0 [ds 1]] [])
        , refused "a constant defined twice" "is defined twice" (one nop) {progIncludes = [include "c" (equ "X" 1 >> equ "X" 2)]}
        , refused "a constant that uses a later one" "constant" (one nop) {progIncludes = [include "c" (equ "X" ("Y" + 1) >> equ "Y" 2)]}
        , testCase "every problem is reported, not only the first" $ case link (one (jp "Nowhere" >> ld a 300 >> jp "Elsewhere")) of
            Left problems -> length problems @?= 3
            Right _ -> assertFailure "the program was accepted"
        ]

cartridge :: TestTree
cartridge =
    testGroup
        "cartridge header"
        [ testCase "logo, title, type and checksums are written" $ do
            rom <- romOf (program [section "Entry" ROM0 [nop >> jp 0x150 >> ds (0x150 - 0x104)]] [BankPlan ROM0 0 [Org 0x100 Fixed "entry", Place "Entry"]]) {progFill = 0}
            image <- either assertFailure pure (writeHeader (plainHeader "TEST") {hdrType = 0x01, hdrVersion = 2} rom)
            B.take 48 (B.drop 0x104 image) @?= logo
            bytesAt 0x134 5 image @?= [0x54, 0x45, 0x53, 0x54, 0x00]
            bytesAt 0x147 2 image @?= [0x01, 0x00] -- type, and size: 32 KiB
            bytesAt 0x14C 1 image @?= [0x02]
            -- the two checksums, worked out here as the hardware documentation states them
            let header = sum [fromIntegral (B.index image i) + 1 | i <- [0x134 .. 0x14C]] :: Int
            (fromIntegral (B.index image 0x14D) + header) .&. 0xFF @?= 0
            let total = sum [fromIntegral (B.index image i) | i <- [0 .. B.length image - 1], i /= 0x14E, i /= 0x14F] :: Int
            bytesAt 0x14E 2 image @?= [(total `div` 256) .&. 0xFF, total .&. 0xFF]
            headerChecksum image @?= B.index image 0x14D
            globalChecksum image @?= total .&. 0xFFFF
        , testCase "a title that is too long is refused" (assertLeft "is longer than" (writeHeader (plainHeader "SEVENTEEN LETTERS") (B.replicate 0x8000 0)))
        , testCase "a lower-case title is refused" (assertLeft "upper-case" (writeHeader (plainHeader "lower") (B.replicate 0x8000 0)))
        , testCase "an image of a wrong size is refused" (assertLeft "power of two" (writeHeader (plainHeader "T") (B.replicate 0x6000 0)))
        , testCase "a program that already has bytes in the header is refused" (assertLeft "reserve the header" (writeHeader (plainHeader "T") (B.concat [B.replicate 0x120 0, B.singleton 1, B.replicate 0x7EDF 0])))
        , testCase "a header reserved with a fill value other than 0 is accepted, and fully written" $ do
            rom <- romOf (program [section "Entry" ROM0 [nop >> jp 0x150 >> ds (0x150 - 0x104)]] [BankPlan ROM0 0 [Org 0x100 Fixed "entry", Place "Entry"]])
            image <- either assertFailure pure (writeHeader (plainHeader "T") rom)
            assertBool "no fill value is left in the header" (B.take 48 (B.drop 0x104 image) == logo && bytesAt 0x134 3 image == [0x54, 0x00, 0x00])
        ]
  where
    assertLeft fragment result = case result of
        Left why -> assertBool why (fragment `isInfixOf` why)
        Right _ -> assertFailure "accepted"

reports :: TestTree
reports =
    testGroup
        "reports"
        [ testCase "the symbol file lists labels as bank:address" $ do
            linked <- linkedOf
            assertBool (symbolFile linked) ("00:0001 Start.loop" `isInfixOf` symbolFile linked && "01:4000 Data" `isInfixOf` symbolFile linked)
        , testCase "an address leads to its section, label and source line" $ do
            linked <- linkedOf
            case findAddress linked 0 0x0002 of
                Just (Found sec (Just st) (Just (sym, distance))) -> do
                    psName sec @?= "Code"
                    (symName sym, distance) @?= ("Start.loop", 1)
                    let Loc file line = stmtLoc (stStmt st)
                    assertBool file ("test/Main.hs" `isInfixOf` file && line > 0)
                other -> assertFailure ("not found: " ++ show (fmap (psName . foundSection) other))
        , testCase "an address outside every section is not found" $ do
            linked <- linkedOf
            fmap (psName . foundSection) (findAddress linked 0 0x2000) @?= Nothing
        , testCase "addresses are read as bank:address or as file offsets" $ do
            parseAddress "01:4010" @?= Just (1, 0x4010)
            parseAddress "0x4010" @?= Just (1, 0x4010)
            parseAddress "0x0150" @?= Just (0, 0x0150)
            parseAddress "nonsense" @?= Nothing
            fileOffset 3 0x6A12 @?= 0xEA12
            offsetAddress 0xEA12 @?= (3, 0x6A12)
        , testCase "the map lists sections and the bytes outside them" $ do
            linked <- linkedOf
            assertBool (mapFile linked) ("\"Code\"" `isInfixOf` mapFile linked && "no section" `isInfixOf` mapFile linked)
        ]
  where
    linkedOf = case link (program [section "Code" ROM0 [label "Start" >> nop >> label ".loop" >> jp ".loop"], section "Table" ROMX [label "Data" >> db [1, 2]]] [BankPlan ROM0 0 [Place "Code"], BankPlan ROMX 1 [Place "Table"]]) of
        Right linked -> pure linked
        Left problems -> assertFailure (unlines (map renderDiag problems))
