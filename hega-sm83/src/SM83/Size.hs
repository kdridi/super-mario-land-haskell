-- | How many bytes an instruction occupies, worked out from the shape of its operands alone.
--
-- The encoder ("SM83.Encode") does not use this module, and this module does not use the encoder: they are two
-- descriptions of the same instruction set, written apart, and a build may ask both and stop when they disagree.
module SM83.Size
    ( instrSize
    ) where

import SM83.Types

-- | Size of an instruction, or an explanation when the operands fit no SM83 instruction.
instrSize :: Instr -> Either String Int
instrSize i@(Instr m xs) = case (m, xs) of
    (STOP, []) -> Right 2
    (_, []) | m `elem` [NOP, RLCA, RRCA, RLA, RRA, DAA, CPL, SCF, CCF, HALT, DI, EI, RETI, RET] -> Right 1
    (RET, [x]) | isCond x -> Right 1
    (RST, [x]) | isValue x -> Right 1
    (PUSH, [Reg16 r]) | r `elem` [RegBC, RegDE, RegHL, RegAF] -> Right 1
    (POP, [Reg16 r]) | r `elem` [RegBC, RegDE, RegHL, RegAF] -> Right 1
    (_, [x]) | m `elem` [INC, DEC], isReg8OrHL x || isPair x -> Right 1
    (_, [x]) | m `elem` [RLC, RRC, RL, RR, SLA, SRA, SWAP, SRL], isReg8OrHL x -> Right 2
    (_, [n, x]) | m `elem` [BIT, RES, SET], isValue n, isReg8OrHL x -> Right 2
    (ADD, [Reg16 RegHL, x]) | isPair x -> Right 1
    (ADD, [Reg16 RegSP, x]) | isValue x -> Right 2
    (_, [Reg8 RegA, x])
        | m `elem` alu, isReg8OrHL x -> Right 1
        | m `elem` alu, isValue x -> Right 2
    (_, [x])
        | m `elem` alu, isReg8OrHL x -> Right 1
        | m `elem` alu, isValue x -> Right 2
    (JP, [Reg16 RegHL]) -> Right 1
    (JP, [x]) | isValue x -> Right 3
    (JP, [cc, x]) | isCond cc, isValue x -> Right 3
    (JR, [x]) | isValue x -> Right 2
    (JR, [cc, x]) | isCond cc, isValue x -> Right 2
    (CALL, [x]) | isValue x -> Right 3
    (CALL, [cc, x]) | isCond cc, isValue x -> Right 3
    (LDH, [Reg8 RegA, x]) | isHighC x -> Right 1
    (LDH, [x, Reg8 RegA]) | isHighC x -> Right 1
    (LDH, [Reg8 RegA, Mem x]) | isValue x -> Right 2
    (LDH, [Mem x, Reg8 RegA]) | isValue x -> Right 2
    (LD, [x, y])
        | isReg8OrHL x, isReg8OrHL y, (x, y) /= (memHL, memHL) -> Right 1
        | isReg8OrHL x, isValue y -> Right 2
        | isPair x, isValue y -> Right 3
        | x == Reg8 RegA, isAccMem y -> Right 1
        | isAccMem x, y == Reg8 RegA -> Right 1
        | x == Reg8 RegA, isAddr y -> Right 3
        | isAddr x, y == Reg8 RegA -> Right 3
        | isAddr x, y == Reg16 RegSP -> Right 3
        | x == Reg16 RegSP, y == Reg16 RegHL -> Right 1
        | x == Reg16 RegHL, isStackOffset y -> Right 2
    _ -> Left ("not an SM83 instruction: " ++ show i)
  where
    alu = [ADD, ADC, SUB, SBC, AND, XOR, OR, CP]
    memHL = Mem (Reg16 RegHL)
    isReg8OrHL x = case x of
        Reg8 _ -> True
        Mem (Reg16 RegHL) -> True
        _ -> False
    isPair x = case x of
        Reg16 r -> r `elem` [RegBC, RegDE, RegHL, RegSP]
        _ -> False
    isCond x = case x of
        Cond _ -> True
        Reg8 RegC -> True
        _ -> False
    isAccMem x = case x of
        Mem (Reg16 r) -> r `elem` [RegBC, RegDE, RegHLI, RegHLD]
        _ -> False
    isHighC x = x `elem` [Mem (Reg8 RegC), Mem (Bin Add (Lit 0xFF00) (Reg8 RegC))]
    isStackOffset x = case x of
        Bin o (Reg16 RegSP) n -> o `elem` [Add, Sub] && isValue n
        _ -> False
    isAddr x = case x of
        Mem y -> isValue y
        _ -> False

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
