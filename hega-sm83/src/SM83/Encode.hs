-- | The bytes of an SM83 instruction.
--
-- 'encode' looks at the shape of the operands only and answers with 'Piece's: fixed bytes, and the places where a
-- value must be written once it is known. A linker evaluates those values and calls 'pieceBytes'. An instruction
-- has the same size whatever its values are, so sizes are known before any address is.
module SM83.Encode
    ( Piece (..)
    , encode
    , encodedSize
    , pieceSize
    , pieceBytes
    , isValue
    ) where

import SM83.Types

-- | One part of an encoded instruction.
data Piece
    = Byte Int
    -- ^ a fixed byte
    | Imm8 Operand
    -- ^ a byte: -128 to 255
    | Imm16 Operand
    -- ^ a 16-bit word, low byte first: -32768 to 65535
    | Disp8 Operand
    -- ^ a signed distance, as the stack pointer instructions take: -128 to 127
    | Rel8 Operand
    -- ^ a jump target, stored as its distance from the address after the instruction: -128 to 127
    | HighPage Operand
    -- ^ an address from $FF00 to $FFFF, stored as its low byte
    | Computed (Integer -> Either String Int) Operand
    -- ^ a byte worked out from a value (the bit number of @bit@, the vector of @rst@)

pieceSize :: Piece -> Int
pieceSize p = case p of
    Imm16 _ -> 2
    _ -> 1

-- | Size of an encoded instruction in bytes.
encodedSize :: [Piece] -> Int
encodedSize = sum . map pieceSize

-- | The bytes of a piece. @value@ gives the value of an operand; @next@ is the address after the instruction.
pieceBytes :: (Operand -> Either String Integer) -> Integer -> Piece -> Either String [Int]
pieceBytes value next p = case p of
    Byte b -> Right [b]
    Imm8 x -> do
        v <- value x
        if v < -128 || v > 255 then Left (show v ++ " does not fit in a byte") else Right [fromInteger (v `mod` 256)]
    Imm16 x -> do
        v <- value x
        if v < -32768 || v > 65535
            then Left (show v ++ " does not fit in 16 bits")
            else let w = v `mod` 65536 in Right [fromInteger (w `mod` 256), fromInteger (w `div` 256)]
    Disp8 x -> do
        v <- value x
        if v < -128 || v > 127 then Left (show v ++ " is not a distance of -128 to 127") else Right [fromInteger (v `mod` 256)]
    Rel8 x -> do
        v <- value x
        let d = v - next
        if d < -128 || d > 127
            then Left ("jr: the target is " ++ show d ++ " bytes away; the reach is -128 to 127 (use jp)")
            else Right [fromInteger (d `mod` 256)]
    HighPage x -> do
        v <- value x
        if v < 0xFF00 || v > 0xFFFF
            then Left ("ldh: address " ++ hex v ++ " is outside $FF00-$FFFF (use ld)")
            else Right [fromInteger (v - 0xFF00)]
    Computed f x -> do
        v <- value x
        b <- f v
        Right [b]
  where
    hex v = if v < 0 then show v else '$' : showHex' v
    showHex' v = let (q, r) = v `divMod` 16 in (if q > 0 then showHex' q else "") ++ ["0123456789ABCDEF" !! fromInteger r]

