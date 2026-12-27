-- | assets/levels: Tiled maps and levels.toml become the screens, the screen lists, the enemy lists and the pipe
-- and block lists of the game.
--
-- A map is 16 rows high; its width is a multiple of 20 columns (one screen). In a level, screens 0-2 are the pipe
-- rooms and play starts at screen 3. Identical screens of one bank are stored once.
module Assets.Levels
    ( convert
    , tilesetPictures
    , encodeColumn
    ) where

import Assets.Graphics (readTiles)
import Assets.Input
import Assets.Settings
import Data.Char (isAlpha, isDigit, toUpper)
import Data.List (sortOn)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe)
import Data.Ratio (denominator, numerator)
import Formats.Tiled
import Formats.Tiles (ShadedPicture, pictureOf)
import SM83.Types

folder :: FilePath
folder = "assets/levels/"

columns, rows, blank, fill, endColumn :: Int
columns = 20
rows = 16
blank = 0x2C -- the sky: not stored
fill = 0xFD -- "the next tile, repeated"
endColumn = 0xFE

-- | Map pixel of (block 0, offset 0) of an enemy record, and of its row 0.
enemyX0, enemyY0 :: Integer
enemyX0 = 3 * 20 * 8
enemyY0 = -16

pipeTile :: Int
pipeTile = 0x70

blockTiles :: [Int]
blockTiles = [0x80, 0x5F, 0x81]

-- | The twelve levels, in the order of the game.
places :: [String]
places = [show w ++ "-" ++ show l | w <- [1 .. 4 :: Int], l <- [1 .. 3 :: Int]]

-- | One column of a screen: runs of cells that are not sky. A run is @row << 4 | length@ then its tiles, or
-- 'fill' and one tile when the run repeats a single tile. 'endColumn' closes the column.
encodeColumn :: [Int] -> [Int]
encodeColumn col = go 0
  where
    go r
        | r >= rows = [endColumn]
        | col !! r == blank = go (r + 1)
        | otherwise =
            let run = takeWhile (/= blank) (drop r col)
                n = length run
                body = if n > 1 && all (== head run) run then [fill, head run] else run
             in (r * 16 + n `mod` 16) : body ++ go (r + n)

data Level = Level
    { lvPath :: FilePath
    , lvWidth :: Int
    , lvCells :: [Int]
    -- ^ tile numbers, row by row
    , lvScreens :: Int
    , lvProperties :: [(String, String)]
    , lvObjects :: [(String, [TiledObject])]
    }

readLevel :: FilePath -> TiledMap -> Convert Level
readLevel path m = do
    if mapHeight m /= rows || mapWidth m `mod` columns /= 0
        then failAt path ("the map must have " ++ show rows ++ " rows and a multiple of " ++ show columns ++ " columns")
        else Right ()
    cells <- mapM cell (zip [0 ..] (mapCells m))
    case [n | (n, _) <- mapObjectLayers m, n `notElem` ["Enemies", "Pipes", "Blocks"]] of
        n : _ -> failAt path ("object layer " ++ show n ++ " is not one of Enemies, Pipes, Blocks: its objects would be lost")
        [] -> Right ()
    Right (Level path (mapWidth m) cells (mapWidth m `div` columns) (mapProperties m) (mapObjectLayers m))
  where
    cell (i, g) =
        let t = if g == 0 then blank else g - mapFirstGid m
         in if t < 0 || t > 0xFC
                then failAt path ("cell (" ++ show (i `mod` mapWidth m) ++ ", " ++ show (i `div` mapWidth m :: Int) ++ ") uses tile " ++ show t ++ ": only 0-$FC without flipping can be stored")
                else Right t

cellAt :: Level -> Int -> Int -> Maybe Int
cellAt lv x y
    | x < 0 || y < 0 || x >= lvWidth lv || y >= rows = Nothing
    | otherwise = Just (lvCells lv !! (y * lvWidth lv + x))

-- | A screen as its 20 columns, each from top to bottom.
screen :: Level -> Int -> [[Int]]
screen lv n = [[lvCells lv !! (r * lvWidth lv + n * columns + c) | r <- [0 .. rows - 1]] | c <- [0 .. columns - 1]]

objectsOf :: Level -> String -> [TiledObject]
objectsOf lv layer = fromMaybe [] (lookup layer (lvObjects lv))

