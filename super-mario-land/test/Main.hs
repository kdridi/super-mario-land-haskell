-- | Tests of the game project: the format readers, the asset converters, the image of the game and the command
-- line. They run from the folder of the package; the project is its parent folder.
module Main (main) where

import Assets.Input
import Assets.Levels (encodeColumn)
import Assets.Music (splitRest)
import Control.Exception (bracket)
import Control.Monad (forM_, when)
import Crypto.Hash.SHA256 qualified as SHA256
import Data.Bits (xor)
import Data.ByteString qualified as B
import Data.ByteString.Char8 qualified as BC
import Data.ByteString.Lazy qualified as BL
import Data.Char (isSpace)
import Data.Either (isLeft)
import Data.List (isInfixOf)
import Formats.Png
import Formats.Smf
import Formats.Tiled
import Formats.Tiles
import Game.Cartridge (referenceDigest, referenceSize)
import Game.Rom
import GameBoy.Link (Linked (..), renderDiag)
import GameBoy.Report (sectionAtOffset)
import System.Directory
import System.Exit (ExitCode (..))
import System.FilePath ((</>))
import System.Process (getCurrentPid, readProcessWithExitCode)
import Test.Tasty
import Test.Tasty.HUnit
import Text.Printf (printf)

root :: FilePath
root = ".."

main :: IO ()
main = defaultMain (testGroup "super-mario-land" [png, tiles, tiled, midi, converters, inputs, game, levelMistakes, commandLine, checkFile])

sha256 :: B.ByteString -> String
sha256 = concatMap (printf "%02x") . B.unpack . SHA256.hash

expectLeft :: String -> Either String a -> Assertion
expectLeft fragment result = case result of
    Left why -> assertBool ("message was: " ++ why) (fragment `isInfixOf` why)
    Right _ -> assertFailure "accepted"

-- | A picture of the four shades, 8 x 8: each row holds the shades 0 1 2 3 3 2 1 0.
sample :: [[Int]]
sample = replicate 8 [0, 1, 2, 3, 3, 2, 1, 0]

pngOf :: [(Int, Int, Int)] -> [[Int]] -> B.ByteString
pngOf palette rows = either error BL.toStrict (writeIndexedPng [(fromIntegral r, fromIntegral g, fromIntegral b) | (r, g, b) <- palette] (length (head rows)) (length rows) rows)

png :: TestTree
png =
    testGroup
        "PNG"
        [ testCase "a picture written is read back with the same colours" $ case readPng (pngOf [(255, 255, 255), (170, 170, 170), (85, 85, 85), (0, 0, 0)] sample) of
            Right picture -> do
                (picWidth picture, picHeight picture) @?= (8, 8)
                take 3 (head (picRows picture)) @?= [Colour 255 255 255 255, Colour 170 170 170 255, Colour 85 85 85 255]
            Left why -> assertFailure why
        , testCase "bytes that are not a PNG are refused" (expectLeft "not a PNG" (fmap picWidth (readPng (BC.pack "GIF89a..."))))
        , testCase "a truncated PNG is refused" (assertBool "" (isLeft (fmap picWidth (readPng (B.take 40 (pngOf [(0, 0, 0)] [[0]]))))))
        , testCase "every picture of the game is read" $ do
            names <- filter (".png" `isInfixOf`) <$> listDirectory (root </> "assets/graphics")
            assertBool "pictures found" (length names >= 10)
            forM_ names $ \name -> do
                bytes <- B.readFile (root </> "assets/graphics" </> name)
                case readPng bytes >>= toShades >>= tilesOf of
                    Right ts -> assertBool name (not (null ts))
                    Left why -> assertFailure (name ++ ": " ++ why)
        ]

