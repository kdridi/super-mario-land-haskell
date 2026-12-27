{-# LANGUAGE TypeFamilies #-}
-- | The data model of the assembler DSL: operands, instructions, statements, sections and source files.
-- Everything here is plain data: a routine of the game is a list of 'Stmt' that a program can inspect or rewrite
-- before it is encoded (see "SM83.Encode").
module SM83.Types where

import Data.String (IsString (..))
import qualified GHC.Exts as Exts

data Reg8 = RegA | RegB | RegC | RegD | RegE | RegH | RegL
    deriving (Eq, Show)

-- | 'RegHLI' and 'RegHLD' only make sense inside 'Mem': @[hli]@ is @[hl+]@, @[hld]@ is @[hl-]@.
data Reg16 = RegBC | RegDE | RegHL | RegSP | RegAF | RegHLI | RegHLD
    deriving (Eq, Show)

-- | Branch conditions. The carry condition has no constructor: it is written with the register @c@, as in assembly.
data Cond = CondNZ | CondZ | CondNC
    deriving (Eq, Show)

data BinOp = Add | Sub | Mul | Shl | BitOr | BitXor | Equal | NotEqual
    deriving (Eq, Show)

data Func = High | Low | Bank
    deriving (Eq, Show)

-- | One operand of an instruction, or one value of a data statement.
data Operand
    = Reg8 Reg8
    | Reg16 Reg16
    | Cond Cond
    | Mem Operand                   -- ^ @[x]@: the byte at address x
    | Lit Integer                   -- ^ a number
    | Sym String                    -- ^ a label or a named constant; @.name@ is local to the last global label
    | Str String                    -- ^ text, encoded by the character map
    | Chr Char                      -- ^ one character, encoded by the character map
    | Bin BinOp Operand Operand
    | Neg Operand
    | Fn Func Operand               -- ^ HIGH(x), LOW(x), BANK(x)
    | Here                          -- ^ the address of the current statement
    deriving (Eq, Show)

-- | Numbers and arithmetic are written as in Haskell: @wObjSlots + 2 * OBJ_SLOT_SIZE@.
instance Num Operand where
    fromInteger = Lit
    (+) = Bin Add
    (-) = Bin Sub
    (*) = Bin Mul
    negate (Lit n) = Lit (negate n)
    negate x = Neg x
    abs = error "abs: not an assembler operation"
    signum = error "signum: not an assembler operation"

-- | A string literal in operand position is a label name: @jr z ".next"@, @jp "PlayerButtons.edges"@.
-- Text is written @str "GAME OVER"@.
instance IsString Operand where
    fromString = Sym

-- | A list literal in operand position is a memory access: @ld a [hl]@, @ldh [hObjY] a@.
instance Exts.IsList Operand where
    type Item Operand = Operand
    fromList [x] = Mem x
    fromList xs = error ("a memory operand holds one address, not " ++ show (length xs))
    toList (Mem x) = [x]
    toList _ = []

data Mnemonic
    = LD | LDH | PUSH | POP
    | ADD | ADC | SUB | SBC | AND | XOR | OR | CP | INC | DEC
    | RLCA | RRCA | RLA | RRA | DAA | CPL | SCF | CCF
    | JP | JR | CALL | RET | RETI | RST
    | NOP | HALT | STOP | DI | EI
    | RLC | RRC | RL | RR | SLA | SRA | SWAP | SRL | BIT | RES | SET
    deriving (Eq, Show, Enum, Bounded)

-- | One SM83 instruction.
data Instr = Instr Mnemonic [Operand]
    deriving (Eq, Show)

-- | Where a statement was written: Haskell file and line.
data Loc = Loc FilePath Int
    deriving (Eq, Show)

data Item
    = Op Instr
    | Label String                  -- ^ @Name@ (global) or @.name@ (local)
    | Db [Operand]                  -- ^ bytes and texts; without a value, one reserved byte
    | Dw [Operand]                  -- ^ 16-bit words, low byte first; without a value, two reserved bytes
    | Ds Operand (Maybe Operand)    -- ^ size, fill value
    | Assert Operand String         -- ^ condition that must hold, and what to say when it does not
    | Equ String Operand            -- ^ named constant
    | Charmap String Operand
    deriving (Eq, Show)

-- | 'stmtLoc' is where the statement was written; 'stmtCallers' lists, innermost first, the places that called the
-- function it was written in, when that function is one that stands for a macro (it has a HasCallStack constraint).
data Stmt = Stmt {stmtLoc :: Loc, stmtCallers :: [Loc], stmtItem :: Item}
    deriving (Eq, Show)

data Region = ROM0 | ROMX | WRAM0 | WRAMX | HRAM
    deriving (Eq, Show)

-- | A named part of the image. The placement given to the linker decides where the ROM sections go; RAM sections
-- carry their address. The regions are those of the Game Boy memory map.
data Section = Section
    { secName :: String
    , secRegion :: Region
    , secAddress :: Maybe Integer
    , secBody :: [Stmt]
    }
    deriving (Eq, Show)

-- | One module of the game: constants of its own, then its sections.
data Source = Source
    { srcPath :: FilePath           -- ^ short name of the module, used in reports
    , srcConstants :: [Stmt]
    , srcSections :: [Section]
    }
    deriving (Eq, Show)

-- | A group of named constants shared by every module (and by the data converted from assets).
data Include = Include
    { incPath :: FilePath
    , incBody :: [Stmt]
    }
    deriving (Eq, Show)
