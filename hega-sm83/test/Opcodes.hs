-- | Every instruction of the SM83, from the structure of its opcode.
--
-- This table is written without looking at the encoder: it goes from the opcode byte to the instruction, the way
-- the processor decodes it (two bits of group, three bits @y@, three bits @z@), where the encoder goes from the
-- instruction to the bytes. Each entry carries the bytes, the instruction as data, and the same instruction in
-- RGBDS syntax, so that the table itself can be checked by assembling that text with RGBDS (see docs/construire.md).
--
-- Operands that are numbers have fixed values: 'n8', 'n16', a jump of 'e8' bytes, the address 'page'.
module Opcodes
    ( Entry (..)
    , origin
    , entries
    , missing
    ) where

import Data.Bits (shiftR, (.&.))
import Data.Maybe (mapMaybe)
import Numeric (showHex)
import SM83.Types

data Entry = Entry
    { entryBytes :: [Int]
    , entryInstr :: Instr
    , entryText :: String
    -- ^ RGBDS syntax
    }

-- | The address the instruction is assembled at: jumps are relative to it.
origin :: Integer
origin = 0x0100

n8, n16, e8, page :: Integer
n8 = 0x5A
n16 = 0x1234
e8 = 0x10
page = 0xFF80 + 0x05

-- | The eleven bytes that are no instruction, and the prefix byte.
missing :: [Int]
missing = [0xD3, 0xDB, 0xDD, 0xE3, 0xE4, 0xEB, 0xEC, 0xED, 0xF4, 0xFC, 0xFD]

entries :: [Entry]
entries = mapMaybe plain [0 .. 255] ++ map prefixed [0 .. 255]

hex :: Integer -> String
hex v = '$' : showHex v ""

-- | The eight places of a byte, in opcode order.
r :: Int -> (Operand, String)
r i = [(Reg8 RegB, "b"), (Reg8 RegC, "c"), (Reg8 RegD, "d"), (Reg8 RegE, "e"), (Reg8 RegH, "h"), (Reg8 RegL, "l"), (Mem (Reg16 RegHL), "[hl]"), (Reg8 RegA, "a")] !! i

-- | Register pairs, for loads and arithmetic.
rp :: Int -> (Operand, String)
rp i = [(Reg16 RegBC, "bc"), (Reg16 RegDE, "de"), (Reg16 RegHL, "hl"), (Reg16 RegSP, "sp")] !! i

-- | Register pairs, for the stack.
rp2 :: Int -> (Operand, String)
rp2 i = [(Reg16 RegBC, "bc"), (Reg16 RegDE, "de"), (Reg16 RegHL, "hl"), (Reg16 RegAF, "af")] !! i

-- | Conditions. The carry condition is written like the register C.
cc :: Int -> (Operand, String)
cc i = [(Cond CondNZ, "nz"), (Cond CondZ, "z"), (Cond CondNC, "nc"), (Reg8 RegC, "c")] !! i

alu :: Int -> (Mnemonic, String)
alu i = [(ADD, "add"), (ADC, "adc"), (SUB, "sub"), (SBC, "sbc"), (AND, "and"), (XOR, "xor"), (OR, "or"), (CP, "cp")] !! i

rot :: Int -> (Mnemonic, String)
rot i = [(RLC, "rlc"), (RRC, "rrc"), (RL, "rl"), (RR, "rr"), (SLA, "sla"), (SRA, "sra"), (SWAP, "swap"), (SRL, "srl")] !! i

-- | Memory through a register pair, for loads of A.
through :: Int -> (Operand, String)
through i = [(Mem (Reg16 RegBC), "[bc]"), (Mem (Reg16 RegDE), "[de]"), (Mem (Reg16 RegHLI), "[hli]"), (Mem (Reg16 RegHLD), "[hld]")] !! i

a :: (Operand, String)
a = (Reg8 RegA, "a")

low8, high8 :: Integer -> Int
low8 v = fromInteger (v .&. 0xFF)
high8 v = fromInteger (v `shiftR` 8)