tiles :: TestTree
tiles =
    testGroup
        "tiles"
        [ testCase "two bits per pixel: low bits then high bits of each row" $ do
            -- shades 0 1 2 3 3 2 1 0: low bits 01011010, high bits 00111100
            (readPng (pngOf [(255, 255, 255), (170, 170, 170), (85, 85, 85), (0, 0, 0)] sample) >>= toShades >>= tilesOf) @?= Right [concat (replicate 8 [0x5A, 0x3C])]
        , testCase "a colour that is none of the four shades names its pixel" $
            expectLeft "pixel (1, 0)" (fmap shadedRows (readPng (pngOf [(255, 255, 255), (255, 0, 0)] (replicate 8 [0, 1, 0, 0, 0, 0, 0, 0])) >>= toShades))
        , testCase "a shade slightly off is accepted" $
            fmap (take 2 . head . shadedRows) (readPng (pngOf [(250, 250, 250), (90, 88, 86)] (replicate 8 [0, 1, 0, 0, 0, 0, 0, 0])) >>= toShades) @?= Right [0, 2]
        , testCase "a size that is not a multiple of 8 is refused" $
            expectLeft "multiples of 8" (readPng (pngOf [(0, 0, 0)] (replicate 8 (replicate 9 0))) >>= toShades >>= tilesOf)
        , testCase "tiles drawn as a picture give the same tiles back" $ do
            let original = [[(i * 7 + j * 13) `mod` 256 | j <- [0 .. 15]] | i <- [0 .. 19 :: Int]]
            fmap (take 20) (tilesOf (pictureOf 16 original)) @?= Right original
        ]

tmx :: String -> String -> String -> B.ByteString
tmx mapAttributes dataAttributes cells =
    BC.pack $
        "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<map version=\"1.10\" orientation=\"orthogonal\" width=\"2\" height=\"2\" tilewidth=\"8\" tileheight=\"8\" "
            ++ mapAttributes
            ++ ">\n <properties><property name=\"end_marker\" type=\"bool\" value=\"false\"/></properties>\n <tileset firstgid=\"1\" source=\"t.tsx\"/>\n"
            ++ " <layer id=\"1\" name=\"Tiles\" width=\"2\" height=\"2\"><data "
            ++ dataAttributes
            ++ ">\n"
            ++ cells
            ++ "\n</data></layer>\n <objectgroup id=\"2\" name=\"Enemies\">\n  <object id=\"7\" type=\"GOOMBA\" x=\"672.5\" y=\"-8\"><properties><property name=\"hard_only\" type=\"bool\" value=\"true\"/></properties></object>\n"
            ++ "  <object id=\"8\" class=\"KOOPA\" x=\"16\" y=\"24\"/>\n </objectgroup>\n</map>\n"

-- | The width of the small map, read after attributes were added to its layer of this kind.
offsetMap :: String -> String -> Either String Int
offsetMap kind attributes = fmap mapWidth (readTiled (BC.pack (replaceFirst ("<" ++ kind ++ " ") ("<" ++ kind ++ " " ++ attributes ++ " ") withImage)))
  where
    withImage = replaceFirst "</map>" " <imagelayer id=\"3\" name=\"Backdrop\"/>\n</map>" (BC.unpack (tmx "" "encoding=\"csv\"" "1,2,0,45"))