objectProblem :: Level -> TiledObject -> String -> Convert a
objectProblem lv o text = failAt (lvPath lv) ("object " ++ objId o ++ " (" ++ objClass o ++ ") at (" ++ showNumber (objX o) ++ ", " ++ showNumber (objY o) ++ "): " ++ text)

showNumber :: Rational -> String
showNumber v
    | denominator v == 1 = show (numerator v)
    | otherwise = show (fromRational v :: Double)

stmtAt :: FilePath -> Item -> Stmt
stmtAt path = Stmt (Loc path 0) []

lit :: Int -> Operand
lit = Lit . toInteger

-- | Enemy records: block (16 pixels), then @quarter << 6 | row@, then the type. A point must be on a multiple of
-- 4 pixels in x and 8 in y. The game needs the records in order of block; equal blocks keep the order of the layer.
enemies :: Level -> Convert [Item]
enemies lv = do
    records <- mapM one (objectsOf lv "Enemies")
    Right [Db [lit b, Bin BitOr (Bin Shl (lit x) (Lit 6)) (lit y), kind] | (b, x, y, kind) <- sortOn (\(b, _, _, _) -> b) records]
  where
    one o = do
        let (block, off) = (round (objX o) - enemyX0) `divMod` 16
            (row, rest) = (round (objY o) - enemyY0) `divMod` 8
        if off `mod` 4 /= 0 || rest /= 0 then objectProblem lv o "move it to a multiple of 4 pixels in x and 8 in y" else Right ()
        if block < 0 || block > 0xFE || row < 0 || row > 31 then objectProblem lv o "outside the part of the map an enemy record can describe" else Right ()
        hardOnly <- case [v | ("hard_only", v) <- objProperties o] of
            [] -> Right False
            ["false"] -> Right False
            ["true"] -> Right True
            [v] -> objectProblem lv o ("property hard_only is neither true nor false: " ++ show v)
            vs -> objectProblem lv o ("property hard_only is given " ++ show (length vs) ++ " times")
        let name = Sym ("OBJT_" ++ objClass o)
            kind = if hardOnly then Bin BitOr name (Sym "LIST_HARD_ONLY") else name
        Right (fromInteger block :: Int, fromInteger (off `div` 4) :: Int, fromInteger row :: Int, kind)

-- | The cell an object is in.
cellOf :: TiledObject -> (Int, Int)
cellOf o = (fromInteger (truncate (objX o) `div` (8 :: Integer)), fromInteger (truncate (objY o) `div` (8 :: Integer)))

-- | Pipe records: screen, column, room screen, then where the player comes back (screen, x, y).
pipes :: Level -> Convert [Item]
pipes lv = do
    records <- mapM one (objectsOf lv "Pipes")
    Right [Db (map lit r) | r <- sortOn (take 2) records]
  where
    one o = do
        let (x, y) = cellOf o
        if cellAt lv x y /= Just pipeTile then objectProblem lv o "a pipe entrance must be on the left mouth tile $70" else Right ()
        rest <- mapM (number o) ["room_screen", "return_screen", "return_x", "return_y"]
        Right (x `div` columns : x `mod` columns : rest)
    number o key = case property key (objProperties o) of
        Just v | not (null v), all isDigit v -> Right (read v)
        Just v -> objectProblem lv o ("property " ++ key ++ " is not a whole number: " ++ show v)
        Nothing -> objectProblem lv o ("property " ++ key ++ " is missing")

-- | Block records: screen, column, what comes out. One per column at most.
blocks :: Level -> Convert [Item]
blocks lv = do
    records <- sortOn (\(s, c, _) -> (s, c)) <$> mapM one (objectsOf lv "Blocks")
    case [(s, c) | ((s, c, _), (s', c', _)) <- zip records (drop 1 records), (s, c) == (s', c')] of
        (s, c) : _ -> failAt (lvPath lv) ("two block contents in column " ++ show (s * columns + c) ++ ": the game can store one per column")
        [] -> Right [Db [lit s, lit c, Sym t] | (s, c, t) <- records]
  where
    one o = do
        let (x, y) = cellOf o
        if maybe True (`notElem` blockTiles) (cellAt lv x y) then objectProblem lv o "a block content must be on a block tile ($5F hidden, $80 or $81)" else Right ()
        Right (x `div` columns, x `mod` columns, (if objClass o `elem` ["NONE", "MULTI_COIN"] then "CONTENT_" else "OBJT_") ++ objClass o)

