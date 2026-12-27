-- | Read a map saved by the Tiled editor (.tmx): size, the first tile layer, object layers and properties.
--
-- Only what a map of fixed-size tiles needs is read, and what would be lost is refused rather than dropped: the
-- map has one tile set and one tile layer, saved as CSV; it is not infinite; it has no group layer; its object
-- layers have different names; no layer is offset, since the coordinates given here are those of the file.
module Formats.Tiled
    ( TiledMap (..)
    , TiledObject (..)
    , readTiled
    , property
    ) where

import Data.ByteString qualified as B
import Data.Char (isDigit, isSpace)
import Data.Maybe (fromMaybe, mapMaybe)
import Data.Ratio ((%))
import Data.Text qualified as T
import Data.Text.Encoding (decodeUtf8')
import Text.XML.Light

data TiledMap = TiledMap
    { mapWidth :: Int
    , mapHeight :: Int
    -- ^ in cells
    , mapFirstGid :: Int
    -- ^ the number that stands for tile 0 of the first tile set; 0 in a cell means "no tile"
    , mapCells :: [Int]
    -- ^ the first tile layer, row by row, as written in the file (global tile numbers)
    , mapProperties :: [(String, String)]
    , mapObjectLayers :: [(String, [TiledObject])]
    -- ^ name of the layer, objects in the order of the file
    }

data TiledObject = TiledObject
    { objId :: String
    , objClass :: String
    -- ^ the "class" of the object (called "type" by older versions of the editor)
    , objX :: Rational
    , objY :: Rational
    -- ^ in pixels
    , objProperties :: [(String, String)]
    }

property :: String -> [(String, String)] -> Maybe String
property = lookup

readTiled :: B.ByteString -> Either String TiledMap
readTiled bytes = do
    text <- either (const (Left "the file is not valid UTF-8")) Right (decodeUtf8' bytes)
    root <- maybe (Left "the file is not well-formed XML") Right (parseXMLDoc (T.unpack (T.dropWhile (== '\xFEFF') text)))
    if elName root /= name "map" then Left "the file is not a Tiled map (no <map> element)" else Right ()
    if attr "infinite" root `notElem` [Nothing, Just "0"] then Left "infinite maps are not supported: switch it off in the map properties" else Right ()
    width <- number root "width"
    height <- number root "height"
    if null (findChildren (name "group") root) then Right () else Left "group layers are not supported: move the layers out of the group"
    mapM_ unmoved [l | kind <- ["layer", "objectgroup", "imagelayer"], l <- findChildren (name kind) root]
    tileset <- case findChildren (name "tileset") root of
        [t] -> Right t
        ts -> Left ("the map uses " ++ show (length ts) ++ " tile sets; one is expected")
    first <- number tileset "firstgid"
    layer <- case findChildren (name "layer") root of
        [l] -> Right l
        ls -> Left ("the map has " ++ show (length ls) ++ " tile layers; one is expected")
    content <- maybe (Left "the tile layer has no data") Right (findChild (name "data") layer)
    if attr "encoding" content /= Just "csv" || attr "compression" content /= Nothing
        then Left "set the tile layer format to CSV in Tiled"
        else Right ()
    cells <- mapM cell (filter (not . all isSpace) (splitOn ',' (filter (/= '\n') (strContent content))))
    if length cells /= width * height
        then Left ("the tile layer holds " ++ show (length cells) ++ " cells, not " ++ show width ++ " x " ++ show height)
        else Right ()
    groups <- mapM group (findChildren (name "objectgroup") root)
    case [n | (i, (n, _)) <- zip [0 :: Int ..] groups, n `elem` map fst (take i groups)] of
        n : _ -> Left ("two object layers are named " ++ show n)
        [] -> Right ()
    Right (TiledMap width height first cells (properties root) groups)
  where
    name s = QName s Nothing Nothing
    attr s = findAttr (name s)
    number el s = case attr s el of
        Just v | not (null v), all isDigit v -> Right (read v)
        Just v -> Left ("attribute " ++ s ++ " of <" ++ qName (elName el) ++ "> is not a whole number: " ++ show v)
        Nothing -> Left ("<" ++ qName (elName el) ++ "> has no attribute " ++ s)
    cell s = case filter (not . isSpace) s of
        v | not (null v), all isDigit v -> Right (read v)
        v -> Left ("the tile layer holds " ++ show v ++ " where a tile number is expected")
    properties el = [(k, v) | props <- findChildren (name "properties") el, p <- findChildren (name "property") props, Just k <- [attr "name" p], let v = fromMaybe (strContent p) (attr "value" p)]
    -- Tiled shows a layer with an offset elsewhere than its cells and objects say
    unmoved el = mapM_ (zeroOffset el) ["offsetx", "offsety"]
    zeroOffset el s = case attr s el of
        Just v | decimal v /= Just 0 -> Left ("layer " ++ show (fromMaybe "" (attr "name" el)) ++ " has " ++ s ++ " = " ++ show v ++ ": layer offsets are not supported, set it to 0 and move the content of the layer instead")
        _ -> Right ()
    group el = do
        objects <- mapM object (findChildren (name "object") el)
        Right (fromMaybe "" (attr "name" el), objects)
    object el = do
        let ident = fromMaybe "?" (attr "id" el)
            coordinate s = case attr s el >>= decimal of
                Just v -> Right v
                Nothing -> Left ("object " ++ ident ++ ": attribute " ++ s ++ " is missing or not a number")
        x <- coordinate "x"
        y <- coordinate "y"
        let kind = head (mapMaybe nonEmpty [attr "type" el, attr "class" el] ++ [""])
        Right (TiledObject ident kind x y (properties el))
    nonEmpty v = case v of
        Just s | not (null s) -> Just s
        _ -> Nothing

splitOn :: Char -> String -> [String]
splitOn sep s = case break (== sep) s of
    (a, []) -> [a]
    (a, _ : rest) -> a : splitOn sep rest

-- | @12@, @-3@, @672.5@ as an exact number.
decimal :: String -> Maybe Rational
decimal s = case s of
    '-' : rest -> negate <$> unsigned rest
    _ -> unsigned s
  where
    unsigned t = case break (== '.') t of
        (whole, []) | digits whole -> Just (read whole % 1)
        (whole, '.' : frac) | digits whole, digits frac -> Just (read (whole ++ frac) % (10 ^ length frac))
        _ -> Nothing
    digits d = not (null d) && all isDigit d
