-- | assets/music: MIDI files and songs.toml become the song data of the sound driver.
--
-- One MIDI file per song, one track per sound channel. Program changes select an entry of [instruments]; markers
-- cut a track into patterns ("pattern 3": the number is the place in the ROM; patterns with equal content are
-- stored once) and "loop" marks where the channel starts again. Text events are hints that reproduce choices of
-- the original data which the notes alone do not tell: see docs/musique.md.
module Assets.Music
    ( convert
    , splitRest
    ) where

import Assets.Input
import Assets.Settings
import Data.Char (isDigit, isSpace, toLower)
import Data.List (elemIndex, isPrefixOf, minimumBy, nub, sortBy, sortOn)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe, isJust, listToMaybe)
import Data.Ord (Down (..), comparing)
import Data.Ratio ((%))
import Formats.Smf
import SM83.Types

folder :: FilePath
folder = "assets/music/"

-- | Track name and channel number.
trackNames :: [(String, Int)]
trackNames = [("channel 1", 0), ("channel 2", 1), ("wave", 2), ("noise", 3)]

hints :: [String]
hints = ["keep length", "restate length", "rest", "no end", "no stop"]

drums :: [(Int, String)]
drums = [(42, "DRUM_1"), (46, "DRUM_2"), (38, "DRUM_3")]

noteNames :: [String]
noteNames = ["C_", "Cs", "D_", "Ds", "E_", "F_", "Fs", "G_", "Gs", "A_", "As", "B_"]

-- | One value of the song data: a byte or a 16-bit word.
data Token = B Operand | W Operand
    deriving (Eq, Show)

noteName :: String -> Int -> Either String String
noteName place n
    | n < 36 || n > 107 = Left (place ++ ": note " ++ show n ++ " is outside C2 (36) - B7 (107)")
    | otherwise = Right (noteNames !! (n `mod` 12) ++ show (n `div` 12 - 1))

-- | Codes for a silence: longest first; when that leaves a remainder no length can fill, the fewest codes that fit.
splitRest :: Int -> [Int] -> String -> Either String [Int]
splitRest gap lengths place
    | left == 0 = Right greedy
    | otherwise = case Map.lookup gap best of
        Just codes -> Right (sortOn Down codes)
        Nothing -> Left (place ++ ": a silence of " ++ show gap ++ " ticks cannot be written with the lengths " ++ show lengths)
  where
    use = sortOn Down (nub [l | l <- lengths, l > 0])
    (greedy, left) = foldl (\(out, rest) l -> (out ++ replicate (rest `div` l) l, rest `mod` l)) ([], gap) use
    best = foldl step (Map.singleton 0 []) [1 .. gap]
    step known n = case [codes ++ [l] | l <- use, Just codes <- [Map.lookup (n - l) known]] of
        [] -> known
        candidates -> Map.insert n (minimumBy (comparing length) candidates) known

-- | An event of a pattern: time in sound ticks, and what happens.
data Ev = Ev Integer EvKind
    deriving (Eq)

data EvKind = On Int | Off Int | Prog Int | Hint String | Start
    deriving (Eq)