-- | @1-1@ gives @1_1@.
labelPart :: String -> String
labelPart = map (\ch -> if ch == '-' then '_' else ch)

-- | A bank of screens: its name, its maps, and the screens that come first (map and screen number).
data LevelBank = LevelBank String [String] [(String, Int)]

convert :: Inputs -> IO (Convert Source)
convert inputs = do
    let settingsPath = folder ++ "levels.toml"
    bytes <- readInput inputs settingsPath
    case bytes >>= readSettings settingsPath >>= settingsOf settingsPath of
        Left problems -> pure (Left problems)
        Right (mapFiles, banks) -> do
            levels <- mapM (\(key, fileName) -> fmap ((,) key) <$> load (folder ++ fileName)) mapFiles
            pure (collect levels >>= build settingsPath banks . Map.fromList)
  where
    load path = do
        bytes <- readInput inputs path
        pure (bytes >>= at path . readTiled >>= readLevel path)

settingsOf :: FilePath -> Settings -> Convert ([(String, String)], [LevelBank])
settingsOf path settings = do
    maps <- field settings "maps" >>= asTable
    mapFiles <- mapM (\(key, v) -> (,) key <$> asText v) (entries maps)
    banksTable <- field settings "banks" >>= asTable
    banks <- mapM bank (entries banksTable)
    Right (mapFiles, banks)
  where
    bank (name, v) = do
        table <- asTable v
        names <- field table "maps" >>= asList >>= mapM asText
        order <- field table "screen_order" >>= asList >>= mapM asText >>= mapM reference
        Right (LevelBank name names order)
    reference ref = case break (== ':') ref of
        (key, ':' : n) | not (null n), all isDigit n -> Right (key, read n)
        _ -> failAt path ("screen_order: " ++ show ref ++ " is not written map:screen")

build :: FilePath -> [LevelBank] -> Map.Map String Level -> Convert Source
build settingsPath banks levels = do
    -- objects that the game has no list for must not be dropped in silence
    case [(lvPath lv, layer) | (key, lv) <- Map.toList levels, key `notElem` places, layer <- ["Enemies", "Pipes", "Blocks"], layer /= "Blocks" || key /= "Title", not (null (objectsOf lv layer))] of
        (path, layer) : _ -> failAt path ("this map is not a level: the objects of its layer " ++ layer ++ " would not be stored")
        [] -> Right ()
    bankSections <- concat <$> mapM oneBank banks
    lists <- sideLists
    Right (Source "assets/levels" [] (bankSections ++ [lists]))
  where
    level key = maybe (failAt settingsPath ("map " ++ show key ++ " is used but not listed in [maps]")) Right (Map.lookup key levels)

    oneBank (LevelBank name keys order) = do
        mine <- mapM (\k -> (,) k <$> level k) keys
        listed <- mapM (\(k, n) -> (\lv -> (k, lv, n)) <$> level k) order
        case [k ++ ":" ++ show n | (k, lv, n) <- listed, k `notElem` keys || n >= lvScreens lv] of
            ref : _ -> failAt settingsPath ("banks." ++ name ++ ".screen_order: " ++ ref ++ " is not a screen of a map of this bank")
            [] -> Right ()
        let wanted = [(k, lv, n) | (k, lv, n) <- listed, n < lvScreens lv] ++ [(k, lv, n) | (k, lv) <- mine, n <- [0 .. lvScreens lv - 1]]
            -- the first screen with a given content gives its name to that content
            (pool, stored) = foldl add (Map.empty, []) wanted
            add (seen, out) (k, lv, n) =
                let s = screen lv n
                    label = "Screen_" ++ labelPart k ++ "_s" ++ show n
                 in if Map.member s seen then (seen, out) else (Map.insert s label seen, out ++ [(lvPath lv, label, s)])
            screens =
                Section
                    ("Screens " ++ (if all isDigit name then "Bank " ++ name else capitalize name))
                    ROMX
                    Nothing
                    (concat [stmtAt path (Label label) : [stmtAt path (Db (map lit (encodeColumn col))) | col <- s] | (path, label, s) <- stored])
        perMap <- mapM (oneMap pool) mine
        Right (screens : concat perMap)

    oneMap pool (key, lv) = do
        let st = stmtAt (lvPath lv)
            prefix = if isAlpha (head key) then labelPart key else "Level_" ++ labelPart key
            entry n =
                let s = pool Map.! screen lv n
                 in [ st (Dw [Sym s])
                    , st (Assert (Bin NotEqual (Fn Low (Sym s)) (Sym "LEVEL_END")) "the low byte of a screen address must not be $FF: reorder the screens")
                    ]
            list =
                Section
                    ("Screen List " ++ key)
                    ROMX
                    Nothing
                    ( st (Label (prefix ++ "_Screens"))
                        : concatMap entry [0 .. lvScreens lv - 1]
                        ++ [st (Db [Sym "LEVEL_END"]) | property "end_marker" (lvProperties lv) /= Just "false"]
                    )
        if key `elem` places
            then do
                records <- enemies lv
                Right [list, Section ("Enemies " ++ key) ROMX Nothing (st (Label ("Enemies_" ++ labelPart key)) : map st records ++ [st (Db [Sym "LIST_END"])])]
            else Right [list]

    -- Pipe entrances and block contents of every level, one list after the other. An empty list needs no byte
    -- of its own: its label is put on the end marker of the list before it.
    sideLists = do
        pipeLists <- mapM (\k -> level k >>= \lv -> (,,) k lv <$> pipes lv) places
        blockLists <- mapM (\k -> level k >>= \lv -> (,,) k lv <$> blocks lv) (places ++ ["Title"])
        Right (Section "Pipe And Block Lists" ROMX Nothing (chain "Pipes" "PIPE_LIST_END" pipeLists ++ chain "Blocks" "BLOCK_LIST_END" blockLists))
    chain kind end lists =
        concat
            [ stmtAt (lvPath lv) (Label (kind ++ "_" ++ labelPart k))
                : map (stmtAt (lvPath lv)) records
                ++ [stmtAt (lvPath lv) (Db [Sym end]) | not nextIsEmpty]
            | ((k, lv, records), next) <- zip lists (map Just (drop 1 lists) ++ [Nothing])
            , let nextIsEmpty = case next of
                    Just (_, _, []) -> True
                    _ -> False
            ]

