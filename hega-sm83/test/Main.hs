{-# LANGUAGE OverloadedLists #-}
{-# LANGUAGE OverloadedStrings #-}

-- | Tests of the generic SM83 modules: expressions, character maps, instruction encoding and its errors.
module Main (main) where

import Data.Either (isLeft)
import Data.List (isInfixOf)
import Data.Map.Strict qualified as Map
import Numeric (showHex)
import Opcodes
import SM83.Asm
import SM83.Encode
import SM83.Expr
import SM83.Size (instrSize)
import SM83.Types
import System.Environment (lookupEnv)
import Test.Tasty
import Test.Tasty.HUnit
import Prelude hiding (and, or)

env :: Env
env = constantsOnly (Map.fromList [("TEN", 10), ("PORT", 0xFF40), ("FAR", 0x4000)]) (Map.fromList [("A", 1), ("AB", 7), ("B", 2)])

-- | The bytes of the one instruction written in an 'Asm' block, placed at address $0100.
bytesOf :: Asm () -> Either String [Int]
bytesOf block = case statements block of
    [Stmt _ _ (Op i)] -> do
        pieces <- encode i
        concat <$> mapM (pieceBytes (eval env) (0x100 + toInteger (encodedSize pieces))) pieces
    other -> Left ("expected one instruction, got " ++ show (length other) ++ " statements")

encodes :: String -> Asm () -> [Int] -> TestTree
encodes name block expected = testCase name (bytesOf block @?= Right expected)

refuses :: String -> Asm () -> String -> TestTree
refuses name block fragment = testCase name $ case bytesOf block of
    Left why -> assertBool ("message was: " ++ why) (fragment `isInfixOf` why)
    Right bytes -> assertFailure ("accepted, as " ++ show bytes)

-- | The bytes the encoder gives for an instruction at 'origin'.
encoded :: Instr -> Either String [Int]
encoded i = do
    pieces <- encode i
    concat <$> mapM (pieceBytes (eval env) (origin + toInteger (encodedSize pieces))) pieces

hexBytes :: [Int] -> String
hexBytes = unwords . map (\v -> (if v < 16 then "0" else "") ++ showHex v "")

-- | All 500 instructions against the table of "Opcodes".
allOpcodes :: TestTree
allOpcodes =
    testGroup
        "every SM83 instruction"
        [ testCase "the table holds 244 instructions without prefix and 256 with the prefix $CB" $ do
            length [() | e <- entries, take 1 (entryBytes e) /= [0xCB]] @?= 244
            length [() | e <- entries, take 1 (entryBytes e) == [0xCB]] @?= 256
        , testCase "every first byte is an instruction, the prefix, or one of the eleven missing ones" $
            [b | b <- [0 .. 255], b `notElem` (0xCB : missing ++ [head (entryBytes e) | e <- entries])] @?= []
        , testCase "the encoder gives the bytes of the table for each of them" $
            [entryText e ++ ": " ++ either id hexBytes (encoded (entryInstr e)) ++ ", expected " ++ hexBytes (entryBytes e) | e <- entries, encoded (entryInstr e) /= Right (entryBytes e)] @?= []
        , testCase "no two instructions have the same bytes" $
            length (Map.fromList [(entryBytes e, ()) | e <- entries]) @?= 500
        , testCase "SM83.Size gives the same size, worked out on its own" $
            [entryText e | e <- entries, instrSize (entryInstr e) /= Right (length (entryBytes e))] @?= []
        ]

-- | An instruction given as data.
instruction :: Mnemonic -> [Operand] -> Asm ()
instruction m xs = Asm (\k -> ((), Stmt (Loc "test" 0) [] (Op (Instr m xs)) : k))

-- | Other ways to write an instruction, and operands at their limits.
otherForms :: TestTree
otherForms =
    testGroup
        "other forms and limits"
        [ encodes "arithmetic on A may leave A out" (instruction AND [0x0F]) [0xE6, 0x0F]
        , encodes "arithmetic on A may leave A out, with a register" (instruction XOR [Reg8 RegB]) [0xA8]
        , encodes "ldh [$FF00 + c] a" (ldh [0xFF00 + c] a) [0xE2]
        , encodes "ld hl (sp - 2)" (ld hl (sp - 2)) [0xF8, 0xFE]
        , encodes "add sp -3" (add sp (-3)) [0xE8, 0xFD]
        , encodes "add sp 127" (add sp 127) [0xE8, 0x7F]
        , refuses "add sp 128: the distance is signed" (add sp 128) "not a distance of -128 to 127"
        , refuses "ld hl (sp + 200)" (ld hl (sp + 200)) "not a distance of -128 to 127"
        , refuses "ld hl (sp - 129)" (ld hl (sp - 129)) "not a distance of -128 to 127"
        , encodes "jr to itself" (jr 0x100) [0x18, 0xFE]
        , encodes "jr as far forward as it reaches" (jr 0x181) [0x18, 0x7F]
        , encodes "jr as far backward as it reaches" (jr 0x082) [0x18, 0x80]
        , encodes "ldh at the first address of the page" (ldh a [0xFF00]) [0xF0, 0x00]
        , encodes "ldh at the last address of the page" (ldh [0xFFFF] a) [0xE0, 0xFF]
        , encodes "a byte may be written as a negative number" (ld b (-128)) [0x06, 0x80]
        , encodes "a word may be written as a negative number" (ld bc (-1)) [0x01, 0xFF, 0xFF]
        , encodes "rst to the last vector" (rst 0x38) [0xFF]
        , refuses "ld [hl] [hl] is the byte of halt, and is not a load" (ld [hl] [hl]) "not an SM83 instruction"
        , refuses "ld bc de" (ld bc de) "not an SM83 instruction"
        , refuses "ld sp bc" (ld sp bc) "not an SM83 instruction"
        , refuses "ld b [bc]" (ld b [bc]) "not an SM83 instruction"
        , refuses "ld [de] b" (ld [de] b) "not an SM83 instruction"
        , refuses "add hl af" (add hl af) "not an SM83 instruction"
        , refuses "pop sp" (pop sp) "not an SM83 instruction"
        , refuses "inc af" (inc af) "not an SM83 instruction"
        , refuses "jp bc" (jp bc) "not an SM83 instruction"
        , refuses "jp nz hl" (jp nz hl) "not an SM83 instruction"
        , refuses "swap bc" (swap bc) "not an SM83 instruction"
        , refuses "bit -1" (bit (-1) a) "bit number"
        , refuses "rst above the last vector" (rst 0x40) "rst"
        , refuses "ldh one past the page" (ldh a [0x10000]) "outside $FF00-$FFFF"
        , testCase "SM83.Size knows the other forms too" $
            map instrSize [Instr AND [Lit 0x0F], Instr XOR [Reg8 RegB], Instr LDH [Mem (Bin Add (Lit 0xFF00) (Reg8 RegC)), Reg8 RegA], Instr LD [Reg16 RegHL, Bin Sub (Reg16 RegSP) (Lit 2)]]
                @?= [Right 2, Right 1, Right 1, Right 2]
        , testCase "SM83.Size refuses what the encoder refuses" $
            [show i | i <- refusedInstrs, either (const False) (const True) (instrSize i) || either (const False) (const True) (encode i)] @?= []
        ]
  where
    refusedInstrs =
        [ Instr LD [Mem (Reg16 RegHL), Mem (Reg16 RegHL)]
        , Instr LD [Reg16 RegBC, Reg16 RegDE]
        , Instr LD [Reg8 RegB, Mem (Reg16 RegBC)]
        , Instr ADD [Reg16 RegHL, Reg16 RegAF]
        , Instr POP [Reg16 RegSP]
        , Instr INC [Reg16 RegAF]
        , Instr JP [Reg16 RegBC]
        , Instr SWAP [Reg16 RegBC]
        , Instr NOP [Reg8 RegA]
        , Instr RET [Lit 1]
        ]

-- | With HEGA_DUMP_OPCODES=FOLDER, write the table as an RGBDS source file and as bytes, and stop: assembling
-- the first with RGBDS must give the second. That checks the table against an assembler that is not this one.
-- Each instruction is at a multiple of 4 from 'origin', followed by bytes $EE up to the next one.
dump :: FilePath -> IO ()
dump folder = do
    writeFile (folder ++ "/opcodes.asm") (unlines ("SECTION \"all\", ROM0[$0100]" : concat [["    " ++ entryText e, "    ds " ++ show (4 - length (entryBytes e)) ++ ", $EE"] | e <- entries]))
    writeFile (folder ++ "/opcodes.hex") (unlines [hexBytes (take 4 (entryBytes e ++ repeat 0xEE)) ++ " | " ++ entryText e | e <- entries])
    putStrLn ("wrote " ++ show (length entries) ++ " instructions to " ++ folder)

main :: IO ()
main = do
    wanted <- lookupEnv "HEGA_DUMP_OPCODES"
    case wanted of
        Just folder -> dump folder
        Nothing -> tests

tests :: IO ()
tests =
    defaultMain $
        testGroup
            "hega-sm83"
            [ allOpcodes
            , otherForms
            , testGroup
                "expressions"
                [ testCase "arithmetic and constants" (eval env ("TEN" * 3 + 2 - 1) @?= Right 31)
                , testCase "shift and or" (eval env (1 .<<. 7 .|. 1) @?= Right 0x81)
                , testCase "xor" (eval env (0xF0 .^. 0xFF) @?= Right 0x0F)
                , testCase "comparisons give 1 or 0" (map (eval env) ["TEN" .==. 10, "TEN" .!=. 10] @?= [Right 1, Right 0])
                , testCase "high and low" (map (eval env) [high "PORT", low "PORT"] @?= [Right 0xFF, Right 0x40])
                , testCase "negative numbers" (eval env (negate "TEN") @?= Right (-10))
                , testCase "unknown name" (assertBool "" (isLeft (eval env "NOPE")))
                , testCase "a local label takes the name of its scope" (qualify "Routine" ".loop" @?= "Routine.loop")
                , testCase "a global label keeps its name" (qualify "Routine" "Other" @?= "Other")
                ]
            , testGroup
                "character map"
                [ testCase "the longest entry wins" (encodeText (envChars env) "ABB" @?= Right [7, 2])
                , testCase "a character without entry is an error" (assertBool "" (isLeft (encodeText (envChars env) "AZ")))
                ]
            , testGroup
                "encoding"
                [ encodes "nop" nop [0x00]
                , encodes "ld b c" (ld b c) [0x41]
                , encodes "ld a [hl]" (ld a [hl]) [0x7E]
                , encodes "ld [hl] 5" (ld [hl] 5) [0x36, 0x05]
                , encodes "ld a [hli]" (ld a [hli]) [0x2A]
                , encodes "ld [hld] a" (ld [hld] a) [0x32]
                , encodes "ld hl nn is little-endian" (ld hl 0x1234) [0x21, 0x34, 0x12]
                , encodes "ld a [nn]" (ld a ["FAR"]) [0xFA, 0x00, 0x40]
                , encodes "ld [nn] sp" (ld [0xC000] sp) [0x08, 0x00, 0xC0]
                , encodes "ldh [n] a stores the low byte" (ldh ["PORT"] a) [0xE0, 0x40]
                , encodes "ldh a [c]" (ldh a [c]) [0xF2]
                , encodes "add a n" (add a "TEN") [0xC6, 0x0A]
                , encodes "cp a [hl]" (cp a [hl]) [0xBE]
                , encodes "add hl de" (add hl de) [0x19]
                , encodes "inc [hl]" (inc [hl]) [0x34]
                , encodes "dec bc" (dec bc) [0x0B]
                , encodes "push af" (push af) [0xF5]
                , encodes "jp nn" (jp 0x0150) [0xC3, 0x50, 0x01]
                , encodes "jp hl" (jp hl) [0xE9]
                , encodes "jr forward" (jr 0x110) [0x18, 0x0E]
                , encodes "jr backward" (jr nz 0x100) [0x20, 0xFE]
                , encodes "the condition c" (jr c 0x102) [0x38, 0x00]
                , encodes "call nz" (call nz 0x2000) [0xC4, 0x00, 0x20]
                , encodes "ret c" (ret c) [0xD8]
                , encodes "rst" (rst 0x28) [0xEF]
                , encodes "bit 7 h" (bit 7 h) [0xCB, 0x7C]
                , encodes "set 0 [hl]" (set 0 [hl]) [0xCB, 0xC6]
                , encodes "swap a" (swap a) [0xCB, 0x37]
                , encodes "stop is two bytes" stop [0x10, 0x00]
                , encodes "a negative byte" (ld a (-1)) [0x3E, 0xFF]
                ]
            , testGroup
                "refused"
                [ refuses "ld [hl] [hl] does not exist" (ld [hl] [hl]) ""
                , refuses "push sp does not exist" (push sp) ""
                , refuses "a byte above 255" (ld a 256) "does not fit in a byte"
                , refuses "a byte below -128" (ld a (-129)) "does not fit in a byte"
                , refuses "a word above 65535" (ld hl 0x10000) "does not fit in 16 bits"
                , refuses "jr too far forward" (jr 0x182) "the reach is -128 to 127"
                , refuses "jr too far backward" (jr 0x081) "the reach is -128 to 127"
                , refuses "ldh outside the high page" (ldh a ["FAR"]) "outside $FF00-$FFFF"
                , refuses "rst to an address that is no vector" (rst 0x21) ""
                , refuses "bit 8" (bit 8 a) ""
                , refuses "an unknown name" (ld a "NOPE") "NOPE"
                ]
            , testGroup
                "source locations"
                [ testCase "a statement knows the file and line it was written at" $ case statements (ld a b) of
                    [Stmt (Loc file line) _ _] -> do
                        assertBool file ("test/Main.hs" `isInfixOf` file)
                        assertBool "line" (line > 0)
                    _ -> assertFailure "expected one statement"
                ]
            ]