-- | The data of one pattern. @events@ are in file order; @end@ is where the pattern stops.
patternTokens :: [Ev] -> Integer -> [Int] -> Int -> Map.Map Int [Token] -> String -> Either String [Token]
patternTokens events end lengths channel instruments place = do
    (out, current, now) <- go events [] start t0
    (out', _) <- if now < end then rests out current now end else Right (out, current)
    Right (out' ++ [B (Sym "SND_END") | not (any (elem "no end") (Map.elems hintsAt))])
  where
    noise = channel == 3
    isWave tokens = or [True | W _ <- tokens]
    t0 = case events of
        Ev t _ : _ -> t
        [] -> end
    hintsAt = Map.fromListWith (flip (++)) [(t, [h]) | Ev t (Hint h) <- events]
    hintAt t h = h `elem` Map.findWithDefault [] t hintsAt
    -- the length in force: unknown, "whatever the pattern before left" or an index of the length table
    start = if hintAt t0 "keep length" then Kept else Unknown

    put out current ticks name t = case elemIndex (fromInteger ticks) lengths of
        Nothing -> Left (place ++ ": " ++ describe name ++ " at tick " ++ show t ++ " lasts " ++ show ticks ++ " ticks; the song's lengths are " ++ show lengths)
        Just i -> case current of
            Kept -> Right (out ++ [B name], Index i)
            Index j | i == j && not (hintAt t "restate length") -> Right (out ++ [B name], Index i)
            _ -> Right (out ++ [B (Bin Add (Sym "SND_LEN") (Lit (toInteger i))), B name], Index i)
    describe name = case name of
        Sym s -> s
        _ -> show name

    rests out current from to =
        let cuts = from : sortBy compare [t | (t, hs) <- Map.toList hintsAt, from < t, t < to, "rest" `elem` hs] ++ [to]
            piece (o, c) (x, y) = do
                codes <- splitRest (fromInteger (y - x)) lengths place
                (o', c', _) <- foldl (\acc n -> acc >>= \(o1, c1, at') -> (\(o2, c2) -> (o2, c2, at' + toInteger n)) <$> put o1 c1 (toInteger n) (Sym "REST") at') (Right (o, c, x)) codes
                Right (o', c')
         in foldl (\acc span' -> acc >>= \oc -> piece oc span') (Right (out, current)) (zip cuts (drop 1 cuts))

    go [] out current now = Right (out, current, now)
    go (Ev t kind : rest) out current now = case kind of
        Prog v -> do
            (out1, current1, now1) <- if t > now then (\(o, c) -> (o, c, t)) <$> rests out current now t else Right (out, current, now)
            tokens <- maybe (Left (place ++ ": no instrument has the program number " ++ show v)) Right (Map.lookup v instruments)
            -- the driver reads the three bytes of an instrument as the channel wants them, whatever the instrument
            if channel /= 3 && isWave tokens /= (channel == 2)
                then Left (place ++ ": program " ++ show v ++ " is " ++ (if isWave tokens then "a wave instrument: it can only be used on the track 'wave'" else "not a wave instrument: the track 'wave' cannot use it"))
                else Right ()
            go rest (out1 ++ tokens) current1 now1
        On v -> do
            if t < now then Left (place ++ ": two notes sound together at tick " ++ show t ++ "; a channel plays one note at a time") else Right ()
            (out1, current1) <- if t > now then rests out current now t else Right (out, current)
            let off = fromMaybe end (listToMaybe [x | Ev x (Off w) <- rest, w == v])
            name <-
                if noise
                    then maybe (Left (place ++ ": drum note " ++ show v ++ " is not one of " ++ show (sortOn id (map fst drums)))) Right (lookup v drums)
                    else noteName place v
            (out2, current2) <- put out1 current1 (off - t) (Sym name) t
            go rest out2 current2 off
        _ -> go rest out current now

data Length = Unknown | Kept | Index Int

-- | The patterns of one channel, where it loops, and whether its list of patterns has no end marker.
data Channel = Channel [(Int, [Token])] (Maybe Int) Bool

readSong :: String -> Smf -> Int -> [Int] -> Map.Map Int [Token] -> Either String [Maybe Channel]
readSong fileName smf quarter lengths instruments = do
    found <- mapM oneTrack (smfTracks smf)
    -- when two tracks have the same name the later one counts
    Right [listToMaybe (reverse [ch | Just (c', ch) <- found, c' == c]) | c <- [0 .. 3]]
  where
    oneTrack events = do
        let name = map toLower (fromMaybe "" (listToMaybe [n | Event _ (TrackName n) <- events]))
        case lookup name trackNames of
            Nothing
                | or [True | Event _ (NoteOn _) <- events] -> Left (fileName ++ ": track '" ++ name ++ "' has notes; tracks must be named " ++ show (map fst trackNames))
                | otherwise -> Right Nothing
            Just c -> do
                let scaled = [(round (t * toInteger quarter % toInteger (smfDivision smf)) :: Integer, what) | Event t what <- events]
                    end = maximum (0 : map fst scaled)
                    (parts, loop, unterminated) = foldl collectParts ([], Nothing, False) scaled
                case [s | (_, Marker s) <- scaled, "pattern" `isPrefixOf` s, not (all isDigit (trim (drop 7 s)))] of
                    s : _ -> Left (fileName ++ ", " ++ name ++ ": marker " ++ show s ++ " is not written \"pattern N\"")
                    [] -> Right ()
                if loop == Just (length parts) && not (null parts)
                    then Left (fileName ++ ", " ++ name ++ ": the marker \"loop\" comes after the last pattern")
                    else Right ()
                if null parts
                    then Right Nothing
                    else do
                        let starts = [t | (_, t, _) <- parts]
                            stops = drop 1 starts ++ [end]
                        patterns <- mapM (onePattern c name) (zip parts stops)
                        Right (Just (c, Channel patterns loop unterminated))

    onePattern c name ((number, t, events), stop) = do
        let events' = case events of
                Ev first _ : _ | first <= t -> events
                _ -> Ev t Start : events
        tokens <- patternTokens events' stop lengths c instruments (fileName ++ ", " ++ name ++ ", pattern " ++ show number)
        Right (number, tokens)

    -- parts: (pattern number, start, events), oldest first
    collectParts (parts, loop, unterminated) (t, what) = case what of
        Text s | s `notElem` hints -> (parts, loop, unterminated) -- written by an editor
        Marker s | "pattern" `isPrefixOf` s -> (parts ++ [(patternNumber (drop 7 s), t, [])], loop, unterminated)
        Marker "loop" -> (parts, Just (length parts), unterminated)
        Text "no stop" -> (parts, loop, True)
        NoteOn v -> (append (Ev t (On v)), loop, unterminated)
        Program v -> (append (Ev t (Prog v)), loop, unterminated)
        Text s -> (append (Ev t (Hint s)), loop, unterminated)
        NoteOff v ->
            let parts' = if null parts then [(0, 0, [])] else parts
                (_, _, lastEvents) = last parts'
                belongsBefore = not (or [True | Ev _ (On w) <- lastEvents, w == v]) && length parts' > 1
             in if belongsBefore
                    then (init (init parts') ++ [addTo (last (init parts')) (Ev t (Off v)), last parts'], loop, unterminated)
                    else (init parts' ++ [addTo (last parts') (Ev t (Off v))], loop, unterminated)
        _ -> (parts, loop, unterminated)
      where
        append ev =
            let parts' = if null parts then [(0, 0, [])] else parts
             in init parts' ++ [addTo (last parts') ev]
        addTo (n, s, evs) ev = (n, s, evs ++ [ev])
    -- "pattern" alone is a pattern without number
    patternNumber s = case trim s of
        digits | not (null digits), all isDigit digits -> read digits
        _ -> 0
    trim = dropWhile isSpace . reverse . dropWhile isSpace . reverse