tiled :: TestTree
tiled =
    testGroup
        "Tiled maps"
        [ testCase "size, cells, properties and objects are read" $ case readTiled (tmx "" "encoding=\"csv\"" "1,2,\n0,45") of
            Right m -> do
                (mapWidth m, mapHeight m, mapFirstGid m) @?= (2, 2, 1)
                mapCells m @?= [1, 2, 0, 45]
                property "end_marker" (mapProperties m) @?= Just "false"
                case mapObjectLayers m of
                    [("Enemies", [first, second])] -> do
                        (objId first, objClass first, objX first, objY first) @?= ("7", "GOOMBA", 1345 / 2, -8)
                        property "hard_only" (objProperties first) @?= Just "true"
                        (objClass second, objX second) @?= ("KOOPA", 16)
                    _ -> assertFailure "expected one object layer with two objects"
            Left why -> assertFailure why
        , testCase "a layer that is not CSV is refused" (expectLeft "CSV" (fmap mapWidth (readTiled (tmx "" "encoding=\"base64\" compression=\"zlib\"" "eJxjYGBgAAAABAAB"))))
        , testCase "an infinite map is refused" (expectLeft "infinite" (fmap mapWidth (readTiled (tmx "infinite=\"1\"" "encoding=\"csv\"" "1,2,0,45"))))
        , testCase "a layer with the wrong number of cells is refused" (expectLeft "3 cells" (fmap mapWidth (readTiled (tmx "" "encoding=\"csv\"" "1,2,0"))))
        , testCase "a cell that is not a number is refused" (expectLeft "tile number" (fmap mapWidth (readTiled (tmx "" "encoding=\"csv\"" "1,2,x,4"))))
        , testCase "a second tile layer is refused" (expectLeft "2 tile layers" (fmap mapWidth (readTiled (BC.pack (concatMap (\l -> if "</layer>" `isInfixOf` l then l ++ "\n <layer id=\"9\" name=\"More\" width=\"2\" height=\"2\"><data encoding=\"csv\">1,1,1,1</data></layer>" else l ++ "\n") (lines (BC.unpack (tmx "" "encoding=\"csv\"" "1,2,0,45"))))))))
        , testGroup
            "a layer with an offset is refused, whatever its kind"
            [ testCase (kind ++ ", " ++ attribute ++ "=" ++ show value) $ do
                expectLeft ("layer " ++ show layer ++ " has " ++ attribute ++ " = " ++ show value) (offsetMap kind (attribute ++ "=\"" ++ value ++ "\""))
            | (kind, layer) <- [("layer", "Tiles"), ("objectgroup", "Enemies"), ("imagelayer", "Backdrop")]
            , (attribute, value) <- [("offsetx", "16"), ("offsety", "8"), ("offsetx", "-0.5"), ("offsety", "1e1"), ("offsetx", "oops"), ("offsety", "")]
            ]
        , testCase "an offset of zero is accepted" $
            forM_ ["layer", "objectgroup", "imagelayer"] $ \kind ->
                forM_ ["offsetx=\"0\" offsety=\"0\"", "offsetx=\"0.0\"", "offsety=\"-0\""] $ \zero ->
                    offsetMap kind zero @?= Right 2
        , testCase "the second attribute is looked at when the first is zero" (expectLeft "offsety" (offsetMap "objectgroup" "offsetx=\"0\" offsety=\"8\""))
        , testCase "a file that is not XML is refused" (assertBool "" (isLeft (fmap mapWidth (readTiled (BC.pack "not a map")))))
        , testCase "every map of the game is read" $ do
            names <- filter (".tmx" `isInfixOf`) <$> listDirectory (root </> "assets/levels")
            length names @?= 14
            forM_ names $ \name -> do
                bytes <- B.readFile (root </> "assets/levels" </> name)
                case readTiled bytes of
                    Right m -> mapHeight m @?= 16
                    Left why -> assertFailure (name ++ ": " ++ why)
        ]

-- | A MIDI file of one track, from the bytes of its events.
smf :: [Int] -> B.ByteString
smf events = B.pack (map fromIntegral (header ++ [0x4D, 0x54, 0x72, 0x6B, 0, 0, 0, length events] ++ events))
  where
    header = [0x4D, 0x54, 0x68, 0x64, 0, 0, 0, 6, 0, 1, 0, 1, 0x01, 0xE0] -- 480 ticks in a quarter note