-- | An instruction without prefix, or nothing for the bytes that are none.
plain :: Int -> Maybe Entry
plain op
    | op `elem` missing || op == 0xCB = Nothing
    | otherwise = Just $ case (x, z) of
        (0, 0) -> case y of
            0 -> none NOP "nop"
            1 -> two LD "ld" (Mem (Lit n16), "[" ++ hex n16 ++ "]") (Reg16 RegSP, "sp") word
            2 -> Entry [op, 0x00] (Instr STOP []) "stop"
            3 -> one JR "jr" target relative
            _ -> two JR "jr" (cc (y - 4)) target relative
        (0, 1)
            | q == 0 -> two LD "ld" (rp p) (Lit n16, hex n16) word
            | otherwise -> two ADD "add" (rp 2) (rp p) []
        (0, 2)
            | q == 0 -> two LD "ld" (through p) a []
            | otherwise -> two LD "ld" a (through p) []
        (0, 3) -> one (if q == 0 then INC else DEC) (if q == 0 then "inc" else "dec") (rp p) []
        (0, 4) -> one INC "inc" (r y) []
        (0, 5) -> one DEC "dec" (r y) []
        (0, 6) -> two LD "ld" (r y) (Lit n8, hex n8) byte
        (0, _) -> [none RLCA "rlca", none RRCA "rrca", none RLA "rla", none RRA "rra", none DAA "daa", none CPL "cpl", none SCF "scf", none CCF "ccf"] !! y
        (1, _)
            | op == 0x76 -> none HALT "halt"
            | otherwise -> two LD "ld" (r y) (r z) []
        (2, _) -> let (m, name) = alu y in two m name a (r z) []
        (_, 0) -> case y of
            4 -> two LDH "ldh" (Mem (Lit page), "[" ++ hex page ++ "]") a [low8 page]
            5 -> two ADD "add" (rp 3) (Lit n8, hex n8) byte
            6 -> two LDH "ldh" a (Mem (Lit page), "[" ++ hex page ++ "]") [low8 page]
            7 -> two LD "ld" (rp 2) (Bin Add (Reg16 RegSP) (Lit n8), "sp + " ++ hex n8) byte
            _ -> one RET "ret" (cc y) []
        (_, 1)
            | q == 0 -> one POP "pop" (rp2 p) []
            | otherwise -> [none RET "ret", none RETI "reti", one JP "jp" (rp 2) [], two LD "ld" (rp 3) (rp 2) []] !! p
        (_, 2) -> case y of
            4 -> two LDH "ldh" (Mem (Reg8 RegC), "[c]") a []
            5 -> two LD "ld" (Mem (Lit n16), "[" ++ hex n16 ++ "]") a word
            6 -> two LDH "ldh" a (Mem (Reg8 RegC), "[c]") []
            7 -> two LD "ld" a (Mem (Lit n16), "[" ++ hex n16 ++ "]") word
            _ -> two JP "jp" (cc y) (Lit n16, hex n16) word
        (_, 3) -> case y of
            0 -> one JP "jp" (Lit n16, hex n16) word
            6 -> none DI "di"
            _ -> none EI "ei"
        (_, 4) -> two CALL "call" (cc y) (Lit n16, hex n16) word
        (_, 5)
            | q == 0 -> one PUSH "push" (rp2 p) []
            | otherwise -> one CALL "call" (Lit n16, hex n16) word
        (_, 6) -> let (m, name) = alu y in two m name a (Lit n8, hex n8) byte
        _ -> one RST "rst" (Lit (toInteger (8 * y)), hex (toInteger (8 * y))) []
  where
    x = op `shiftR` 6
    y = (op `shiftR` 3) .&. 7
    z = op .&. 7
    p = y `shiftR` 1
    q = y .&. 1
    byte = [low8 n8]
    word = [low8 n16, high8 n16]
    -- a jump lands e8 bytes after the two bytes of the instruction
    target = (Lit (origin + 2 + e8), "@ + " ++ show (2 + e8))
    relative = [fromInteger e8]
    none m name = Entry [op] (Instr m []) name
    one m name (o, text) rest = Entry (op : rest) (Instr m [o]) (name ++ " " ++ text)
    two m name (o1, t1) (o2, t2) rest = Entry (op : rest) (Instr m [o1, o2]) (name ++ " " ++ t1 ++ ", " ++ t2)

-- | An instruction with the prefix $CB.
prefixed :: Int -> Entry
prefixed op = case x of
    0 -> let (m, name) = rot y in Entry [0xCB, op] (Instr m [fst (r z)]) (name ++ " " ++ snd (r z))
    _ ->
        let (m, name) = [(BIT, "bit"), (RES, "res"), (SET, "set")] !! (x - 1)
         in Entry [0xCB, op] (Instr m [Lit (toInteger y), fst (r z)]) (name ++ " " ++ show y ++ ", " ++ snd (r z))
  where
    x = op `shiftR` 6
    y = (op `shiftR` 3) .&. 7
    z = op .&. 7
