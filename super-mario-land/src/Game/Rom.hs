-- | Build the image of the game: the program ("Game.All"), the converted assets ("Assets.Graphics",
-- "Assets.Levels", "Assets.Music"), the layout ("Game.Layout") and the cartridge header ("Game.Cartridge").
--
-- Nothing else goes in: no image of the game is read, and every file that is read is listed in 'builtInputs'.
module Game.Rom
    ( Built (..)
    , buildRom
    , Origin (..)
    , origins
    ) where

import Assets.Graphics qualified
import Assets.Input
import Assets.Levels qualified
import Assets.Music qualified
import Data.ByteString qualified as B
import Data.List (isPrefixOf)
import Game.All (sources)
import Game.Cartridge
import Game.Include (includes)
import Game.Layout
import GameBoy.Cartridge (writeHeader)
import GameBoy.Link
import SM83.Size (instrSize)
import SM83.Types

data Built = Built
    { builtImage :: B.ByteString
    , builtLinked :: Linked
    , builtInputs :: [FilePath]
    -- ^ every asset file that was read
    }

-- | Build from the project in @root@. With @free@, the gaps and the unused bytes of the released image are left
-- out and sections follow one another (see 'freeLayout'): for a game that is modified on purpose.
buildRom :: FilePath -> Bool -> IO (Either [Diag] Built)
buildRom root free = do
    inputs <- newInputs root
    graphics <- Assets.Graphics.convert inputs
    levels <- Assets.Levels.convert inputs
    music <- Assets.Music.convert inputs
    used <- inputsRead inputs
    pure $ do
        assets <- collect [graphics, levels, music]
        let program =
                Program
                    { progIncludes = includes
                    , progSources = (if free then filter ((/= "unused_bytes") . srcPath) else id) sources ++ assets
                    , progLayout = if free then freeLayout else layout
                    , progFill = fillByte
                    }
        linked <- link program
        case sizeDisagreements linked of
            [] -> Right ()
            problems -> Left problems
        image <- either (\why -> Left [Diag [] why]) Right (writeHeader header (linkedRom linked))
        Right (Built image linked used)

-- | A second opinion on the size of every instruction: "SM83.Size" works sizes out on its own, from the shape of
-- the operands, without knowing the encoder. The two must agree on every instruction of the image.
sizeDisagreements :: Linked -> [Diag]
sizeDisagreements linked =
    [ Diag (stmtLoc st : stmtCallers st) ("the encoder gives " ++ show size ++ " bytes for this instruction, SM83.Size " ++ either id show (instrSize i))
    | PlacedStmt _ _ _ size st@(Stmt _ _ (Op i)) <- linkedStatements linked
    , instrSize i /= Right size
    ]

-- | Where the bytes of the image come from.
data Origin = Origin
    { originName :: String
    , originInstructions :: Int
    , originInstructionBytes :: Int
    , originDataBytes :: Int
    -- ^ db, dw and ds
    }

-- | Instructions and data written in Haskell modules, data converted from assets, and the bytes no section covers.
origins :: Linked -> [Origin]
origins linked =
    [ count "Haskell modules of the game" (not . fromAsset)
    , count "converted assets (graphics, levels, music)" fromAsset
    , Origin "outside any section (fill value)" 0 0 (B.length (linkedRom linked) - sum [psSize s | s <- linkedSections linked, psRegion s `elem` [ROM0, ROMX]])
    ]
  where
    fromAsset st = "assets/" `isPrefixOf` (let Loc file _ = stmtLoc (stStmt st) in file)
    count name keep =
        let mine = filter keep (linkedStatements linked)
            ops = [stSize st | st <- mine, Op _ <- [stmtItem (stStmt st)]]
            other = sum [stSize st | st <- mine, notOp (stmtItem (stStmt st))]
         in Origin name (length ops) (sum ops) other
    notOp item = case item of
        Op _ -> False
        _ -> True
