-- | The value of an operand: numbers, named constants, labels, arithmetic, text.
--
-- This module does not know where names come from. Whoever calls 'eval' says what each name is worth ('Env'); a
-- linker knows addresses, a test may know only constants.
module SM83.Expr
    ( Env (..)
    , eval
    , constantsOnly
    , qualify
    , Charmap
    , encodeText
    , encodeChar
    ) where

import Data.Bits (shiftL, shiftR, xor, (.&.), (.|.))
import Data.List (isPrefixOf, sortOn)
import Data.Map.Strict qualified as Map
import Data.Ord (Down (..))
import SM83.Types

-- | What an expression may refer to.
data Env = Env
    { envValue :: String -> Either String Integer
    -- ^ the value of a constant, or the address of a label; the name is already qualified (see 'qualify')
    , envBank :: String -> Either String Integer
    -- ^ the bank of a label
    , envScope :: String
    -- ^ the last global label: @.name@ stands for @scope.name@
    , envHere :: Maybe Integer
    -- ^ the address of the statement being evaluated, when there is one
    , envChars :: Charmap
    }

-- | An environment that knows the given constants and nothing else.
constantsOnly :: Map.Map String Integer -> Charmap -> Env
constantsOnly consts chars =
    Env
        { envValue = \name -> maybe (Left ("unknown name: " ++ name)) Right (Map.lookup name consts)
        , envBank = \name -> Left ("the bank of " ++ name ++ " is not known here")
        , envScope = ""
        , envHere = Nothing
        , envChars = chars
        }

-- | The full name of a label: a local one (@.next@) belongs to the global label before it.
qualify :: String -> String -> String
qualify scope name
    | "." `isPrefixOf` name = scope ++ name
    | otherwise = name

-- | The number an operand stands for, or the reason why it has none.
eval :: Env -> Operand -> Either String Integer
eval env x = case x of
    Lit n -> Right n
    Sym s -> envValue env (qualify (envScope env) s)
    Chr ch -> encodeChar (envChars env) ch
    Neg y -> negate <$> eval env y
    Bin o p q -> do
        a <- eval env p
        b <- eval env q
        binary o a b
    Fn High y -> (\v -> (v `shiftR` 8) .&. 0xFF) <$> eval env y
    Fn Low y -> (.&. 0xFF) <$> eval env y
    Fn Bank (Sym s) -> envBank env (qualify (envScope env) s)
    Fn Bank y -> Left ("bank: not a label: " ++ show y)
    Here -> maybe (Left "the current address is not known here") Right (envHere env)
    Str s -> Left ("text where a number is expected: " ++ show s)
    Reg8 _ -> notValue
    Reg16 _ -> notValue
    Cond _ -> notValue
    Mem _ -> notValue
  where
    notValue = Left ("a register, a condition or a memory access where a number is expected: " ++ show x)
    binary o a b = case o of
        Add -> Right (a + b)
        Sub -> Right (a - b)
        Mul -> Right (a * b)
        Shl
            | b < 0 || b > 31 -> Left ("shift by " ++ show b)
            | otherwise -> Right (a `shiftL` fromInteger b)
        BitOr -> Right (a .|. b)
        BitXor -> Right (a `xor` b)
        Equal -> Right (if a == b then 1 else 0)
        NotEqual -> Right (if a /= b then 1 else 0)

-- | Pieces of text and the byte each one becomes.
type Charmap = Map.Map String Integer

-- | The bytes of a text. At each place the longest piece of the map that fits is taken; a character that no piece
-- covers is an error.
encodeText :: Charmap -> String -> Either String [Integer]
encodeText chars = go
  where
    pieces = sortOn (Down . length . fst) (Map.toList chars)
    go [] = Right []
    go s = case [(v, drop (length p) s) | (p, v) <- pieces, not (null p), p `isPrefixOf` s] of
        (v, rest) : _ -> (v :) <$> go rest
        [] -> Left ("no character map entry for " ++ show (head s) ++ " in " ++ show s)

encodeChar :: Charmap -> Char -> Either String Integer
encodeChar chars ch = maybe (Left ("no character map entry for " ++ show ch)) Right (Map.lookup [ch] chars)
