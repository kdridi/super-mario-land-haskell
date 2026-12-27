-- | From sections of SM83 statements to the bytes of a cartridge.
--
-- The linker is given every module of a program ('Source'), its shared constants ('Include') and a placement
-- ('BankPlan'): which section goes in which bank, in which order, and the few addresses that are fixed. It works
-- out the size of each section, gives every label its bank and address, evaluates every expression and encodes
-- every statement. It stops with all the problems it found, each with the place in the sources it comes from.
--
-- Rules it follows, chosen to match what the game sources were first written for (RGBDS), and stated here because
-- they decide bytes:
--
-- * A constant (@equ@) must be worth a number where it is defined: it may use constants defined before it, not
--   labels. Constants of the includes are seen by every module; constants of a module by that module only.
-- * Labels are seen by every module. A local label (@.name@) belongs to the last global label of its module.
-- * @here@ is the address of the statement it is written in.
-- * A byte value must be within -128 to 255 and a word within -32768 to 65535; nothing is truncated silently.
-- * Bytes of the image that no section covers hold the fill value.
module GameBoy.Link
    ( -- * What to link
      Program (..)
    , BankPlan (..)
    , Place (..)
    , OrgWhy (..)
    , withoutHistoricAddresses
    , withoutSections
      -- * The result
    , Linked (..)
    , PlacedSection (..)
    , PlacedStmt (..)
    , Symbol (..)
    , link
      -- * Problems
    , Diag (..)
    , renderDiag
      -- * The memory map
    , regionStart
    , regionEnd
    , bankSize
    ) where

