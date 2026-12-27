-- | The command line of the project: build the image of the game, check it, find where an address comes from.
--
-- > sml build              build/game.gb, with its symbols, map, address table and list of inputs
-- > sml verify             build in memory and compare size and SHA-256 with reference.sha256
-- > sml compare FILE       compare the built image byte by byte with a local copy of the released one
-- > sml check-file FILE    check a file on disk against the released image, building nothing
-- > sml where 03:6A12      the section, label, Haskell file and line that produce an address
-- > sml tilesets           write the pictures of the tile sets that the level editor shows
module Main (main) where

import Assets.Input (inputsRead, newInputs)
import Assets.Levels (tilesetPictures)
import Control.Exception (IOException, displayException, try)
import Control.Monad (forM_, unless, when)
import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString qualified as B
import Data.ByteString.Lazy qualified as BL
import Data.Char (isHexDigit, isSpace, toLower)
import Formats.Png (readPng, writeIndexedPng)
import Formats.Tiles (ShadedPicture (..), shades, toShades)
import Game.Cartridge (referenceDigest, referenceSize)
import Game.Rom
import GameBoy.Link
import GameBoy.Report
import Options.Applicative
import SM83.Types (Loc (..), Stmt (..))
import System.Directory (createDirectoryIfMissing, doesDirectoryExist, doesFileExist, getFileSize)
import System.Exit (ExitCode (..), exitWith)
import System.FilePath ((</>))
import System.IO (hPutStrLn, hSetEncoding, stderr, stdout, utf8)
import System.IO.Error (isDoesNotExistError)
import Text.Printf (printf)

data Command
    = Build FilePath Bool
    | Verify
    | Compare FilePath
    | CheckFile FilePath
    | Where String
    | Tilesets Bool

data Options = Options FilePath Command

options :: Parser Options
options =
    Options
        <$> strOption (long "root" <> metavar "DIR" <> value "." <> showDefault <> help "folder of the project (the one that holds assets/ and reference.sha256)")
        <*> hsubparser
            ( command "build" (info build (progDesc "Build the image and its reports"))
                <> command "verify" (info (pure Verify) (progDesc "Build in memory and compare size and SHA-256 with reference.sha256"))
                <> command "compare" (info (Compare <$> strArgument (metavar "FILE" <> help "a local copy of the released image")) (progDesc "Compare the built image byte by byte with a local copy of the released one"))
                <> command "check-file" (info (CheckFile <$> strArgument (metavar "FILE" <> help "the file to check, such as build/game.gb")) (progDesc "Check the size and SHA-256 of a file on disk against the released image; builds nothing"))
                <> command "where" (info (Where <$> strArgument (metavar "ADDRESS" <> help "bank:address such as 03:6A12, or an offset in the file such as 0xEA12")) (progDesc "Say which section, label and source line produce an address"))
                <> command "tilesets" (info (Tilesets <$> switch (long "check" <> help "do not write: fail when a picture on disk differs")) (progDesc "Write the pictures of the tile sets shown by the level editor (assets/levels/tilesets)"))
            )
  where
    build =
        Build
            <$> strOption (long "out" <> metavar "DIR" <> value "build" <> showDefault <> help "where to write, from the project folder")
            <*> switch (long "free" <> help "leave out the gaps and unused bytes of the released image, so that code and data may grow; the image is then not the released one")

main :: IO ()
main = do
    hSetEncoding stdout utf8
    hSetEncoding stderr utf8
    Options root cmd <- execParser (info (options <**> helper) (fullDesc <> progDesc "Super Mario Land (World, Rev A) built from Haskell sources and editable assets"))
    case cmd of
        Build out free -> inProject root (runBuild root out free)
        Verify -> inProject root (runVerify root)
        Compare witness -> inProject root (runCompare root witness)
        CheckFile path -> runCheckFile path -- no project folder: it reads the given file and nothing else
        Where address -> inProject root (runWhere root address)
        Tilesets check -> inProject root (runTilesets root check)

inProject :: FilePath -> IO () -> IO ()
inProject root action = do
    present <- doesFileExist (root </> "reference.sha256")
    unless present (failWith ["error: " ++ root ++ " is not the project folder (no reference.sha256): run from the root of the repository, or give --root"])
    action

failWith :: [String] -> IO a
failWith messages = do
    mapM_ (hPutStrLn stderr) messages
    exitWith (ExitFailure 1)

built :: FilePath -> Bool -> IO Built
built root free = do
    result <- buildRom root free
    case result of
        Right b -> pure b
        Left problems -> failWith (map renderDiag problems ++ [show (length problems) ++ " error(s): no image was written"])