-- | The pieces of an instruction, or an explanation when the operands fit no SM83 instruction.
encode :: Instr -> Either String [Piece]
encode i@(Instr m xs) = case (m, xs) of
    -- no operand
    (NOP, []) -> one 0x00
    (STOP, []) -> Right [Byte 0x10, Byte 0x00]
    (HALT, []) -> one 0x76
    (DI, []) -> one 0xF3
    (EI, []) -> one 0xFB
    (RLCA, []) -> one 0x07
    (RRCA, []) -> one 0x0F
    (RLA, []) -> one 0x17
    (RRA, []) -> one 0x1F
    (DAA, []) -> one 0x27
    (CPL, []) -> one 0x2F
    (SCF, []) -> one 0x37
    (CCF, []) -> one 0x3F
    (RETI, []) -> one 0xD9
    (RET, []) -> one 0xC9
    (RET, [x]) | Just cc <- cond x -> one (0xC0 + 8 * cc)
    -- loads
    (LD, [x, y])
        | Just d <- r8 x, Just s <- r8 y, (d, s) /= (6, 6) -> one (0x40 + 8 * d + s)
        | Just d <- r8 x, isValue y -> Right [Byte (0x06 + 8 * d), Imm8 y]
        | Just rr <- r16 x, isValue y -> Right [Byte (0x01 + 16 * rr), Imm16 y]
        | x == Mem (Reg16 RegBC), y == regA -> one 0x02
        | x == Mem (Reg16 RegDE), y == regA -> one 0x12
        | x == Mem (Reg16 RegHLI), y == regA -> one 0x22
        | x == Mem (Reg16 RegHLD), y == regA -> one 0x32
        | x == regA, y == Mem (Reg16 RegBC) -> one 0x0A
        | x == regA, y == Mem (Reg16 RegDE) -> one 0x1A
        | x == regA, y == Mem (Reg16 RegHLI) -> one 0x2A
        | x == regA, y == Mem (Reg16 RegHLD) -> one 0x3A
        | Mem a <- x, isValue a, y == regA -> Right [Byte 0xEA, Imm16 a]
        | x == regA, Mem a <- y, isValue a -> Right [Byte 0xFA, Imm16 a]
        | Mem a <- x, isValue a, y == Reg16 RegSP -> Right [Byte 0x08, Imm16 a]
        | x == Reg16 RegSP, y == Reg16 RegHL -> one 0xF9
        | x == Reg16 RegHL, Just e <- spOffset y -> Right [Byte 0xF8, Disp8 e]
    (LDH, [x, y])
        | x == regA, isHighC y -> one 0xF2
        | isHighC x, y == regA -> one 0xE2
        | x == regA, Mem a <- y, isValue a -> Right [Byte 0xF0, HighPage a]
        | Mem a <- x, isValue a, y == regA -> Right [Byte 0xE0, HighPage a]
    (PUSH, [x]) | Just rr <- stack16 x -> one (0xC5 + 16 * rr)
    (POP, [x]) | Just rr <- stack16 x -> one (0xC1 + 16 * rr)
    -- arithmetic and logic
    (INC, [x])
        | Just r <- r8 x -> one (0x04 + 8 * r)
        | Just rr <- r16 x -> one (0x03 + 16 * rr)
    (DEC, [x])
        | Just r <- r8 x -> one (0x05 + 8 * r)
        | Just rr <- r16 x -> one (0x0B + 16 * rr)
    (ADD, [x, y])
        | x == Reg16 RegHL, Just rr <- r16 y -> one (0x09 + 16 * rr)
        | x == Reg16 RegSP, isValue y -> Right [Byte 0xE8, Disp8 y]
    (_, [x, y]) | Just o <- alu m, x == regA -> aluWith o y
    (_, [y]) | Just o <- alu m -> aluWith o y
    -- jumps
    (JP, [x])
        | x == Reg16 RegHL -> one 0xE9
        | isValue x -> Right [Byte 0xC3, Imm16 x]
    (JP, [c, x]) | Just cc <- cond c, isValue x -> Right [Byte (0xC2 + 8 * cc), Imm16 x]
    (JR, [x]) | isValue x -> Right [Byte 0x18, Rel8 x]
    (JR, [c, x]) | Just cc <- cond c, isValue x -> Right [Byte (0x20 + 8 * cc), Rel8 x]
    (CALL, [x]) | isValue x -> Right [Byte 0xCD, Imm16 x]
    (CALL, [c, x]) | Just cc <- cond c, isValue x -> Right [Byte (0xC4 + 8 * cc), Imm16 x]
    (RST, [x]) | isValue x -> Right [Computed vector x]
    -- rotations, shifts and bits (prefix $CB)
    (_, [x]) | Just o <- shift m, Just r <- r8 x -> Right [Byte 0xCB, Byte (8 * o + r)]
    (_, [n, x]) | Just o <- bitOp m, isValue n, Just r <- r8 x -> Right [Byte 0xCB, Computed (bitNumber (o + r)) n]
    _ -> Left ("not an SM83 instruction: " ++ show i)
  where
    one b = Right [Byte b]
    regA = Reg8 RegA
    aluWith o y
        | Just s <- r8 y = one (0x80 + 8 * o + s)
        | isValue y = Right [Byte (0xC6 + 8 * o), Imm8 y]
        | otherwise = Left ("not an SM83 instruction: " ++ show i)
    vector v
        | v >= 0 && v <= 0x38 && v `mod` 8 == 0 = Right (0xC7 + fromInteger v)
        | otherwise = Left ("rst: " ++ show v ++ " is not one of $00, $08, ... $38")
    bitNumber base v
        | v >= 0 && v <= 7 = Right (base + 8 * fromInteger v)
        | otherwise = Left ("bit number " ++ show v ++ " is not 0 to 7")

