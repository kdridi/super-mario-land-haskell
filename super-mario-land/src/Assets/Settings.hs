-- | Read the settings files that go with the assets (TOML). A wrong or missing entry is reported with its file,
-- its place and what was expected.
module Assets.Settings
    ( Settings
    , Value
    , readSettings
    , entries
    , field
    , optional
    , asTable
    , asText
    , asInt
    , asList
    , describe
    ) where

import Assets.Input
import Data.ByteString qualified as B
import Data.Map.Strict qualified as Map
import Data.Text qualified as T
import Data.Text.Encoding (decodeUtf8')
import Toml (Position (..), Table' (..), Value' (..))
import Toml qualified

-- | A table of a settings file: its file, its name for messages, its entries.
data Settings = Settings FilePath String (Map.Map T.Text (Position, Value' Position))

-- | A value, with the file and the name it was found under.
data Value = Value FilePath String (Value' Position)

readSettings :: FilePath -> B.ByteString -> Convert Settings
readSettings path bytes = do
    text <- at path (either (const (Left "the file is not valid UTF-8")) Right (decodeUtf8' bytes))
    MkTable table <- at path (Toml.parse text)
    Right (Settings path "" table)

-- | The entries of a table, in alphabetical order of their names. The order of a settings file never decides
-- anything: where an order matters, the file gives it as a list.
entries :: Settings -> [(String, Value)]
entries (Settings path name table) = [(T.unpack k, Value path (join name (T.unpack k)) v) | (k, (_, v)) <- Map.toList table]

join :: String -> String -> String
join outer inner = if null outer then inner else outer ++ "." ++ inner

field :: Settings -> String -> Convert Value
field s@(Settings path name _) key = maybe (failAt path (what ++ " is missing")) Right (optional s key)
  where
    what = if null name then "entry " ++ key else "entry " ++ key ++ " of [" ++ name ++ "]"

optional :: Settings -> String -> Maybe Value
optional (Settings path name table) key = (\(_, v) -> Value path (join name key) v) <$> Map.lookup (T.pack key) table

-- | Where a value is, for messages.
describe :: Value -> String
describe (Value _ name v) = name ++ " (line " ++ show (posLine (Toml.valueAnn v)) ++ ")"

wrong :: Value -> String -> Convert a
wrong value@(Value path _ _) expected = failAt path (describe value ++ " must be " ++ expected)

asTable :: Value -> Convert Settings
asTable value@(Value path name v) = case v of
    Table' _ (MkTable t) -> Right (Settings path name t)
    _ -> wrong value "a table"

asText :: Value -> Convert String
asText value@(Value _ _ v) = case v of
    Text' _ t -> Right (T.unpack t)
    _ -> wrong value "a text between quotes"

asInt :: Value -> Convert Int
asInt value@(Value _ _ v) = case v of
    Integer' _ n | n >= -0x80000000 && n <= 0x7FFFFFFF -> Right (fromInteger n)
    _ -> wrong value "a whole number"

asList :: Value -> Convert [Value]
asList value@(Value path name v) = case v of
    List' _ xs -> Right [Value path (name ++ "[" ++ show i ++ "]") x | (i, x) <- zip [0 :: Int ..] xs]
    _ -> wrong value "a list"
