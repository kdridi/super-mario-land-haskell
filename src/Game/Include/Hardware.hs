{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

-- Hardware registers, their bits, and the joypad bits.

module Game.Include.Hardware where

import SM83

rROMB = Sym "rROMB"
vTiles0 = Sym "vTiles0"
vTiles1 = Sym "vTiles1"
vTiles2 = Sym "vTiles2"
vBGMap0 = Sym "vBGMap0"
vBGMap1 = Sym "vBGMap1"
rP1 = Sym "rP1"
rDIV = Sym "rDIV"
rTIMA = Sym "rTIMA"
rTMA = Sym "rTMA"
rTAC = Sym "rTAC"
rIF = Sym "rIF"
rIE = Sym "rIE"
rNR10 = Sym "rNR10"
rNR11 = Sym "rNR11"
rNR12 = Sym "rNR12"
rNR13 = Sym "rNR13"
rNR14 = Sym "rNR14"
rNR21 = Sym "rNR21"
rNR22 = Sym "rNR22"
rNR23 = Sym "rNR23"
rNR24 = Sym "rNR24"
rNR30 = Sym "rNR30"
rNR31 = Sym "rNR31"
rNR32 = Sym "rNR32"
rNR33 = Sym "rNR33"
rNR34 = Sym "rNR34"
rNR41 = Sym "rNR41"
rNR42 = Sym "rNR42"
rNR43 = Sym "rNR43"
rNR44 = Sym "rNR44"
rNR50 = Sym "rNR50"
rNR51 = Sym "rNR51"
rNR52 = Sym "rNR52"
rWAVE = Sym "rWAVE"
rLCDC = Sym "rLCDC"
rSTAT = Sym "rSTAT"
rSCY = Sym "rSCY"
rSCX = Sym "rSCX"
rLY = Sym "rLY"
rLYC = Sym "rLYC"
rDMA = Sym "rDMA"
rBGP = Sym "rBGP"
rOBP0 = Sym "rOBP0"
rOBP1 = Sym "rOBP1"
rWY = Sym "rWY"
rWX = Sym "rWX"
pattern P1_SELECT_DPAD = Sym "P1_SELECT_DPAD"
pattern P1_SELECT_BUTTONS = Sym "P1_SELECT_BUTTONS"
pattern P1_SELECT_NONE = Sym "P1_SELECT_NONE"
pattern TAC_ON_16384HZ = Sym "TAC_ON_16384HZ"
pattern IE_VBLANK_STAT = Sym "IE_VBLANK_STAT"
pattern LCDC_GAME = Sym "LCDC_GAME"
pattern LCDC_BONUS = Sym "LCDC_BONUS"
pattern LCDC_ON = Sym "LCDC_ON"
pattern LCDC_OFF_BG_OBJ = Sym "LCDC_OFF_BG_OBJ"
pattern STAT_MODE_MASK = Sym "STAT_MODE_MASK"
pattern STAT_LYC_INT = Sym "STAT_LYC_INT"
pattern LYC_STATUS_BAR = Sym "LYC_STATUS_BAR"
pattern PAL_NORMAL = Sym "PAL_NORMAL"
pattern PAL_OBJ1 = Sym "PAL_OBJ1"
pattern OAMF_XFLIP = Sym "OAMF_XFLIP"
pattern OAMF_PRIORITY = Sym "OAMF_PRIORITY"
pattern NRX4_TRIGGER = Sym "NRX4_TRIGGER"
pattern NR32_HALF = Sym "NR32_HALF"
pattern NR51_ALL = Sym "NR51_ALL"
pattern NR51_NOISE_OFF_LEFT = Sym "NR51_NOISE_OFF_LEFT"
pattern NR51_NOISE_OFF_RIGHT = Sym "NR51_NOISE_OFF_RIGHT"
pattern PAD_A = Sym "PAD_A"
pattern PAD_B = Sym "PAD_B"
pattern PAD_SELECT = Sym "PAD_SELECT"
pattern PAD_START = Sym "PAD_START"
pattern PAD_RIGHT = Sym "PAD_RIGHT"
pattern PAD_LEFT = Sym "PAD_LEFT"
pattern PAD_UP = Sym "PAD_UP"
pattern PAD_DOWN = Sym "PAD_DOWN"
pattern JOY_A = Sym "JOY_A"
pattern JOY_B = Sym "JOY_B"
pattern JOY_SELECT = Sym "JOY_SELECT"
pattern JOY_START = Sym "JOY_START"
pattern JOY_RIGHT = Sym "JOY_RIGHT"
pattern JOY_LEFT = Sym "JOY_LEFT"
pattern JOY_UP = Sym "JOY_UP"
pattern JOY_DOWN = Sym "JOY_DOWN"

hardwareInc :: Include
hardwareInc = include "hardware.inc" $ do
    -- Cartridge (MBC1)
    equ rROMB                0x2000     -- write: number of the ROM bank mapped at $4000

    -- Video RAM
    equ vTiles0              0x8000
    equ vTiles1              0x8800
    equ vTiles2              0x9000
    equ vBGMap0              0x9800
    equ vBGMap1              0x9C00

    -- Joypad, timer, interrupts
    equ rP1                  0xFF00
    equ rDIV                 0xFF04
    equ rTIMA                0xFF05
    equ rTMA                 0xFF06
    equ rTAC                 0xFF07
    equ rIF                  0xFF0F
    equ rIE                  0xFFFF

    -- Sound
    equ rNR10                0xFF10
    equ rNR11                0xFF11
    equ rNR12                0xFF12
    equ rNR13                0xFF13
    equ rNR14                0xFF14
    equ rNR21                0xFF16
    equ rNR22                0xFF17
    equ rNR23                0xFF18
    equ rNR24                0xFF19
    equ rNR30                0xFF1A
    equ rNR31                0xFF1B
    equ rNR32                0xFF1C
    equ rNR33                0xFF1D
    equ rNR34                0xFF1E
    equ rNR41                0xFF20
    equ rNR42                0xFF21
    equ rNR43                0xFF22
    equ rNR44                0xFF23
    equ rNR50                0xFF24
    equ rNR51                0xFF25
    equ rNR52                0xFF26
    equ rWAVE                0xFF30     -- wave RAM, 16 bytes

    -- Display
    equ rLCDC                0xFF40
    equ rSTAT                0xFF41
    equ rSCY                 0xFF42
    equ rSCX                 0xFF43
    equ rLY                  0xFF44
    equ rLYC                 0xFF45
    equ rDMA                 0xFF46
    equ rBGP                 0xFF47
    equ rOBP0                0xFF48
    equ rOBP1                0xFF49
    equ rWY                  0xFF4A
    equ rWX                  0xFF4B

    -- rP1
    equ P1_SELECT_DPAD       0x20       -- read the direction keys
    equ P1_SELECT_BUTTONS    0x10       -- read A, B, Select, Start
    equ P1_SELECT_NONE       0x30       -- both rows released

    -- rTAC, rIE, rIF
    equ TAC_ON_16384HZ       0x07       -- timer on at 16,384 Hz: it calls the sound driver, rTMA sets the tempo
    equ IE_VBLANK_STAT       0x03       -- VBlank and STAT interrupts

    -- rLCDC
    equ LCDC_GAME            0xC3       -- display, background and sprites on, window map at $9C00
    equ LCDC_BONUS           0x83       -- the same with the window map at $9800 (bonus game)
    equ LCDC_ON              0x80       -- display on, every layer off
    equ LCDC_OFF_BG_OBJ      0x03       -- display off, background and sprites enabled

    -- rSTAT, rLYC
    equ STAT_MODE_MASK       0x03       -- PPU mode; 0 = HBlank, when video RAM can be written
    equ STAT_LYC_INT         0x40       -- interrupt when LY = LYC
    equ LYC_STATUS_BAR       0x0F       -- last line of the status bar

    -- Palettes
    equ PAL_NORMAL           0xE4       -- colours 3-2-1-0
    equ PAL_OBJ1             0x54       -- colours 1-1-1-0, for rOBP1

    -- Sprite attributes
    equ OAMF_XFLIP           0x20       -- mirrored horizontally
    equ OAMF_PRIORITY        0x80       -- behind background colours 1-3

    -- Sound registers
    equ NRX4_TRIGGER         0x80       -- NRx4: restart the channel; also the DAC bit of NR30
    equ NR32_HALF            0x40       -- NR32: output level 50 %
    equ NR51_ALL             0xFF       -- every channel on both sides
    equ NR51_NOISE_OFF_LEFT  0x7F       -- noise on the right only
    equ NR51_NOISE_OFF_RIGHT 0xF7       -- noise on the left only

    -- Joypad (hJoyHeld, hJoyPressed): masks, then bit numbers
    equ PAD_A                0x01
    equ PAD_B                0x02
    equ PAD_SELECT           0x04
    equ PAD_START            0x08
    equ PAD_RIGHT            0x10
    equ PAD_LEFT             0x20
    equ PAD_UP               0x40
    equ PAD_DOWN             0x80

    equ JOY_A                0
    equ JOY_B                1
    equ JOY_SELECT           2
    equ JOY_START            3
    equ JOY_RIGHT            4
    equ JOY_LEFT             5
    equ JOY_UP               6
    equ JOY_DOWN             7
