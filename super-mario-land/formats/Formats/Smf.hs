-- | Read a Standard MIDI File: the events a tune written for a sound chip needs, with their time in ticks from
-- the start of their track.
--
-- Notes, program changes, and the texts a sequencer lets one write in a track (track name, text, marker) are
-- kept, in the order of the file. Everything else (controllers, tempo, system exclusive data) is skipped.
module Formats.Smf
    ( Smf (..)
    , Event (..)
    , What (..)
    , readSmf
    ) where

import Control.Monad (when)
import Data.Binary.Get
import Data.Bits (shiftL, shiftR, (.&.), (.|.))
import Data.ByteString qualified as B
import Data.ByteString.Lazy qualified as BL
import Data.Text qualified as T
import Data.Text.Encoding (decodeUtf8With)
import Data.Text.Encoding.Error (lenientDecode)

data Smf = Smf
    { smfDivision :: Int
    -- ^ ticks in a quarter note
    , smfTracks :: [[Event]]
    }

data Event = Event
    { evTime :: Integer
    , evWhat :: What
    }
    deriving (Eq, Show)

data What
    = NoteOn Int
    | NoteOff Int
    -- ^ also a "note on" with velocity 0, which means the same
    | Program Int
    | TrackName String
    | Text String
    | Marker String
    | EndOfTrack
    deriving (Eq, Show)

readSmf :: B.ByteString -> Either String Smf
readSmf bytes = case runGetOrFail file (BL.fromStrict bytes) of
    Right (_, _, smf) -> Right smf
    Left (_, offset, why) -> Left (why ++ " (at byte " ++ show offset ++ " of the file)")

file :: Get Smf
file = do
    magic <- getByteString 4
    when (magic /= B.pack [0x4D, 0x54, 0x68, 0x64]) (fail "not a MIDI file")
    headerLength <- getWord32be
    _format <- getWord16be
    _count <- getWord16be
    division <- getWord16be
    when (division .&. 0x8000 /= 0) (fail "SMPTE time division is not supported")
    when (division == 0) (fail "the header gives 0 ticks in a quarter note")
    skip (fromIntegral headerLength - 6)
    Smf (fromIntegral division) <$> chunks
  where
    chunks = do
        done <- isEmpty
        if done
            then pure []
            else do
                kind <- getByteString 4
                size <- getWord32be
                body <- getLazyByteString (fromIntegral size)
                if kind == B.pack [0x4D, 0x54, 0x72, 0x6B]
                    then case runGetOrFail (track 0 0) body of
                        Right (_, _, events) -> (events :) <$> chunks
                        Left (_, _, why) -> fail ("in a track: " ++ why)
                    else chunks

-- | Events until the end of the chunk. @time@ is the time so far, @status@ the last status byte ("running status").
track :: Integer -> Int -> Get [Event]
track time status = do
    done <- isEmpty
    if done
        then pure []
        else do
            delta <- variable
            let now = time + delta
            next <- lookAhead getWord8
            status' <- if next .&. 0x80 /= 0 then fromIntegral <$> getWord8 else pure status
            let emit what = (Event now what :) <$> track now status'
                skipOn = track now status'
            if status' == 0xFF
                then do
                    kind <- getWord8
                    size <- variable
                    body <- getByteString (fromInteger size)
                    let text = T.unpack (decodeUtf8With lenientDecode body)
                    case kind of
                        0x01 -> emit (Text text)
                        0x03 -> emit (TrackName text)
                        0x06 -> emit (Marker text)
                        0x2F -> emit EndOfTrack
                        _ -> skipOn
                else
                    if status' == 0xF0 || status' == 0xF7
                        then do
                            size <- variable
                            skip (fromInteger size)
                            skipOn
                        else do
                            when (status' < 0x80) (fail "an event without a status byte")
                            let high = status' `shiftR` 4
                            a <- fromIntegral <$> getWord8
                            b <- if high == 12 || high == 13 then pure 0 else fromIntegral <$> getWord8
                            case high of
                                9 | b /= (0 :: Int) -> emit (NoteOn a)
                                9 -> emit (NoteOff a)
                                8 -> emit (NoteOff a)
                                12 -> emit (Program a)
                                _ -> skipOn

-- | A number written seven bits per byte, the high bit set on every byte but the last.
variable :: Get Integer
variable = go 0 (0 :: Int)
  where
    go acc n = do
        when (n >= 4) (fail "a variable-length number longer than four bytes")
        c <- getWord8
        let acc' = acc `shiftL` 7 .|. fromIntegral (c .&. 0x7F)
        if c .&. 0x80 /= 0 then go acc' (n + 1) else pure acc'