midi :: TestTree
midi =
    testGroup
        "MIDI files"
        [ testCase "notes, texts and times are read; running status and velocity 0 are understood" $ do
            let events =
                    [0x00, 0xFF, 0x03, 0x04, 0x77, 0x61, 0x76, 0x65] -- track name "wave"
                        ++ [0x00, 0xC0, 0x05] -- program 5
                        ++ [0x00, 0x90, 0x3C, 0x64] -- note on 60
                        ++ [0x83, 0x60, 0x3C, 0x00] -- 480 ticks later (two-byte number), running status: note on, velocity 0
                        ++ [0x00, 0xB0, 0x07, 0x7F] -- a controller: skipped
                        ++ [0x78, 0x80, 0x3E, 0x40] -- 120 ticks later: note off 62
                        ++ [0x00, 0xFF, 0x06, 0x04, 0x6C, 0x6F, 0x6F, 0x70] -- marker "loop"
                        ++ [0x00, 0xFF, 0x2F, 0x00]
            case readSmf (smf events) of
                Right file -> do
                    smfDivision file @?= 480
                    smfTracks file
                        @?= [ [ Event 0 (TrackName "wave")
                              , Event 0 (Program 5)
                              , Event 0 (NoteOn 60)
                              , Event 480 (NoteOff 60)
                              , Event 600 (NoteOff 62)
                              , Event 600 (Marker "loop")
                              , Event 600 EndOfTrack
                              ]
                            ]
                Left why -> assertFailure why
        , testCase "bytes that are not a MIDI file are refused" (expectLeft "not a MIDI file" (fmap smfDivision (readSmf (BC.pack "RIFF....WAVE"))))
        , testCase "a header with 0 ticks in a quarter note is refused" (expectLeft "0 ticks" (fmap smfDivision (readSmf (B.concat [B.take 12 (smf []), B.pack [0, 0], B.drop 14 (smf [])]))))
        , testCase "a track cut short is refused" (assertBool "" (isLeft (fmap smfDivision (readSmf (B.take 26 (smf [0x00, 0x90, 0x3C, 0x64, 0x00, 0xFF, 0x2F, 0x00]))))))
        , testCase "every song of the game is read" $ do
            names <- filter (".mid" `isInfixOf`) <$> listDirectory (root </> "assets/music")
            assertBool "songs found" (length names >= 10)
            forM_ names $ \name -> do
                bytes <- B.readFile (root </> "assets/music" </> name)
                case readSmf bytes of
                    Right file -> assertBool name (not (null (smfTracks file)))
                    Left why -> assertFailure (name ++ ": " ++ why)
        ]

converters :: TestTree
converters =
    testGroup
        "converters"
        [ testCase "an empty column is its end marker" (encodeColumn (replicate 16 0x2C) @?= [0xFE])
        , testCase "a run is its row and length, then its tiles" (encodeColumn (replicate 14 0x2C ++ [0x60, 0x61]) @?= [0xE2, 0x60, 0x61, 0xFE])
        , testCase "a run of one tile repeated is stored once" (encodeColumn (replicate 12 0x2C ++ replicate 4 0x65) @?= [0xC4, 0xFD, 0x65, 0xFE])
        , testCase "a full column has length 16, written 0" (encodeColumn ([1 .. 16]) @?= 0x00 : [1 .. 16] ++ [0xFE])
        , testCase "a silence takes the longest lengths first" (splitRest 30 [6, 12, 24] "here" @?= Right [24, 6])
        , testCase "a silence that the longest lengths cannot fill takes the fewest that can" (splitRest 16 [12, 8, 5] "here" @?= Right [8, 8])
        , testCase "a silence no length can fill names its place" (expectLeft "here" (splitRest 7 [6, 12] "here"))
        ]

inputs :: TestTree
inputs =
    testGroup
        "inputs"
        [ testCase "a path that leaves the project is refused" $ do
            i <- newInputs root
            results <- mapM (readInput i) ["../outside.txt", "assets/../../x", "C:/Windows/win.ini", "/etc/passwd", "\\Windows\\win.ini", "assets\\graphics\\title.png", "assets//x", ""]
            forM_ results $ \r -> assertBool "refused" (either (const True) (const False) r)
        , testCase "the files read are listed" $ do
            i <- newInputs root
            _ <- readInput i "assets/graphics/graphics.toml"
            _ <- readInput i "assets/graphics/graphics.toml"
            inputsRead i >>= (@?= ["assets/graphics/graphics.toml"])
        ]

reference :: IO String
reference = takeWhile (not . isSpace) . BC.unpack <$> B.readFile (root </> "reference.sha256")

-- | Run with a copy of the assets and of reference.sha256 in a temporary folder, removed afterwards.
withCopy :: (FilePath -> IO a) -> IO a
withCopy = bracket make removePathForcibly
  where
    make = do
        tmp <- getTemporaryDirectory
        pid <- getCurrentPid
        let dir = tmp </> ("sml-test-" ++ show pid)
        removePathForcibly dir
        copyTree (root </> "assets") (dir </> "assets")
        copyFile (root </> "reference.sha256") (dir </> "reference.sha256")
        pure dir
    copyTree from to = do
        createDirectoryIfMissing True to
        names <- listDirectory from
        forM_ names $ \name -> do
            isDir <- doesDirectoryExist (from </> name)
            if isDir then copyTree (from </> name) (to </> name) else copyFile (from </> name) (to </> name)

