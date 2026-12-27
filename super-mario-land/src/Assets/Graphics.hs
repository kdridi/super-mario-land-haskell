-- | assets/graphics: pictures and graphics.toml become the tile data of the game.
--
-- Each entry of graphics.toml names a picture and the number of tiles the program copies from it. The picture
-- becomes one section, @Graphics <name>@, with the label @Gfx_<name>@; the placement of the game says where it goes.
module Assets.Graphics
    ( convert
    , readTiles
    ) where

import Assets.Input
import Assets.Settings
import Formats.Png
import Formats.Tiles
import SM83.Types

folder :: FilePath
folder = "assets/graphics/"

-- | The tiles of a picture of the project.
readTiles :: Inputs -> FilePath -> IO (Convert [[Int]])
readTiles inputs path = do
    bytes <- readInput inputs path
    pure (bytes >>= \b -> at path (readPng b >>= toShades >>= tilesOf))

convert :: Inputs -> IO (Convert Source)
convert inputs = do
    let settingsPath = folder ++ "graphics.toml"
    bytes <- readInput inputs settingsPath
    case bytes >>= readSettings settingsPath of
        Left problems -> pure (Left problems)
        Right settings -> do
            sections <- mapM one (entries settings)
            pure (Source "assets/graphics" [] <$> collect sections)
  where
    one (name, value) = case description value of
        Left problems -> pure (Left problems)
        Right (fileName, count) -> do
            let path = folder ++ fileName
            tiles <- readTiles inputs path
            pure $ do
                all' <- tiles
                if length all' < count
                    then failAt path (show (length all') ++ " tiles, but the program loads " ++ show count)
                    else Right ()
                if any (any (/= 0)) (drop count all')
                    then failAt path ("something is drawn after tile " ++ show (count - 1) ++ ", the last one stored")
                    else Right ()
                let stmt = Stmt (Loc path 0) []
                Right (Section ("Graphics " ++ name) ROMX Nothing (stmt (Label ("Gfx_" ++ name)) : [stmt (Db (map (Lit . toInteger) t)) | t <- take count all']))
    description value = do
        table <- asTable value
        fileName <- field table "file" >>= asText
        count <- field table "tiles" >>= asInt
        Right (fileName, count)