capitalize :: String -> String
capitalize s = case s of
    ch : rest -> toUpper ch : rest
    [] -> []

-- | Pictures of video memory as the maps see it (tiles 0-127 at $9000, 128-255 at $8800), one per world and one
-- for the title screen. They are what Tiled shows; the game does not use them.
tilesetPictures :: Inputs -> IO (Convert [(FilePath, ShadedPicture)])
tilesetPictures inputs = do
    let names = ["background", "common", "title", "title_menu"] ++ ["world" ++ show w ++ "_" ++ part | w <- [2 .. 4 :: Int], part <- ["sprites", "background"]]
    loaded <- mapM (\n -> fmap ((,) n) <$> readTiles inputs ("assets/graphics/" ++ n ++ ".png")) names
    pure $ do
        tiles <- Map.fromList <$> collect loaded
        case [n | (n, need) <- [("background", 128), ("common", 256), ("title", 80), ("title_menu", 23)] ++ concat [[("world" ++ show w ++ "_sprites", 61), ("world" ++ show w ++ "_background", 63)] | w <- [2 .. 4 :: Int]], length (tiles Map.! n) < (need :: Int)] of
            n : _ -> failAt ("assets/graphics/" ++ n ++ ".png") "the picture has fewer tiles than the tile sets of the level editor take from it"
            [] -> Right ()
        let t n = tiles Map.! n
            world :: Int -> [[Int]]
            world w =
                let base = take 128 (t "background") ++ take 128 (drop 128 (t "common"))
                 in if w == 1
                        then base
                        else replaceAt 0x31 (take 63 (t ("world" ++ show w ++ "_background"))) (replaceAt 0xA0 (take 61 (t ("world" ++ show w ++ "_sprites"))) base)
            title = replaceAt 0xAC [t "common" !! 131] (take 48 (t "background") ++ take 80 (t "title") ++ take 23 (t "title_menu") ++ take 105 (drop 151 (t "common")))
        Right ([(folder ++ "tilesets/world" ++ show w ++ ".png", pictureOf 16 (world w)) | w <- [1 .. 4]] ++ [(folder ++ "tilesets/title.png", pictureOf 16 title)])
  where
    replaceAt i new old = take i old ++ new ++ drop (i + length new) old