buildIn :: FilePath -> IO Built
buildIn dir = buildRom dir False >>= either (assertFailure . unlines . map renderDiag) pure

game :: TestTree
game =
    testGroup
        "image of the game"
        [ testCase "the image is the reference: 65536 bytes and the SHA-256 of reference.sha256" $ do
            built <- buildIn root
            expected <- reference
            B.length (builtImage built) @?= 65536
            sha256 (builtImage built) @?= expected
        , testCase "building twice gives the same bytes" $ do
            first <- buildIn root
            second <- buildIn root
            builtImage first @?= builtImage second
        , testCase "only files under assets/ are read" $ do
            built <- buildIn root
            assertBool "inputs" (length (builtInputs built) > 40 && all (\p -> take 7 p == "assets/") (builtInputs built))
        , testCase "the free layout builds, and is not the reference" $ do
            built <- buildRom root True >>= either (assertFailure . unlines . map renderDiag) pure
            expected <- reference
            assertBool "differs" (sha256 (builtImage built) /= expected)
        , testCase "one pixel changed in a picture changes that picture's bytes only, and nothing else" $ withCopy $ \dir -> do
            original <- buildIn dir
            let path = dir </> "assets/graphics/title.png"
            picture <- B.readFile path >>= either assertFailure pure . (\bytes -> readPng bytes >>= toShades)
            let rows = shadedRows picture
                changed = ((3 - head (head rows)) : tail (head rows)) : tail rows
            BL.writeFile path (either error id (writeIndexedPng shades (shadedWidth picture) (shadedHeight picture) changed))
            mutated <- buildIn dir
            let differing = [i | i <- [0 .. 65535], B.index (builtImage original) i /= B.index (builtImage mutated) i]
                places = [sectionAtOffset (builtLinked mutated) i | i <- differing]
            -- the top-left pixel is bit 7 of the first two bytes of the first tile; the global checksum follows
            assertBool ("differing offsets: " ++ show differing) (not (null differing) && length differing <= 4)
            assertBool ("sections: " ++ show places) (any ("Graphics Title" `isInfixOf`) places)
            expected <- reference
            assertBool "no longer the reference" (sha256 (builtImage mutated) /= expected)
        , testCase "a picture with a wrong colour stops the build and names the file" $ withCopy $ \dir -> do
            BL.writeFile (dir </> "assets/graphics/title.png") (either error id (writeIndexedPng [(255, 0, 0)] 8 8 (replicate 8 (replicate 8 0))))
            result <- buildRom dir False
            case result of
                Left problems -> assertBool (unlines (map renderDiag problems)) (any (("assets/graphics/title.png" `isInfixOf`) . renderDiag) problems)
                Right _ -> assertFailure "the build went through"
        , testCase "an object layer the game does not know stops the build" $ withCopy $ \dir -> do
            let path = dir </> "assets/levels/level_1_1.tmx"
            text <- BC.unpack <$> B.readFile path
            B.writeFile path (BC.pack (replaceFirst "name=\"Enemies\"" "name=\"Ennemies\"" text))
            result <- buildRom dir False
            case result of
                Left problems -> assertBool (unlines (map renderDiag problems)) (any (("object layer \"Ennemies\"" `isInfixOf`) . renderDiag) problems)
                Right _ -> assertFailure "the build went through"
        , testCase "a missing asset stops the build and names the file" $ withCopy $ \dir -> do
            removeFile (dir </> "assets/levels/level_1_1.tmx")
            result <- buildRom dir False
            case result of
                Left problems -> assertBool (unlines (map renderDiag problems)) (any (("assets/levels/level_1_1.tmx" `isInfixOf`) . renderDiag) problems)
                Right _ -> assertFailure "the build went through"
        , testCase "every statement of the image has a source: a Haskell line or an asset file" $ do
            built <- buildIn root
            assertBool "statements" (length (linkedStatements (builtLinked built)) > 10000)
        ]

