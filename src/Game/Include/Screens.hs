{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

-- Bonus game, texts, credits, demo.

module Game.Include.Screens where

import SM83

pattern BONUS_ROW1_Y = Sym "BONUS_ROW1_Y"
pattern BONUS_ROW2_Y = Sym "BONUS_ROW2_Y"
pattern BONUS_ROW3_Y = Sym "BONUS_ROW3_Y"
pattern BONUS_ROW4_Y = Sym "BONUS_ROW4_Y"
pattern BONUS_ROW_STEP = Sym "BONUS_ROW_STEP"
pattern BONUS_FIGURE_X = Sym "BONUS_FIGURE_X"
pattern BONUS_TILES_BIG = Sym "BONUS_TILES_BIG"
pattern BONUS_ANIM_END = Sym "BONUS_ANIM_END"
pattern BONUS_PRIZE_NONE = Sym "BONUS_PRIZE_NONE"
pattern BONUS_PRIZE_ONE_LIFE = Sym "BONUS_PRIZE_ONE_LIFE"
pattern BONUS_PRIZE_TWO_LIVES = Sym "BONUS_PRIZE_TWO_LIVES"
pattern BONUS_PRIZE_THREE_LIVES = Sym "BONUS_PRIZE_THREE_LIVES"
pattern BONUS_PRIZE_FLOWER = Sym "BONUS_PRIZE_FLOWER"
pattern TEXT_SKIP = Sym "TEXT_SKIP"
pattern TEXT_END = Sym "TEXT_END"
pattern CREDITS_LINE_END = Sym "CREDITS_LINE_END"
pattern CREDITS_LAST = Sym "CREDITS_LAST"
pattern ATTRACT_RECORD = Sym "ATTRACT_RECORD"
pattern DEMO_END = Sym "DEMO_END"

screensInc :: Include
screensInc = include "screens.inc" $ do
    -- Bonus game: the walking figure
    equ BONUS_ROW1_Y            0x38    -- sprite Y on the top floor
    equ BONUS_ROW2_Y            0x50
    equ BONUS_ROW3_Y            0x68
    equ BONUS_ROW4_Y            0x80    -- lowest floor
    equ BONUS_ROW_STEP          0x18    -- pixels between two floors
    equ BONUS_FIGURE_X          0x10    -- sprite X at the start
    equ BONUS_TILES_BIG         0x20    -- added to the tiles of the figure for the big player
    equ BONUS_ANIM_END          0xFF    -- end of the list BonusWalkFrames

    -- Bonus game: prize (wBonusPrize)
    equ BONUS_PRIZE_NONE        0x01    -- nothing left to give; lives count down to this value
    equ BONUS_PRIZE_ONE_LIFE    0x02
    equ BONUS_PRIZE_TWO_LIVES   0x03
    equ BONUS_PRIZE_THREE_LIVES 0x04
    equ BONUS_PRIZE_FLOWER      0x10    -- fire power; counts up from here while the figure flickers

    -- Texts read by TextPrinter
    equ TEXT_SKIP               0xFE    -- the next byte is added to the position
    equ TEXT_END                0xFF    -- end; also the answer of TextPrinter when the text is finished

    -- Credits
    equ CREDITS_LINE_END        0xFE    -- needed after every line, even a full one
    equ CREDITS_LAST            0xFF    -- after the last page; also the value of wEndingFlag from then on

    -- Demo
    equ ATTRACT_RECORD          0xFF    -- hAttract: record a demo; no code sets it
    equ DEMO_END                0xFF    -- end of a demo, in place of the buttons