sha256 :: B.ByteString -> String
sha256 bytes = concatMap (printf "%02x") (B.unpack (SHA256.hash bytes))

-- | The digest written in reference.sha256.
reference :: FilePath -> IO String
reference root = do
    text <- B.readFile (root </> "reference.sha256")
    let digest = map (toLower . toEnum . fromIntegral) (B.unpack (B.takeWhile (\w -> not (isSpace (toEnum (fromIntegral w)))) text))
    when (length digest /= 64 || not (all isHexDigit digest)) (failWith ["error: reference.sha256 does not start with a SHA-256 digest"])
    pure digest

runBuild :: FilePath -> FilePath -> Bool -> IO ()
runBuild root out free = do
    b <- built root free
    let dir = root </> out
        linked = builtLinked b
        image = builtImage b
    createDirectoryIfMissing True dir
    B.writeFile (dir </> "game.gb") image
    writeText (dir </> "game.sym") (symbolFile linked)
    writeText (dir </> "game.map") (mapFile linked)
    writeText (dir </> "game.addresses.tsv") (addressTable linked)
    writeText (dir </> "game.inputs.txt") (unlines (builtInputs b))
    printf "%s: %d bytes, SHA-256 %s\n" (out ++ "/game.gb") (B.length image) (sha256 image)
    forM_ (origins linked) $ \o ->
        printf "  %-45s %5d instructions = %5d bytes, %5d bytes of data\n" (originName o) (originInstructions o) (originInstructionBytes o) (originDataBytes o)
    printf "  %d asset files read (%s/game.inputs.txt); symbols, map and address table are next to the image\n" (length (builtInputs b)) out
    when free (putStrLn "  built with --free: this is not the released image")

writeText :: FilePath -> String -> IO ()
writeText path text = B.writeFile path (B.pack (concatMap encode text))
  where
    -- the reports hold names and paths only: plain ASCII, one byte per character, "\n" line ends on every system
    encode ch = [if fromEnum ch < 128 then fromIntegral (fromEnum ch) else 63]

runVerify :: FilePath -> IO ()
runVerify root = do
    expected <- reference root
    b <- built root False
    let image = builtImage b
        digest = sha256 image
    printf "size     %d bytes (expected %d)\n" (B.length image) referenceSize
    printf "SHA-256  %s\nexpected %s\n" digest expected
    if B.length image == referenceSize && digest == expected
        then putStrLn "IDENTICAL to the reference"
        else failWith ["DIFFERENT from the reference"]

-- | Check a file as it is on disk. 'runVerify' and 'runCompare' judge what the sources give, in memory; this judges
-- the bytes of the file, whoever wrote them, and does not look at the sources.
runCheckFile :: FilePath -> IO ()
runCheckFile path = do
    folder <- doesDirectoryExist path
    when folder (failWith ["error: " ++ path ++ " is a folder, not a file"])
    size <- readable (getFileSize path)
    when (size /= toInteger referenceSize) (failWith [printf "DIFFERENT: %s has %d bytes, the released image %d" path size referenceSize])
    bytes <- readable (B.readFile path)
    let digest = sha256 bytes
    printf "file     %s: %d bytes\n" path (B.length bytes)
    printf "SHA-256  %s\nexpected %s\n" digest referenceDigest
    if B.length bytes == referenceSize && digest == referenceDigest
        then putStrLn "IDENTICAL: the file on disk is the released image"
        else failWith ["DIFFERENT: the file on disk is not the released image"]
  where
    readable :: IO a -> IO a
    readable action = try action >>= either (failWith . pure . unreadable) pure
    unreadable :: IOException -> String
    unreadable why
        | isDoesNotExistError why = "error: there is no file " ++ path
        | otherwise = "error: cannot read " ++ path ++ ": " ++ displayException why