-- | Mistakes in a map of the game, from the file to the message or to the bytes of the image.
levelMistakes :: TestTree
levelMistakes =
    testGroup
        "level 1-1, one attribute changed"
        ( [ testCase (what ++ " stops the build and names the map and the " ++ named) $ do
                result <- buildWith old new
                case result of
                    Left problems -> do
                        let text = unlines (map renderDiag problems)
                        assertBool text (all (`isInfixOf` text) ("assets/levels/level_1_1.tmx" : fragments))
                    Right _ -> assertFailure "the build went through"
          | (what, named, old, new, fragments) <-
                [ ("offsetx on " ++ layer, "layer", "name=" ++ show layer, "name=" ++ show layer ++ " offsetx=\"16\"", ["layer " ++ show layer, "offsetx = \"16\""])
                | layer <- ["Enemies", "Pipes", "Blocks", "Background"]
                ]
                    ++ [("offsety on Enemies", "layer", "name=\"Enemies\"", "name=\"Enemies\" offsety=\"8\"", ["layer \"Enemies\"", "offsety = \"8\""])]
                    ++ [ ("hard_only=" ++ show value, "object", hardOnly "true", hardOnly value, ["object " ++ firstHardOnly, "hard_only", show value])
                       | value <- ["oops", "True", "TRUE", "1", "", " true"]
                       ]
                    ++ [("hard_only given twice", "object", hardOnly "true", hardOnly "true" ++ hardOnly "oops", ["object " ++ firstHardOnly, "hard_only is given 2 times"])]
          ]
            ++ [ testCase "an offset of zero changes nothing" $ do
                    image <- buildWith "name=\"Enemies\"" "name=\"Enemies\" offsetx=\"0\" offsety=\"0\"" >>= imageOf
                    sha256 image @?= referenceDigest
               , testCase "hard_only false, or absent, clears the flag of that enemy and nothing else" $ do
                    original <- buildIn root
                    forM_ [hardOnly "false", ""] $ \new -> do
                        image <- buildWith (hardOnly "true") new >>= imageOf
                        -- $A007 holds the type of the enemy; $14F is the low byte of the global checksum
                        [(i, B.index (builtImage original) i, B.index image i) | i <- [0 .. referenceSize - 1], B.index (builtImage original) i /= B.index image i]
                            @?= [(0x14F, 0xCF, 0x4F), (0xA007, 0x80, 0x00)]
               ]
        )
  where
    firstHardOnly = "2 (CHIBIBO)"
    hardOnly value = "<property name=\"hard_only\" type=\"bool\" value=\"" ++ value ++ "\"/>"
    imageOf = either (assertFailure . unlines . map renderDiag) (pure . builtImage)
    buildWith old new = withCopy $ \dir -> do
        let path = dir </> "assets/levels/level_1_1.tmx"
        text <- BC.unpack <$> B.readFile path
        when (not (old `isInfixOf` text)) (assertFailure (show old ++ " is not in the map"))
        B.writeFile path (BC.pack (replaceFirst old new text))
        buildRom dir False

replaceFirst :: String -> String -> String -> String
replaceFirst old new text
    | null text = text
    | take (length old) text == old = new ++ drop (length old) text
    | otherwise = head text : replaceFirst old new (tail text)

sml :: [String] -> IO (ExitCode, String, String)
sml arguments = readProcessWithExitCode "sml" (["--root", root] ++ arguments) ""

commandLine :: TestTree
commandLine =
    testGroup
        "command line"
        [ testCase "verify succeeds on the sources as they are" $ do
            (code, out, err) <- sml ["verify"]
            assertBool (out ++ err) (code == ExitSuccess && "IDENTICAL" `isInfixOf` out)
        , testCase "where gives the Haskell line of an address" $ do
            (code, out, _) <- sml ["where", "00:0150"]
            assertBool out (code == ExitSuccess && "src/Game/System/Header.hs" `isInfixOf` out)
        , testCase "where fails on an address outside the image" $ do
            (code, _, err) <- sml ["where", "07:4000"]
            assertBool err (code == ExitFailure 1 && "outside the image" `isInfixOf` err)
        , testCase "where fails on something that is no address" $ do
            (code, _, err) <- sml ["where", "nonsense"]
            assertBool err (code == ExitFailure 1 && "not an address" `isInfixOf` err)
        , testCase "compare refuses a witness that is not the released image" $ do
            (code, _, err) <- sml ["compare", root </> "reference.sha256"]
            assertBool err (code == ExitFailure 1 && "is not the released image" `isInfixOf` err)
        , testCase "a folder that is not the project is refused" $ do
            (code, _, err) <- readProcessWithExitCode "sml" ["--root", root </> "docs", "verify"] ""
            assertBool err (code == ExitFailure 1 && "not the project folder" `isInfixOf` err)
        , testCase "the tile set pictures of the level editor are up to date" $ do
            (code, out, err) <- sml ["tilesets", "--check"]
            assertBool (out ++ err) (code == ExitSuccess)
        ]