-- | B C D E H L [HL] A, in the order of the opcode tables.
r8 :: Operand -> Maybe Int
r8 x = case x of
    Reg8 RegB -> Just 0
    Reg8 RegC -> Just 1
    Reg8 RegD -> Just 2
    Reg8 RegE -> Just 3
    Reg8 RegH -> Just 4
    Reg8 RegL -> Just 5
    Mem (Reg16 RegHL) -> Just 6
    Reg8 RegA -> Just 7
    _ -> Nothing

r16 :: Operand -> Maybe Int
r16 x = case x of
    Reg16 RegBC -> Just 0
    Reg16 RegDE -> Just 1
    Reg16 RegHL -> Just 2
    Reg16 RegSP -> Just 3
    _ -> Nothing

stack16 :: Operand -> Maybe Int
stack16 x = case x of
    Reg16 RegBC -> Just 0
    Reg16 RegDE -> Just 1
    Reg16 RegHL -> Just 2
    Reg16 RegAF -> Just 3
    _ -> Nothing

-- | The carry condition is written with the register @c@.
cond :: Operand -> Maybe Int
cond x = case x of
    Cond CondNZ -> Just 0
    Cond CondZ -> Just 1
    Cond CondNC -> Just 2
    Reg8 RegC -> Just 3
    _ -> Nothing

alu :: Mnemonic -> Maybe Int
alu m = lookup m (zip [ADD, ADC, SUB, SBC, AND, XOR, OR, CP] [0 ..])

shift :: Mnemonic -> Maybe Int
shift m = lookup m (zip [RLC, RRC, RL, RR, SLA, SRA, SWAP, SRL] [0 ..])

bitOp :: Mnemonic -> Maybe Int
bitOp m = lookup m [(BIT, 0x40), (RES, 0x80), (SET, 0xC0)]

-- | @[c]@, or @[$FF00 + c]@.
isHighC :: Operand -> Bool
isHighC x = case x of
    Mem (Reg8 RegC) -> True
    Mem (Bin Add (Lit 0xFF00) (Reg8 RegC)) -> True
    _ -> False

-- | @sp + n@ or @sp - n@, as in @ld hl (sp + 4)@.
spOffset :: Operand -> Maybe Operand
spOffset x = case x of
    Bin Add (Reg16 RegSP) n | isValue n -> Just n
    Bin Sub (Reg16 RegSP) n | isValue n -> Just (Neg n)
    _ -> Nothing

-- | A number, a name or an expression: not a register, a condition or a memory access.
isValue :: Operand -> Bool
isValue x = case x of
    Lit _ -> True
    Sym _ -> True
    Chr _ -> True
    Bin _ p q -> isValue p && isValue q
    Neg y -> isValue y
    Fn _ y -> isValue y
    Here -> True
    _ -> False
