{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE TypeFamilies #-}

-- | The assembler vocabulary: one Haskell expression per SM83 instruction, written like assembly.
--
-- > ld a [hl]
-- > cp a SCR_RESTART
-- > jr nz ".decode"
-- > call RunScript
-- > ret
--
-- Each expression appends one 'Stmt' to the routine being described ('Asm'). Nothing is encoded here: the statements
-- are data, turned into bytes by "SM83.Encode" once a linker knows the value of every name.
module SM83.Asm where

import Data.Char (isDigit)
import GHC.Stack (CallStack, HasCallStack, SrcLoc (..), callStack, getCallStack)
import SM83.Types

-- * The statement writer

-- | A piece of program under construction: the statements it appends, and a result.
newtype Asm a = Asm ([Stmt] -> (a, [Stmt]))

instance Functor Asm where
    fmap f (Asm g) = Asm (\k -> let (x, k') = g k in (f x, k'))

instance Applicative Asm where
    pure x = Asm (\k -> (x, k))
    Asm f <*> Asm g = Asm (\k -> let (h, k1) = f k2; (x, k2) = g k in (h x, k1))

instance Monad Asm where
    Asm g >>= f = Asm (\k -> let (x, k1) = g k2; Asm h = f x; (y, k2) = h k in (y, k1))

-- | The statements of a piece of program, in order.
statements :: Asm a -> [Stmt]
statements (Asm g) = snd (g [])

-- | Where the calls of a call stack were written. GHC records file names relative to the folder of the package it
-- compiles; the name of that package is put in front, so that a location reads from the root of a repository in
-- which every package lives in a folder of its own name (@super-mario-land/src/Game/Player/Jump.hs@).
locsOf :: CallStack -> [Loc]
locsOf cs = [Loc (place l) (srcLocStartLine l) | (_, l) <- getCallStack cs]
  where
    place l = packageFolder (srcLocPackage l) ++ map slash (srcLocFile l)
    slash ch = if ch == '\\' then '/' else ch

-- | @"super-mario-land-0.1.0.0-inplace"@ gives @"super-mario-land/"@; a program compiled without a package gives @""@.
packageFolder :: String -> String
packageFolder unit = case takeWhile (not . startsWithDigit) (pieces unit) of
    [] -> ""
    ["main"] -> ""
    names -> concatMap (++ "-") (init names) ++ last names ++ "/"
  where
    startsWithDigit p = take 1 p /= "" && all isDigit (take 1 p)
    pieces s = case break (== '-') s of
        (p, []) -> [p]
        (p, _ : rest) -> p : pieces rest

emit :: CallStack -> Item -> Asm ()
emit cs item = Asm (\k -> ((), stmt : k))
  where
    stmt = case locsOf cs of
        here' : callers -> Stmt here' callers item
        [] -> Stmt (Loc "?" 0) [] item

op :: CallStack -> Mnemonic -> [Operand] -> Asm ()
op cs m xs = emit cs (Op (Instr m xs))

-- * Registers and conditions

a, b, c, d, e, h, l :: Operand
a = Reg8 RegA
b = Reg8 RegB
c = Reg8 RegC -- also the carry condition: @jr c ".x"@
d = Reg8 RegD
e = Reg8 RegE
h = Reg8 RegH
l = Reg8 RegL

af, bc, de, hl, sp :: Operand
af = Reg16 RegAF
bc = Reg16 RegBC
de = Reg16 RegDE
hl = Reg16 RegHL
sp = Reg16 RegSP

-- | @[hli]@ reads or writes at HL, then increments HL (@[hl+]@ in assembly); @[hld]@ decrements it.
hli, hld :: Operand
hli = Reg16 RegHLI
hld = Reg16 RegHLD

z, nz, nc :: Operand
z = Cond CondZ
nz = Cond CondNZ
nc = Cond CondNC

-- * Expressions

infixl 5 .|., .^.
infixl 8 .<<.
infix 4 .==., .!=.

-- | Bitwise or, exclusive or, shift left, equality and inequality (for 'assert').
(.|.), (.^.), (.<<.), (.==.), (.!=.) :: Operand -> Operand -> Operand
(.|.) = Bin BitOr
(.^.) = Bin BitXor
(.<<.) = Bin Shl
(.==.) = Bin Equal
(.!=.) = Bin NotEqual

-- | High byte, low byte, ROM bank of an address.
high, low, bank :: Operand -> Operand
high = Fn High
low = Fn Low
bank = Fn Bank

-- | The address of the current statement.
here :: Operand
here = Here

-- | Text for 'db', encoded by the character map.
str :: String -> Operand
str = Str

-- | One character, encoded by the character map.
char :: Char -> Operand
char = Chr

-- * Labels, data, checks

-- | Give a name to the current address: @label RunScript@, or @label ".next"@ for a name local to the routine.
label :: HasCallStack => Operand -> Asm ()
label (Sym s) = emit callStack (Label s)
label x = error ("label: not a name: " ++ show x)

-- | Bytes.
db :: HasCallStack => [Operand] -> Asm ()
db = emit callStack . Db

-- | 16-bit words, low byte first.
dw :: HasCallStack => [Operand] -> Asm ()
dw = emit callStack . Dw

-- | Reserve bytes (in RAM), or fill them with the image's fill value (in ROM).
ds :: HasCallStack => Operand -> Asm ()
ds n = emit callStack (Ds n Nothing)

-- | Bytes that all hold the same value: @dsFill 26 0x00@.
dsFill :: HasCallStack => Operand -> Operand -> Asm ()
dsFill n v = emit callStack (Ds n (Just v))

-- | Stop the build unless the condition holds: @assert (here .==. JumpTable)@ documents a fall-through.
assert :: HasCallStack => Operand -> Asm ()
assert x = emit callStack (Assert x "")

-- | The same, with a sentence for whoever breaks it.
assertMsg :: HasCallStack => Operand -> String -> Asm ()
assertMsg x why = emit callStack (Assert x why)

-- | Define a named constant.
equ :: HasCallStack => Operand -> Operand -> Asm ()
equ (Sym s) v = emit callStack (Equ s v)
equ x _ = error ("equ: not a name: " ++ show x)

-- | Map a piece of text to a byte for 'str' and 'char'.
charmap :: HasCallStack => String -> Operand -> Asm ()
charmap s v = emit callStack (Charmap s v)

-- * Sections and files

section :: String -> Region -> [Asm ()] -> Section
section name region parts = Section name region Nothing (concatMap statements parts)

-- | A section at a fixed address (RAM).
sectionAt :: String -> Region -> Integer -> [Asm ()] -> Section
sectionAt name region addr parts = Section name region (Just addr) (concatMap statements parts)

sourceFile :: FilePath -> [Section] -> Source
sourceFile path = Source path []

-- | A source file that starts with constants of its own.
sourceFileWith :: FilePath -> Asm () -> [Section] -> Source
sourceFileWith path consts = Source path (statements consts)

include :: FilePath -> Asm () -> Include
include path body = Include path (statements body)

-- * Instructions without operands

nop, rlca, rrca, rla, rra, daa, cpl, scf, ccf, halt, stop, di, ei, reti :: HasCallStack => Asm ()
nop = op callStack NOP []
rlca = op callStack RLCA []
rrca = op callStack RRCA []
rla = op callStack RLA []
rra = op callStack RRA []
daa = op callStack DAA []
cpl = op callStack CPL []
scf = op callStack SCF []
ccf = op callStack CCF []
halt = op callStack HALT []
stop = op callStack STOP []
di = op callStack DI []
ei = op callStack EI []
reti = op callStack RETI []

-- * Instructions with one operand

inc, dec, push, pop, rst, rlc, rrc, rl, rr, sla, sra, swap, srl :: HasCallStack => Operand -> Asm ()
inc x = op callStack INC [x]
dec x = op callStack DEC [x]
push x = op callStack PUSH [x]
pop x = op callStack POP [x]
rst x = op callStack RST [x]
rlc x = op callStack RLC [x]
rrc x = op callStack RRC [x]
rl x = op callStack RL [x]
rr x = op callStack RR [x]
sla x = op callStack SLA [x]
sra x = op callStack SRA [x]
swap x = op callStack SWAP [x]
srl x = op callStack SRL [x]

-- * Instructions with two operands: destination, then source

ld, ldh, add, adc, sub, sbc, and, xor, or, cp, bit, res, set :: HasCallStack => Operand -> Operand -> Asm ()
ld x y = op callStack LD [x, y]
ldh x y = op callStack LDH [x, y]
add x y = op callStack ADD [x, y]
adc x y = op callStack ADC [x, y]
sub x y = op callStack SUB [x, y]
sbc x y = op callStack SBC [x, y]
and x y = op callStack AND [x, y]
xor x y = op callStack XOR [x, y]
or x y = op callStack OR [x, y]
cp x y = op callStack CP [x, y]
bit n x = op callStack BIT [n, x]
res n x = op callStack RES [n, x]
set n x = op callStack SET [n, x]

-- * Branches: with or without a condition
--
-- @jp Target@, @jp nz Target@, @jp hl@; @jr@ and @call@ alike; @ret@, @ret z@.

class Branch r where
    branch :: Mnemonic -> CallStack -> Operand -> r

instance (x ~ ()) => Branch (Asm x) where
    branch m cs target = op cs m [target]

instance (o ~ Operand, x ~ ()) => Branch (o -> Asm x) where
    branch m cs cond target = op cs m [cond, target]

jp, jr, call :: (HasCallStack, Branch r) => Operand -> r
jp = branch JP callStack
jr = branch JR callStack
call = branch CALL callStack

class Return r where
    returnWith :: CallStack -> r

instance (x ~ ()) => Return (Asm x) where
    returnWith cs = op cs RET []

instance (o ~ Operand, x ~ ()) => Return (o -> Asm x) where
    returnWith cs cond = op cs RET [cond]

ret :: (HasCallStack, Return r) => r
ret = returnWith callStack