runCompare :: FilePath -> FilePath -> IO ()
runCompare root witness = do
    expected <- reference root
    theirs <- B.readFile witness
    -- the witness is only trusted once it is known to be the released image
    when (B.length theirs /= referenceSize || sha256 theirs /= expected) $
        failWith [printf "error: %s is not the released image: %d bytes, SHA-256 %s (expected %d bytes, %s)" witness (B.length theirs) (sha256 theirs) referenceSize expected]
    printf "witness  %s: %d bytes, SHA-256 verified\n" witness (B.length theirs)
    b <- built root False
    let ours = builtImage b
        linked = builtLinked b
        differing = [i | i <- [0 .. min (B.length ours) (B.length theirs) - 1], B.index ours i /= B.index theirs i]
    printf "built    %d bytes, SHA-256 %s\n" (B.length ours) (sha256 ours)
    printf "compared %d bytes one by one: %d differ\n" (min (B.length ours) (B.length theirs)) (length differing)
    case differing of
        [] | B.length ours == B.length theirs -> putStrLn "IDENTICAL: every byte equals the witness"
        [] -> failWith [printf "DIFFERENT: the sizes differ (%d built, %d witness)" (B.length ours) (B.length theirs)]
        _ -> do
            -- the checksums of the header change with any other byte: the first difference elsewhere is the cause
            let sums = filter (`elem` [0x14D, 0x14E, 0x14F]) differing
                first = head (filter (`notElem` sums) differing ++ differing)
                (bank, address) = offsetAddress first
            failWith $
                [ printf "DIFFERENT: first at offset $%05X (%02X:%04X): built $%02X, witness $%02X" first bank address (B.index ours first) (B.index theirs first)
                , "  cause:   " ++ cause first
                ]
                    ++ maybe ["  section: " ++ sectionAtOffset linked first, "  no statement produces this byte: it is outside every section, or written by the cartridge header"] describe (findOffset linked first)
                    ++ [printf "  and %d byte(s) of the header checksums ($014D-$014F), which follow from the rest" (length sums) | not (null sums), first `notElem` sums]
                    ++ ["  sections with differences: " ++ unwords (dedup (map (show . sectionAtOffset linked) differing))]
  where
    cause offset
        | offset >= 0x134 && offset <= 0x14C = "the cartridge header: title, type, sizes or version (Game/Cartridge.hs)"
        | offset >= 0x104 && offset <= 0x133 = "the logo of the cartridge header"
        | offset >= 0x14D && offset <= 0x14F = "only the checksums differ: the header itself does"
        | otherwise = "the statement below gives other bytes than the released image"
    dedup (a : rest) = a : dedup (filter (/= a) rest)
    dedup [] = []

describe :: Found -> [String]
describe found =
    ["  section: " ++ psName (foundSection found) ++ " (module " ++ psModule (foundSection found) ++ ")"]
        ++ [printf "  label:   %s + %d" (symName s) d | Just (s, d) <- [foundLabel found]]
        ++ concat [("  source:  " ++ place (stmtLoc (stStmt st))) : ["           called from " ++ place l | l <- stmtCallers (stStmt st)] | Just st <- [foundStmt found]]
  where
    place (Loc file line) = if line > 0 then file ++ ":" ++ show line else file

runWhere :: FilePath -> String -> IO ()
runWhere root text = do
    (bank, address) <- maybe (failWith ["error: " ++ show text ++ " is not an address: write bank:address (03:6A12) or a file offset (0xEA12)"]) pure (parseAddress text)
    b <- built root False
    when (fileOffset bank address >= B.length (builtImage b)) $
        failWith [printf "error: %s is outside the image, which has %d banks" text (B.length (builtImage b) `div` 0x4000)]
    printf "%02X:%04X (file offset $%05X)\n" bank address (fileOffset bank address)
    case findAddress (builtLinked b) bank address of
        Just found -> mapM_ putStrLn (describe found)
        Nothing -> failWith ["  no section covers this address: the image holds the fill value there, or the cartridge header"]

runTilesets :: FilePath -> Bool -> IO ()
runTilesets root check = do
    inputs <- newInputs root
    result <- tilesetPictures inputs
    pictures <- either (\problems -> failWith (map renderDiag problems)) pure result
    _ <- inputsRead inputs
    stale <- fmap concat $ forM' pictures $ \(path, picture) -> do
        let wanted = shadedRows picture
        exists <- doesFileExist (root </> path)
        current <- if exists then (\bytes -> either (const Nothing) (Just . shadedRows) (readPng bytes >>= toShades)) <$> B.readFile (root </> path) else pure Nothing
        if current == Just wanted
            then [] <$ putStrLn ("up to date  " ++ path)
            else
                if check
                    then pure [path]
                    else do
                        png <- either (\why -> failWith ["error: " ++ path ++ ": " ++ why]) pure (writeIndexedPng shades (shadedWidth picture) (shadedHeight picture) wanted)
                        BL.writeFile (root </> path) png
                        [] <$ putStrLn ("written     " ++ path)
    unless (null stale) (failWith (["out of date  " ++ p | p <- stale] ++ ["run: sml tilesets"]))
  where
    forM' xs f = mapM f xs