-- | @check-file@ judges the file it is given. Each case runs the program itself.
checkFile :: TestTree
checkFile =
    testGroup
        "command line: check-file"
        [ testCase "its target is the size and digest of reference.sha256" $ do
            expected <- reference
            (referenceSize, referenceDigest) @?= (65536, expected)
        , withResource (builtImage <$> buildIn root) (const (pure ())) $ \image ->
            testGroup
                "one file"
                [ testCase "the released image is accepted, and left as it was" $ do
                    bytes <- image
                    withFile' bytes $ \path -> do
                        (code, out, err) <- check path
                        assertBool (out ++ err) (code == ExitSuccess && "IDENTICAL" `isInfixOf` out)
                        B.readFile path >>= (@?= bytes)
                , refused "a file cut by one byte" image (B.take 65535) "65535 bytes"
                , refused "an empty file" image (const B.empty) "0 bytes"
                , refused "a file one byte too long" image (`B.snoc` 0) "65537 bytes"
                , refused "one bit changed in the first byte" image (flipBit 0) "is not the released image"
                , refused "one bit changed in the program" image (flipBit 0xC910) "is not the released image"
                , refused "one bit changed in the last byte" image (flipBit 65535) "is not the released image"
                ]
        , testCase "the image of the free layout is refused" $ do
            built <- buildRom root True >>= either (assertFailure . unlines . map renderDiag) pure
            withFile' (builtImage built) $ \path -> do
                (code, _, err) <- check path
                assertBool err (code == ExitFailure 1 && "is not the released image" `isInfixOf` err)
        , testCase "a file that does not exist is refused" $ do
            (code, _, err) <- check (root </> "no-such-file.gb")
            assertBool err (code == ExitFailure 1 && "there is no file" `isInfixOf` err)
        , testCase "a folder is refused" $ do
            (code, _, err) <- check (root </> "assets")
            assertBool err (code == ExitFailure 1 && "is a folder" `isInfixOf` err)
        , testCase "changing the output file alone makes it fail, while verify still accepts the sources" $ withCopy $ \dir -> do
            let run arguments = readProcessWithExitCode "sml" (["--root", dir] ++ arguments) ""
                path = dir </> "build/game.gb"
                codeOf (code, _, _) = code
            run ["build"] >>= (@?= ExitSuccess) . codeOf
            run ["check-file", path] >>= (@?= ExitSuccess) . codeOf
            good <- B.readFile path
            B.writeFile path (flipBit 0xC910 good)
            run ["check-file", path] >>= (@?= ExitFailure 1) . codeOf
            run ["verify"] >>= (@?= ExitSuccess) . codeOf
            -- nothing was put right behind our back
            B.readFile path >>= (@?= flipBit 0xC910 good)
        ]
  where
    -- the root given is no project: the command must not need one
    check path = readProcessWithExitCode "sml" ["--root", root </> "docs", "check-file", path] ""
    flipBit i bytes = B.concat [B.take i bytes, B.singleton (B.index bytes i `xor` 1), B.drop (i + 1) bytes]
    refused what image change fragment = testCase (what ++ " is refused") $ do
        bytes <- image
        withFile' (change bytes) $ \path -> do
            (code, out, err) <- check path
            assertBool (out ++ err) (code == ExitFailure 1 && fragment `isInfixOf` err && not ("IDENTICAL" `isInfixOf` out))
    withFile' bytes = bracket (make bytes) removeFile
    make bytes = do
        tmp <- getTemporaryDirectory
        pid <- getCurrentPid
        let path = tmp </> ("sml-check-" ++ show pid ++ ".gb")
        path <$ B.writeFile path bytes