import Data.ByteString qualified as B
import Data.Either (partitionEithers)
import Data.List (foldl', isPrefixOf, sortOn)
import Data.Map.Strict qualified as Map
import Data.Maybe (mapMaybe)
import SM83.Encode
import SM83.Expr
import SM83.Types

-- | A whole program.
data Program = Program
    { progIncludes :: [Include]
    , progSources :: [Source]
    , progLayout :: [BankPlan]
    , progFill :: Int
    -- ^ the byte put where no section is, and in @ds@ without a value
    }

-- | The sections of one ROM bank, in order of address.
data BankPlan = BankPlan
    { planRegion :: Region
    -- ^ 'ROM0' (bank 0, from $0000) or 'ROMX' (from $4000)
    , planBank :: Int
    , planPlaces :: [Place]
    }
    deriving (Eq, Show)

data Place
    = -- | the next section, right after what precedes
      Place String
    | -- | continue at this address: the address, why it is fixed, and a few words for the reader
      Org Integer OrgWhy String
    deriving (Eq, Show)

data OrgWhy
    = -- | the hardware or the program needs this address
      Fixed
    | -- | only the released image explains this address (a gap); a program free to move can drop it
      Historic
    deriving (Eq, Show)

-- | The same placement without the addresses that only reproduce a released image.
withoutHistoricAddresses :: [BankPlan] -> [BankPlan]
withoutHistoricAddresses = map (\p -> p {planPlaces = filter keep (planPlaces p)})
  where
    keep (Org _ Historic _) = False
    keep _ = True

-- | The same placement without the sections whose name satisfies the test.
withoutSections :: (String -> Bool) -> [BankPlan] -> [BankPlan]
withoutSections gone = map (\p -> p {planPlaces = filter keep (planPlaces p)})
  where
    keep (Place name) = not (gone name)
    keep _ = True

-- | A problem, and where it comes from: the statement first, then the calls that led to it.
data Diag = Diag
    { diagPlaces :: [Loc]
    , diagText :: String
    }
    deriving (Eq, Show)

-- | @file:line: text@, then one line per caller.
renderDiag :: Diag -> String
renderDiag (Diag places text) = case places of
    [] -> text
    p : callers -> place p ++ ": " ++ text ++ concatMap (\c -> "\n    called from " ++ place c) callers
  where
    place (Loc file line) = if line > 0 then file ++ ":" ++ show line else file

data PlacedSection = PlacedSection
    { psName :: String
    , psModule :: String
    , psRegion :: Region
    , psBank :: Int
    , psAddress :: Integer
    , psSize :: Int
    }
    deriving (Eq, Show)

-- | A statement and where it ended up. Labels and assertions have size 0.
data PlacedStmt = PlacedStmt
    { stSection :: String
    , stBank :: Int
    , stAddress :: Integer
    , stSize :: Int
    , stStmt :: Stmt
    }
    deriving (Eq, Show)

data Symbol = Symbol
    { symName :: String
    , symBank :: Int
    , symAddress :: Integer
    , symLoc :: Loc
    }
    deriving (Eq, Show)

data Linked = Linked
    { linkedRom :: B.ByteString
    , linkedSections :: [PlacedSection]
    -- ^ ROM and RAM sections, by bank and address
    , linkedSymbols :: [Symbol]
    -- ^ every label
    , linkedStatements :: [PlacedStmt]
    -- ^ every statement of the ROM sections, by bank and address
    , linkedConstants :: Map.Map String Integer
    -- ^ the constants of the includes
    }

bankSize :: Int
bankSize = 0x4000

regionStart, regionEnd :: Region -> Integer
regionStart r = case r of
    ROM0 -> 0x0000
    ROMX -> 0x4000
    WRAM0 -> 0xC000
    WRAMX -> 0xD000
    HRAM -> 0xFF80
-- | First address after the region.
regionEnd r = case r of
    ROM0 -> 0x4000
    ROMX -> 0x8000
    WRAM0 -> 0xD000
    WRAMX -> 0xE000
    HRAM -> 0xFFFF

isRom :: Region -> Bool
isRom r = r == ROM0 || r == ROMX

-- * Pass 1: constants and sizes

type Consts = Map.Map String Integer

-- | Read constants and character map entries in order; each may use the ones before it.
readConstants :: (Consts, Charmap) -> [Stmt] -> ([Diag], (Consts, Charmap))
readConstants start = foldl' step ([], start)
  where
    step (ds, (consts, chars)) (Stmt loc callers item) =
        let problem text = (ds ++ [Diag (loc : callers) text], (consts, chars))
            env = constantsOnly consts chars
         in case item of
                Equ name x
                    | Map.member name consts -> problem ("constant " ++ name ++ " is defined twice")
                    | otherwise -> case eval env x of
                        Right v -> (ds, (Map.insert name v consts, chars))
                        Left why -> problem ("constant " ++ name ++ ": " ++ why ++ " (a constant may use the constants before it, not labels)")
                Charmap s x -> case eval env x of
                    Right v -> (ds, (consts, Map.insert s v chars))
                    Left why -> problem ("character map entry " ++ show s ++ ": " ++ why)
                _ -> problem "only constants and character map entries can be written here"

isDefinition :: Stmt -> Bool
isDefinition (Stmt _ _ item) = case item of
    Equ _ _ -> True
    Charmap _ _ -> True
    _ -> False

-- | A statement with what pass 1 learned about it.
data Sized = Sized
    { szStmt :: Stmt
    , szOffset :: Int
    -- ^ from the start of its section
    , szSize :: Int
    , _szScope :: String
    -- ^ the global label it comes after
    , _szPieces :: [Piece]
    -- ^ for an instruction
    }

data Measured = Measured
    { mModule :: String
    , mSection :: Section
    , mConsts :: Consts
    , mChars :: Charmap
    , mItems :: [Sized]
    , mSize :: Int
    , mLabels :: [(String, Int, Loc)]
    }

measureSource :: (Consts, Charmap) -> Source -> ([Diag], [Measured])
measureSource global (Source name ownConstants sections) = (constDiags ++ concat sectionDiags, measured)
  where
    inBodies = [st | sec <- sections, st <- secBody sec, isDefinition st]
    (constDiags, (consts, chars)) = readConstants global (ownConstants ++ inBodies)
    env = constantsOnly consts chars
    (_, results) = foldl' oneSection ("", []) sections
    (sectionDiags, measured) = unzip (reverse results)

    oneSection (scope, acc) sec =
        let (scope', _, ds, items, labels) = foldl' oneStmt (scope, 0, [], [], []) (secBody sec)
            sized = reverse items
            size = sum (map szSize sized)
         in (scope', (reverse ds, Measured name sec consts chars sized size (reverse labels)) : acc)

    oneStmt (scope, offset, ds, items, labels) st@(Stmt loc callers item) =
        let problem text = Diag (loc : callers) text
            plain size = (scope, offset + size, ds, Sized st offset size scope [] : items, labels)
            failed text = (scope, offset, problem text : ds, Sized st offset 0 scope [] : items, labels)
         in case item of
                Label l
                    | "." `isPrefixOf` l && null scope -> failed ("local label " ++ l ++ " comes before any global label")
                    | "." `isPrefixOf` l -> (scope, offset, ds, Sized st offset 0 scope [] : items, (scope ++ l, offset, loc) : labels)
                    | '.' `elem` l -> (scope, offset, ds, Sized st offset 0 scope [] : items, (l, offset, loc) : labels)
                    | otherwise -> (l, offset, ds, Sized st offset 0 l [] : items, (l, offset, loc) : labels)
                Op i -> case encode i of
                    Right pieces ->
                        let size = encodedSize pieces
                         in (scope, offset + size, ds, Sized st offset size scope pieces : items, labels)
                    Left why -> failed why
                Db [] -> plain 1
                Dw [] -> plain 2
                Db xs -> case sum <$> mapM byteCount xs of
                    Right n -> plain n
                    Left why -> failed why
                Dw xs -> plain (2 * length xs)
                Ds n _ -> case eval env n of
                    Right v
                        | v >= 0 && v <= 0x10000 -> plain (fromInteger v)
                        | otherwise -> failed ("ds: " ++ show v ++ " bytes")
                    Left why -> failed ("ds: the size must be known from constants alone: " ++ why)
                Assert _ _ -> plain 0
                Equ _ _ -> plain 0
                Charmap _ _ -> plain 0
    byteCount x = case x of
        Str s -> length <$> encodeText chars s
        _ -> Right 1

-- * Pass 2: placement

type Placement = Map.Map String (Int, Integer)

place :: [BankPlan] -> [Measured] -> ([Diag], Placement)
place plans measured = (duplicates ++ placedTwice ++ concat planDiags ++ unplaced ++ ramDiags, Map.fromList (concat placed ++ ramPlaced))
  where
    byName = Map.fromList [(secName (mSection m), m) | m <- measured]
    duplicates =
        [ Diag (sectionLoc m) ("section " ++ show n ++ " is defined more than once")
        | (n, m : _ : _) <- Map.toList (Map.fromListWith (flip (++)) [(secName (mSection m), [m]) | m <- measured])
        ]
    placedTwice =
        [ Diag (maybe [] sectionLoc (Map.lookup n byName)) ("section " ++ show n ++ " is placed " ++ show (length ps) ++ " times: name it once in the placement")
        | (n, ps@(_ : _ : _)) <- Map.toList (Map.fromListWith (++) [(n, [()]) | Place n <- concatMap planPlaces plans])
        ]
    (planDiags, placed) = unzip (map onePlan plans)
    placedNames = Map.fromList [(n, ()) | Place n <- concatMap planPlaces plans]
    unplaced =
        [ Diag (sectionLoc m) ("section " ++ show (secName sec) ++ " has no place: name it in the placement of a bank")
        | m <- measured
        , let sec = mSection m
        , isRom (secRegion sec)
        , not (Map.member (secName sec) placedNames)
        ]

    onePlan (BankPlan region bank places) =
        let (_, _, ds, out) = foldl' step (regionStart region, "the start of the bank", [], []) places
            where_ = show region ++ " bank " ++ show bank
            step (cursor, before, ds', out') p = case p of
                Org addr _ _
                    | addr < cursor ->
                        ( cursor
                        , before
                        , Diag [] (where_ ++ ": " ++ before ++ " ends at " ++ hex4 cursor ++ ", " ++ show (cursor - addr) ++ " bytes past the fixed address " ++ hex4 addr ++ " that follows it") : ds'
                        , out'
                        )
                    | addr > regionEnd region -> (cursor, before, Diag [] (where_ ++ ": fixed address " ++ hex4 addr ++ " is outside the bank") : ds', out')
                    | otherwise -> (addr, before, ds', out')
                Place name -> case Map.lookup name byName of
                    Nothing -> (cursor, before, Diag [] (where_ ++ ": the placement names section " ++ show name ++ ", which no module defines") : ds', out')
                    Just m
                        | secRegion (mSection m) /= region ->
                            (cursor, before, Diag (sectionLoc m) ("section " ++ show name ++ " is declared " ++ show (secRegion (mSection m)) ++ " but placed in " ++ where_) : ds', out')
                        | otherwise ->
                            let end = cursor + toInteger (mSize m)
                                over =
                                    [ Diag (sectionLoc m) (where_ ++ " is full: section " ++ show name ++ " (" ++ show (mSize m) ++ " bytes) would end at " ++ hex4 end ++ ", " ++ show (end - regionEnd region) ++ " bytes past the end of the bank")
                                    | end > regionEnd region
                                    ]
                                        ++ [ Diag (sectionLoc m) ("section " ++ show name ++ " is declared at " ++ hex4 a ++ ", but its place in " ++ where_ ++ " is " ++ hex4 cursor)
                                           | Just a <- [secAddress (mSection m)]
                                           , a /= cursor
                                           ]
                             in (end, "section " ++ show name, over ++ ds', (name, (bank, cursor)) : out')
         in (reverse ds, reverse out)

    ram = [m | m <- measured, not (isRom (secRegion (mSection m)))]
    ramPlaced = [(secName (mSection m), (ramBank (secRegion (mSection m)), a)) | m <- ram, Just a <- [secAddress (mSection m)]]
    ramBank r = if r == WRAMX then 1 else 0
    ramDiags =
        [Diag (sectionLoc m) ("RAM section " ++ show (secName (mSection m)) ++ " needs an address (sectionAt)") | m <- ram, Nothing <- [secAddress (mSection m)]]
            ++ [ Diag (sectionLoc m) ("RAM section " ++ show (secName sec) ++ " (" ++ hex4 a ++ ", " ++ show (mSize m) ++ " bytes) is not within " ++ show (secRegion sec) ++ " (" ++ hex4 (regionStart (secRegion sec)) ++ " to " ++ hex4 (regionEnd (secRegion sec) - 1) ++ ")")
               | m <- ram
               , let sec = mSection m
               , Just a <- [secAddress sec]
               , a < regionStart (secRegion sec) || a + toInteger (mSize m) > regionEnd (secRegion sec)
               ]
            ++ overlaps (sortOn fst [(a, m) | m <- ram, Just a <- [secAddress (mSection m)]])
    overlaps ((a, m) : rest@((b, n) : _))
        | a + toInteger (mSize m) > b =
            Diag (sectionLoc n) ("RAM section " ++ show (secName (mSection n)) ++ " at " ++ hex4 b ++ " overlaps section " ++ show (secName (mSection m)) ++ ", which ends at " ++ hex4 (a + toInteger (mSize m) - 1)) : overlaps rest
        | otherwise = overlaps rest
    overlaps _ = []

sectionLoc :: Measured -> [Loc]
sectionLoc m = case mItems m of
    s : _ -> [stmtLoc (szStmt s)]
    [] -> []

hex4 :: Integer -> String
hex4 v
    | v < 0 = '-' : hex4 (negate v)
    | otherwise = '$' : replicate (4 - length digits) '0' ++ digits
  where
    digits = go v ""
    go n acc
        | n < 16 = digit n : acc
        | otherwise = go (n `div` 16) (digit (n `mod` 16) : acc)
    digit n = "0123456789ABCDEF" !! fromInteger n

-- * Pass 3: symbols and bytes

-- | Link a program, or say everything that is wrong with it.
link :: Program -> Either [Diag] Linked
link (Program includes sources layout fill)
    | null problems = Right (Linked rom sections symbols statements globalConsts)
    | otherwise = Left problems
  where
    problems = includeDiags ++ concat measureDiags ++ placeDiags ++ symbolDiags ++ concat encodeDiags ++ bankDiags

    (includeDiags, global@(globalConsts, _)) = readConstants (Map.empty, Map.empty) (concatMap incBody includes)
    (measureDiags, measuredLists) = unzip (map (measureSource global) sources)
    measured = concat measuredLists
    (placeDiags, placement) = place layout measured

    -- labels
    labelList =
        [ (name, (bank, base + toInteger offset, loc))
        | m <- measured
        , Just (bank, base) <- [Map.lookup (secName (mSection m)) placement]
        , (name, offset, loc) <- mLabels m
        ]
    labels = Map.fromList labelList
    symbolDiags =
        [ Diag [loc2, loc1] ("label " ++ name ++ " is defined twice")
        | (name, (_, _, loc1) : (_, _, loc2) : _) <- Map.toList (Map.fromListWith (flip (++)) [(n, [v]) | (n, v) <- labelList])
        ]
            ++ [Diag [loc] (name ++ " is both a label and a constant") | (name, (_, _, loc)) <- Map.toList labels, Map.member name globalConsts]
            -- a constant of a module would hide the label, in that module only
            ++ [ Diag [loc] (name ++ " is both a label and a constant of module " ++ moduleName)
               | ((moduleName, name), loc) <- Map.toList (Map.fromList [((mModule m, name), loc) | m <- measured, name <- Map.keys (Map.difference (mConsts m) globalConsts), Just (_, _, loc) <- [Map.lookup name labels]])
               ]
    symbols = sortOn (\s -> (symBank s, symAddress s, symName s)) [Symbol n b a loc | (n, (b, a, loc)) <- Map.toList labels]

    envFor m scope here =
        Env
            { envValue = \name -> case Map.lookup name (mConsts m) of
                Just v -> Right v
                Nothing -> case Map.lookup name labels of
                    Just (_, a, _) -> Right a
                    Nothing -> Left ("undefined name: " ++ name)
            , envBank = \name -> case Map.lookup name labels of
                Just (b, _, _) -> Right (toInteger b)
                Nothing -> Left ("bank: undefined label: " ++ name)
            , envScope = scope
            , envHere = Just here
            , envChars = mChars m
            }

    -- bytes
    (encodeDiags, encoded) = unzip (mapMaybe encodeSection measured)
    encodeSection m = do
        (bank, base) <- Map.lookup (secName (mSection m)) placement
        let rom = isRom (secRegion (mSection m))
            results = map (encodeStmt m rom base) (mItems m)
            (ds, chunks) = partitionEithers results
            placedSection = PlacedSection (secName (mSection m)) (mModule m) (secRegion (mSection m)) bank base (mSize m)
            stmts = [PlacedStmt (secName (mSection m)) bank (base + toInteger (szOffset s)) (szSize s) (szStmt s) | rom, s <- mItems m, keepInMap (szStmt s)]
        Just (concat ds, (placedSection, concat chunks, stmts))

    keepInMap (Stmt _ _ item) = case item of
        Equ _ _ -> False
        Charmap _ _ -> False
        _ -> True

    encodeStmt m rom base (Sized (Stmt loc callers item) offset size scope pieces) =
        let here = base + toInteger offset
            env = envFor m scope here
            value = eval env
            bad text = Left [Diag (loc : callers) text]
            sized bytes
                | length bytes == size = Right bytes
                | otherwise = bad ("internal error: " ++ show (length bytes) ++ " bytes encoded where " ++ show size ++ " were measured")
            inRom r = if rom then r else bad "a RAM section can only hold labels and reserved bytes (ds, or db and dw without a value)"
            byte what x = do
                v <- value x
                if v < -128 || v > 255 then Left (what ++ ": " ++ show v ++ " does not fit in a byte") else Right [fromInteger (v `mod` 256) :: Int]
            word x = do
                v <- value x
                if v < -32768 || v > 65535
                    then Left ("dw: " ++ show v ++ " does not fit in 16 bits")
                    else let w = v `mod` 65536 in Right [fromInteger (w `mod` 256), fromInteger (w `div` 256)]
            dbBytes x = case x of
                Str s -> encodeText (mChars m) s >>= mapM (\v -> if v < 0 || v > 255 then Left ("db: the character map gives " ++ show v ++ ", which is not a byte") else Right (fromInteger v))
                _ -> byte "db" x
         in case item of
                Op _ -> inRom (either bad sized (concat <$> mapM (pieceBytes value (here + toInteger size)) pieces))
                -- without a value, db and dw reserve their size: in ROM that is the fill value
                Db [] -> Right (if rom then [fill] else [])
                Dw [] -> Right (if rom then [fill, fill] else [])
                Db xs -> inRom (either bad sized (concat <$> mapM dbBytes xs))
                Dw xs -> inRom (either bad sized (concat <$> mapM word xs))
                Ds _ filler
                    | not rom -> maybe (Right []) (const (bad "RAM cannot be given a value: write ds without one")) filler
                    | otherwise -> case filler of
                        Nothing -> Right (replicate size fill)
                        Just x -> either bad (\b -> Right (concat (replicate size b))) (byte "ds" x)
                Assert x why -> case value x of
                    Right 0 -> bad ("assertion failed" ++ (if null why then "" else ": " ++ why))
                    Right _ -> Right []
                    Left e -> bad ("assertion: " ++ e)
                _ -> Right []

    sections = sortOn (\s -> (not (isRom (psRegion s)), psBank s, psAddress s)) [s | (s, _, _) <- encoded]
    statements = concat [st | (s, _, st) <- sortOn (\(s, _, _) -> (psBank s, psAddress s)) encoded, isRom (psRegion s)]

    -- the image: a power of two of banks, at least two
    romSections = [(s, bytes) | (s, bytes, _) <- encoded, isRom (psRegion s)]
    banksUsed = maximum (1 : [planBank p | p <- layout]) + 1
    bankCount = head [n | n <- iterate (* 2) 2, n >= banksUsed]
    bankDiags = [Diag [] ("bank " ++ show (planBank p) ++ " is planned twice") | (p, q) <- zip sortedPlans (drop 1 sortedPlans), planBank p == planBank q]
        ++ [Diag [] (show (planRegion p) ++ " cannot be bank " ++ show (planBank p)) | p <- layout, (planRegion p == ROM0) /= (planBank p == 0) || not (isRom (planRegion p)) || planBank p < 0]
            ++ [Diag [] ("the fill value " ++ show fill ++ " is not a byte (0 to 255)") | fill < 0 || fill > 255]
    sortedPlans = sortOn planBank layout
    rom = B.concat [bankBytes b | b <- [0 .. bankCount - 1]]
    bankBytes b =
        let start = if b == 0 then 0 else 0x4000
            mine = sortOn (psAddress . fst) [(s, bytes) | (s, bytes) <- romSections, psBank s == b]
            go cursor [] = [B.replicate (fromInteger (start + toInteger bankSize - cursor)) (fromIntegral fill)]
            go cursor ((s, bytes) : rest) =
                B.replicate (fromInteger (max 0 (psAddress s - cursor))) (fromIntegral fill)
                    : B.pack (map fromIntegral bytes)
                    : go (psAddress s + toInteger (psSize s)) rest
         in B.take bankSize (B.concat (go start mine))
