-- | The files a build reads. Every asset is read through 'readInput', which keeps the list of what was read and
-- refuses a path that leaves the project: a build cannot depend, even by accident, on a file outside its sources.
module Assets.Input
    ( Inputs
    , newInputs
    , readInput
    , inputsRead
    , Convert
    , failAt
    , at
    , collect
    ) where

import Control.Exception (IOException, try)
import Data.ByteString qualified as B
import Data.IORef
import Data.List (sort)
import GameBoy.Link (Diag (..))
import SM83.Types (Loc (..))
import System.FilePath ((</>))

data Inputs = Inputs FilePath (IORef [FilePath])

-- | Inputs under a project folder.
newInputs :: FilePath -> IO Inputs
newInputs root = Inputs root <$> newIORef []

-- | The result of converting an asset: the data, or what is wrong and in which file.
type Convert a = Either [Diag] a

-- | A problem in a file.
failAt :: FilePath -> String -> Convert a
failAt path text = Left [Diag [Loc path 0] text]

-- | Say in which file a problem is.
at :: FilePath -> Either String a -> Convert a
at path = either (failAt path) Right

-- | The bytes of a file of the project, named from the root of the project with forward slashes.
readInput :: Inputs -> FilePath -> IO (Convert B.ByteString)
readInput (Inputs root seen) path
    | any (`elem` path) "\\:" || any (`elem` ["", ".", ".."]) (parts path) =
        pure (failAt path "an asset is named from the root of the project, with forward slashes and without \"..\"")
    | otherwise = do
        modifyIORef' seen (path :)
        result <- try (B.readFile (root </> path))
        pure $ case result of
            Right bytes -> Right bytes
            Left e -> failAt path ("cannot read the file: " ++ show (e :: IOException))

parts :: FilePath -> [String]
parts s = case break (== '/') s of
    (a, []) -> [a]
    (a, _ : rest) -> a : parts rest

-- | The files read so far, without repetition, in alphabetical order.
inputsRead :: Inputs -> IO [FilePath]
inputsRead (Inputs _ seen) = dedup . sort <$> readIORef seen
  where
    dedup (a : b : rest) | a == b = dedup (b : rest)
    dedup (a : rest) = a : dedup rest
    dedup [] = []

-- | All the results, or all the problems.
collect :: [Convert a] -> Convert [a]
collect results = case [p | Left ps <- results, p <- ps] of
    [] -> Right [x | Right x <- results]
    problems -> Left problems