data Song = Song
    { songName :: String
    , songFile :: String
    , songLengths :: String
    , songQuarter :: Int
    }

convert :: Inputs -> IO (Convert Source)
convert inputs = do
    let settingsPath = folder ++ "songs.toml"
    bytes <- readInput inputs settingsPath
    case bytes >>= readSettings settingsPath >>= settingsOf settingsPath of
        Left problems -> pure (Left problems)
        Right (lengthTables, lengthOrder, instruments, songs, order) -> do
            loaded <- mapM (\s -> fmap ((,) s) <$> load (folder ++ songFile s)) songs
            pure (collect loaded >>= build settingsPath lengthTables lengthOrder instruments order)
  where
    load path = do
        bytes <- readInput inputs path
        pure (bytes >>= at path . readSmf)

type Instruments = Map.Map Int [Token]

settingsOf :: FilePath -> Settings -> Convert ([(String, [Int])], [String], Instruments, [Song], [(String, String)])
settingsOf path settings = do
    lengthsTable <- field settings "note_lengths" >>= asTable
    lengthTables <- mapM (\(name, v) -> (,) name <$> (asList v >>= mapM asInt)) (entries lengthsTable)
    -- a length is chosen by a command that holds its place in the table in four bits
    case [name | (name, table) <- lengthTables, length table > 16] of
        name : _ -> failAt path ("note_lengths." ++ name ++ " has more than 16 lengths: the driver can select 16")
        [] -> Right ()
    layout <- field settings "layout" >>= asTable
    lengthOrder <- field layout "note_lengths" >>= asList >>= mapM asText
    order <- field layout "order" >>= asList >>= mapM asText >>= mapM entry
    songsTable <- field settings "songs" >>= asTable
    songs <- mapM song (entries songsTable)
    instrumentsTable <- field settings "instruments" >>= asTable
    described <- mapM instrument (entries instrumentsTable)
    instruments <- foldl (\acc (name, program, tokens) -> acc >>= \m -> if Map.member program m then failAt path ("instrument " ++ name ++ ": program " ++ show program ++ " is used twice") else Right (Map.insert program tokens m)) (Right Map.empty) described
    if sortOn id lengthOrder /= sortOn id (map fst lengthTables)
        then failAt path "layout.note_lengths must name every table of [note_lengths] once: it gives their order in the ROM"
        else Right ()
    Right (lengthTables, lengthOrder, instruments, songs, order)
  where
    entry s = case words s of
        [kind, name] | kind `elem` ["header", "data"] -> Right (kind, name)
        _ -> failAt path ("layout.order: " ++ show s ++ " is not written \"header Name\" or \"data Name\"")
    song (name, v) = do
        table <- asTable v
        Song name <$> (field table "file" >>= asText) <*> (field table "lengths" >>= asText) <*> (field table "quarter" >>= asInt)
    instrument (name, v) = do
        table <- asTable v
        program <- field table "program" >>= asInt
        case optional table "wave" of
            Just wave -> do
                label <- asText wave
                level <- field table "level" >>= asInt
                Right (name, program, [B (Sym "SND_SET"), W (Sym label), B (lit level)])
            Nothing -> do
                envelope <- field table "envelope" >>= asInt
                modulation <- field table "modulation" >>= asInt
                duty <- field table "duty_length" >>= asInt
                Right (name, program, [B (Sym "SND_SET"), B (lit envelope), B (lit modulation), B (lit duty)])

