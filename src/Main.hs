-- | Write the game as RGBDS assembly: one file per module, plus the include files of constants.
--
-- > smlgen OUT_DIR
--
-- OUT_DIR receives src/<module>.asm, include/*.inc (with game.inc), labels.tsv (every label with the Haskell file and
-- line that define it) and sections.tsv (what each section holds, in statements and in bytes). The Python build script then runs rgbasm, rgblink and rgbfix.
module Main (main) where

import Control.Monad (forM_)
import Data.List (intercalate)
import Game.All (sources)
import Game.Include (includes)
import SM83.Rgbds
import SM83.Size
import SM83.Types
import System.Directory (createDirectoryIfMissing)
import System.Environment (getArgs)
import System.FilePath (takeDirectory, (</>))
import System.IO

main :: IO ()
main = do
    args <- getArgs
    out <- case args of
        [dir] -> pure dir
        _ -> fail "usage: smlgen OUT_DIR"
    forM_ sources $ \s -> write (out </> "src" </> srcPath s ++ ".asm") (renderSource s)
    forM_ includes $ \i -> write (out </> "include" </> incPath i) (renderInclude i)
    write (out </> "include" </> "game.inc") (gameInc (map incPath includes))
    write (out </> "labels.tsv") (unlines (labelRows sources))
    write (out </> "sections.tsv") (unlines (sectionRows sources))
    case [msg | s <- sources, sec <- srcSections s, Stmt _ _ (Op i) <- secBody sec, Left msg <- [instrSize i]] of
        [] -> pure ()
        bad -> fail (unlines bad)
    hPutStrLn stderr $
        show (length sources) ++ " modules, " ++ show (sum (map countInstr sources)) ++ " instructions written to " ++ out

write :: FilePath -> String -> IO ()
write path text = do
    createDirectoryIfMissing True (takeDirectory path)
    withBinaryFile path WriteMode $ \hdl -> hSetEncoding hdl utf8 >> hPutStr hdl text

-- | Common definitions: included by every generated file.
gameInc :: [FilePath] -> String
gameInc paths =
    unlines $
        ["; Generated from the Haskell sources: do not edit.", "IF !DEF(GAME_INC)", "DEF GAME_INC EQU 1"]
            ++ ["INCLUDE \"" ++ p ++ "\"" | p <- paths]
            ++ ["ENDC"]

allStmts :: Source -> [(String, Stmt)]
allStmts s = [(secName sec, st) | sec <- srcSections s, st <- secBody sec]

countInstr :: Source -> Int
countInstr s = length [() | (_, Stmt _ _ (Op _)) <- allStmts s]

-- | label, generated file, section, Haskell file, line. Local labels are qualified by their global label.
labelRows :: [Source] -> [String]
labelRows srcs = "label\tmodule\tsection\thaskell_file\tline" : concatMap rows srcs
  where
    rows s = go "" (allStmts s)
      where
        go _ [] = []
        go scope ((sec, Stmt (Loc file line) _ (Label name)) : rest) =
            let full = if take 1 name == "." then scope ++ name else name
                scope' = if take 1 name == "." then scope else name
             in intercalate "\t" [full, srcPath s, sec, file, show line] : go scope' rest
        go scope (_ : rest) = go scope rest

-- | Per section: region, instructions and their bytes, data statements (db, dw) and their bytes, ds statements and
-- their bytes ("?" when a size depends on a named constant), labels. The byte counts come from "SM83.Size".
sectionRows :: [Source] -> [String]
sectionRows srcs =
    intercalate "\t" ["module", "section", "region", "instructions", "instruction_bytes", "data_statements", "data_bytes", "ds_statements", "ds_bytes", "labels"]
        : [row s sec | s <- srcs, sec <- srcSections s]
  where
    row s sec =
        let items = map stmtItem (secBody sec)
            pick p = filter p items
            bytes xs = maybe "?" show (sum <$> mapM (either (const Nothing) id . itemSize) xs)
            count = show . length
         in intercalate
                "\t"
                [ srcPath s
                , secName sec
                , show (secRegion sec)
                , count (pick isOp)
                , bytes (pick isOp)
                , count (pick isData)
                , bytes (pick isData)
                , count (pick isDs)
                , bytes (pick isDs)
                , count (pick isLabel)
                ]
    isOp (Op _) = True
    isOp _ = False
    isData (Db _) = True
    isData (Dw _) = True
    isData _ = False
    isDs (Ds _ _) = True
    isDs _ = False
    isLabel (Label _) = True
    isLabel _ = False
