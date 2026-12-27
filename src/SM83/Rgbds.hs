-- | Print statements as RGBDS assembly. Each line ends with the Haskell file and line it comes from (and, after "<",
-- the line that called the function it was written in). rgbasm, rgblink and rgbfix do the encoding, placement and header.
module SM83.Rgbds
    ( renderSource
    , renderInclude
    , renderOperand
    , renderInstr
    ) where

import Data.Char (toLower, toUpper)
import Data.List (intercalate)
import Numeric (showHex)
import SM83.Types

renderSource :: Source -> String
renderSource (Source path consts sections) =
    unlines $
        ["; Generated from the Haskell sources (" ++ path ++ "): do not edit.", "INCLUDE \"game.inc\""]
            ++ map renderStmt consts
            ++ concatMap renderSection sections

renderSection :: Section -> [String]
renderSection (Section name region addr body) =
    ["", "SECTION \"" ++ name ++ "\", " ++ show region ++ maybe "" (\n -> "[" ++ number n ++ "]") addr]
        ++ map renderStmt body

-- | An include file, guarded against double inclusion.
renderInclude :: Include -> String
renderInclude (Include path body) =
    unlines $
        ["; Generated from the Haskell sources: do not edit.", "IF !DEF(" ++ guard ++ ")", "DEF " ++ guard ++ " EQU 1"]
            ++ map renderStmt body
            ++ ["ENDC"]
  where
    guard = map (\ch -> if ch `elem` "./" then '_' else toUpper ch) path

renderStmt :: Stmt -> String
renderStmt (Stmt loc callers item) = pad 48 (renderItem item) ++ "; " ++ intercalate " < " (map place (loc : callers))
  where
    place (Loc file line) = file ++ ":" ++ show line
    pad n s = s ++ replicate (n - length s) ' ' ++ " "

renderItem :: Item -> String
renderItem item = case item of
    Op i -> "    " ++ renderInstr i
    Label name@('.' : _) -> name
    Label name -> name ++ "::"
    Db xs -> "    db " ++ list xs
    Dw xs -> "    dw " ++ list xs
    Ds n Nothing -> "    ds " ++ renderOperand n
    Ds n (Just v) -> "    ds " ++ renderOperand n ++ ", " ++ renderOperand v
    Assert x -> "    ASSERT " ++ renderOperand x
    Equ name v -> "DEF " ++ name ++ " EQU " ++ renderOperand v
    Charmap s v -> "CHARMAP " ++ quote s ++ ", " ++ renderOperand v
  where
    list = intercalate ", " . map renderOperand

renderInstr :: Instr -> String
renderInstr (Instr m []) = mnemonic m
renderInstr (Instr m xs) = mnemonic m ++ " " ++ intercalate ", " (map renderOperand xs)

mnemonic :: Mnemonic -> String
mnemonic = map toLower . show

renderOperand :: Operand -> String
renderOperand = go False
  where
    -- nested: inside another expression, where a compound needs parentheses
    go nested x = case x of
        Reg8 r -> map toLower (drop 3 (show r))
        Reg16 RegHLI -> "hl+"
        Reg16 RegHLD -> "hl-"
        Reg16 r -> map toLower (drop 3 (show r))
        Cond cc -> map toLower (drop 4 (show cc))
        Mem y -> "[" ++ go False y ++ "]"
        Lit n -> number n
        Sym s -> s
        Str s -> quote s
        Chr ch -> ['\'', ch, '\'']
        Bin o p q -> parens nested (go True p ++ " " ++ binOp o ++ " " ++ go True q)
        Neg y -> parens nested ("-" ++ go True y)
        Fn f y -> map toUpper (show f) ++ "(" ++ go False y ++ ")"
        Here -> "@"
    parens True s = "(" ++ s ++ ")"
    parens False s = s

binOp :: BinOp -> String
binOp o = case o of
    Add -> "+"
    Sub -> "-"
    Mul -> "*"
    Shl -> "<<"
    BitOr -> "|"
    BitXor -> "^"
    Equal -> "=="

number :: Integer -> String
number n
    | n < 0 = "-" ++ number (negate n)
    | n < 10 = show n
    | otherwise = "$" ++ pad (map toUpper (showHex n ""))
  where
    pad s = if odd (length s) then '0' : s else s

quote :: String -> String
quote s = "\"" ++ concatMap esc s ++ "\""
  where
    esc '"' = "\\\""
    esc '\\' = "\\\\"
    esc '{' = "\\{"
    esc ch = [ch]