lit :: Int -> Operand
lit = Lit . toInteger

build :: FilePath -> [(String, [Int])] -> [String] -> Instruments -> [(String, String)] -> [(Song, Smf)] -> Convert Source
build settingsPath lengthTables lengthOrder instruments order songs = do
    parts <- mapM oneSong songs
    let headers = Map.fromList [(songName s, h) | (s, h, _) <- parts]
        datas = Map.fromList [(songName s, d) | (s, _, d) <- parts]
        names = sortOn id (map (songName . fst) songs)
        -- what the layout does not name follows, in alphabetical order
        full = order ++ [(kind, n) | kind <- ["header", "data"], n <- names, (kind, n) `notElem` order]
    case [n | (_, n) <- order, n `notElem` names] of
        n : _ -> failAt settingsPath ("layout.order names the song " ++ show n ++ ", which [songs] does not describe")
        [] -> Right ()
    let st = Stmt (Loc settingsPath 0) []
        lengthsSection =
            Section
                "Note Lengths"
                ROMX
                Nothing
                (concat [[st (Label ("NoteLengths_" ++ n)), st (Db (map lit (fromMaybe [] (lookup n lengthTables))))] | n <- lengthOrder])
        songsSection = Section "Songs" ROMX Nothing (concat [(if kind == "header" then headers else datas) Map.! n | (kind, n) <- full])
    Right (Source "assets/music" [] [lengthsSection, songsSection])
  where
    oneSong (song, smf) = do
        let path = folder ++ songFile song
            st = Stmt (Loc path 0) []
            name = songName song
        lengths <- maybe (failAt settingsPath ("song " ++ name ++ ": there is no length table " ++ songLengths song)) Right (lookup (songLengths song) lengthTables)
        channels <- at path (readSong (songFile song) smf (songQuarter song) lengths instruments)
        let -- every distinct pattern, with the number its marker gave it (or a place after all numbered ones)
            numbered = foldl (\known (number, tokens) -> if isJust (lookup tokens known) then known else known ++ [(tokens, if number /= 0 then number else 1000 + length known)]) [] (concat [ps | Just (Channel ps _ _) <- channels])
            labels = [(tokens, "Music_" ++ name ++ "_p" ++ show i) | (i, (tokens, _)) <- zip [1 :: Int ..] (sortOn snd numbered)]
            labelOf tokens = fromMaybe "?" (lookup tokens labels)
            heads = [fmap (const ("Music_" ++ name ++ "_ch" ++ show i)) ch | (i, ch) <- zip [1 :: Int ..] channels]
            channelData (Just headLabel, Just (Channel patterns loop unterminated)) =
                st (Label headLabel)
                    : concat [[st (Label ".loop") | loop == Just j] ++ [st (Dw [Sym (labelOf tokens)])] | (j, (_, tokens)) <- zip [0 ..] patterns]
                    ++ case loop of
                        Just _ -> [st (Dw [Sym "SND_ORDER_LOOP", Sym (headLabel ++ ".loop")])]
                        Nothing -> [st (Dw [Sym "SND_ORDER_STOP"]) | not unterminated]
            channelData _ = []
            patternData = concat [st (Label label) : map st (tokenItems tokens) | (tokens, label) <- labels]
            header =
                [ st (Label ("Song_" ++ name))
                , st (Db [Lit 0])
                , st (Dw [Sym ("NoteLengths_" ++ songLengths song)])
                , st (Dw [maybe (Lit 0) Sym h | h <- heads])
                ]
        Right (song, header, concatMap channelData (zip heads channels) ++ patternData)

-- | Bytes are grouped in @db@ statements, words stand alone.
tokenItems :: [Token] -> [Item]
tokenItems tokens = case span isByte tokens of
    ([], []) -> []
    ([], W x : rest) -> Dw [x] : tokenItems rest
    (bytes, rest) -> Db [x | B x <- bytes] : tokenItems rest
  where
    isByte t = case t of
        B _ -> True
        W _ -> False
