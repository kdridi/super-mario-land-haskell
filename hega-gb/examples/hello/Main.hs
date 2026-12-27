{-# LANGUAGE OverloadedLists #-}
{-# LANGUAGE OverloadedStrings #-}

-- | A small original program for the Game Boy, written with the generic modules only (hega-sm83 and hega-gb).
-- Nothing here comes from a game: it shows that the assembler, the linker and the cartridge writer stand alone.
--
-- > hega-hello OUT.gb
--
-- The program waits for the vertical blank, switches the display off, draws one tile of its own (a filled square)
-- and fills the screen with a checkerboard of it, then stops.
module Main (main) where

import Data.ByteString qualified as B
import GameBoy.Cartridge
import GameBoy.Link
import GameBoy.Report (symbolFile)
import SM83.Asm
import SM83.Types
import System.Environment (getArgs)
import System.Exit (exitFailure)
import System.IO (hPutStrLn, stderr)
import Prelude hiding (and, or)

rLCDC, rLY, rBGP, tileData, tileMap :: Operand
rLCDC = "rLCDC"
rLY = "rLY"
rBGP = "rBGP"
tileData = "TILE_DATA"
tileMap = "TILE_MAP"

constants :: Include
constants = include "hello" $ do
    equ rLCDC 0xFF40
    equ rLY 0xFF44
    equ rBGP 0xFF47
    equ tileData 0x8000
    equ tileMap 0x9800
    equ "LCDC_ON" (1 .<<. 7 .|. 1 .<<. 4 .|. 1) -- display on, tiles at $8000, background on

entry :: Asm ()
entry = do
    nop
    jp "Start"
    ds (0x150 - 0x104) -- the header: written by GameBoy.Cartridge

start :: Asm ()
start = do
    label "Start"
    di
    ld sp 0xE000
    label ".waitVBlank"
    ldh a [rLY]
    cp a 144
    jr c ".waitVBlank"
    xor a a
    ldh [rLCDC] a -- display off: video memory can be written freely
    ld hl "Square"
    ld de (tileData + 16) -- tile 1
    ld b ("Square.end" - "Square")
    label ".copy"
    ld a [hli]
    ld [de] a
    inc de
    dec b
    jr nz ".copy"
    call "Checkerboard"
    ld a 0xE4 -- palette: 3 2 1 0
    ldh [rBGP] a
    ld a "LCDC_ON"
    ldh [rLCDC] a
    label ".forever"
    halt
    jr ".forever"

-- | Fill the 32 x 32 tile map with tiles 0 and 1 in turn.
checkerboard :: Asm ()
checkerboard = do
    label "Checkerboard"
    ld hl tileMap
    ld d 32 -- rows
    label ".row"
    ld e 32 -- cells
    label ".cell"
    ld a d
    xor a e
    and a 1
    ld [hli] a
    dec e
    jr nz ".cell"
    dec d
    jr nz ".row"
    ret

square :: Asm ()
square = do
    label "Square"
    db [0xFF, 0x00, 0x81, 0x7E, 0x81, 0x7E, 0x81, 0x7E]
    db [0x81, 0x7E, 0x81, 0x7E, 0x81, 0x7E, 0xFF, 0x00]
    label ".end"

program :: Program
program =
    Program
        { progIncludes = [constants]
        , progSources =
            [ sourceFile
                "hello"
                [ section "Entry" ROM0 [entry]
                , section "Main" ROM0 [start, checkerboard]
                , section "Tiles" ROMX [square]
                ]
            ]
        , progLayout =
            [ BankPlan ROM0 0 [Org 0x100 Fixed "where the boot program jumps", Place "Entry", Place "Main"]
            , BankPlan ROMX 1 [Place "Tiles"]
            ]
        , progFill = 0x00
        }

main :: IO ()
main = do
    args <- getArgs
    case link program of
        Left problems -> mapM_ (hPutStrLn stderr . renderDiag) problems >> exitFailure
        Right linked -> case writeHeader (plainHeader "HEGA HELLO") (linkedRom linked) of
            Left why -> hPutStrLn stderr why >> exitFailure
            Right image -> case args of
                [out] -> do
                    B.writeFile out image
                    putStr (symbolFile linked)
                    putStrLn (out ++ ": " ++ show (B.length image) ++ " bytes")
                _ -> hPutStrLn stderr "usage: hega-hello OUT.gb" >> exitFailure
