{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

-- Levels: numbers, background tiles, level data, scrolling, time.

module Game.Include.Level where

import SM83

pattern LEVEL_1_1 = Sym "LEVEL_1_1"
pattern LEVEL_4_3 = Sym "LEVEL_4_3"
pattern LEVEL_NUM_LAST = Sym "LEVEL_NUM_LAST"
pattern LEVEL_INDEX_4_3 = Sym "LEVEL_INDEX_4_3"
pattern LEVEL_INDEX_TITLE = Sym "LEVEL_INDEX_TITLE"
pattern TILE_BLANK = Sym "TILE_BLANK"
pattern TILE_HIDDEN_BLOCK = Sym "TILE_HIDDEN_BLOCK"
pattern TILE_SOLID_MIN = Sym "TILE_SOLID_MIN"
pattern TILE_OBJ_SOLID_MIN = Sym "TILE_OBJ_SOLID_MIN"
pattern TILE_OBJ_SOLID_END = Sym "TILE_OBJ_SOLID_END"
pattern TILE_PIPE_ENTRANCE = Sym "TILE_PIPE_ENTRANCE"
pattern TILE_SIDE_PIPE = Sym "TILE_SIDE_PIPE"
pattern TILE_USED_BLOCK = Sym "TILE_USED_BLOCK"
pattern TILE_DISGUISED_BLOCK = Sym "TILE_DISGUISED_BLOCK"
pattern TILE_MARKED_BLOCK = Sym "TILE_MARKED_BLOCK"
pattern TILE_PLAIN_BLOCK = Sym "TILE_PLAIN_BLOCK"
pattern TILE_COIN = Sym "TILE_COIN"
pattern TILE_COIN_SPIN = Sym "TILE_COIN_SPIN"
pattern TILE_DEATH_TOP = Sym "TILE_DEATH_TOP"
pattern TILE_DEATH_BOTTOM = Sym "TILE_DEATH_BOTTOM"
pattern TILE_BONUS_FLOOR = Sym "TILE_BONUS_FLOOR"
pattern TILE_BONUS_LADDER_TOP = Sym "TILE_BONUS_LADDER_TOP"
pattern TILE_BONUS_LADDER = Sym "TILE_BONUS_LADDER"
pattern TILE_BONUS_LADDER_BOTTOM = Sym "TILE_BONUS_LADDER_BOTTOM"
pattern TILE_BONUS_FLOWER = Sym "TILE_BONUS_FLOWER"
pattern CONTENT_MULTI_COIN = Sym "CONTENT_MULTI_COIN"
pattern CONTENT_NONE = Sym "CONTENT_NONE"
pattern SHADOW_PAGES = Sym "SHADOW_PAGES"
pattern BLOCK_REQ_ERASE = Sym "BLOCK_REQ_ERASE"
pattern BLOCK_REQ_BOUNCE = Sym "BLOCK_REQ_BOUNCE"
pattern BLOCK_REQ_BOUNCING = Sym "BLOCK_REQ_BOUNCING"
pattern BLOCK_REQ_BOUNCE_END = Sym "BLOCK_REQ_BOUNCE_END"
pattern BLOCK_REQ_COIN = Sym "BLOCK_REQ_COIN"
pattern SCREEN_COLUMNS = Sym "SCREEN_COLUMNS"
pattern LEVEL_COLUMN_END = Sym "LEVEL_COLUMN_END"
pattern LEVEL_FILL = Sym "LEVEL_FILL"
pattern LEVEL_END = Sym "LEVEL_END"
pattern PIPE_LIST_END = Sym "PIPE_LIST_END"
pattern BLOCK_LIST_END = Sym "BLOCK_LIST_END"
pattern COLUMN_IDLE = Sym "COLUMN_IDLE"
pattern COLUMN_READY = Sym "COLUMN_READY"
pattern COLUMN_COPIED = Sym "COLUMN_COPIED"
pattern COLUMN_HOLD = Sym "COLUMN_HOLD"
pattern RESTART_FIRST_BLOCK = Sym "RESTART_FIRST_BLOCK"
pattern CAMERA_LOCK_X = Sym "CAMERA_LOCK_X"
pattern PAST_END_STOP = Sym "PAST_END_STOP"
pattern TIME_TICK_FRAMES = Sym "TIME_TICK_FRAMES"
pattern HURRY_100 = Sym "HURRY_100"
pattern HURRY_50 = Sym "HURRY_50"
pattern HURRY_TIME_UP = Sym "HURRY_TIME_UP"
pattern HURRY_LIFE_TAKEN = Sym "HURRY_LIFE_TAKEN"
pattern TMA_HURRY_100 = Sym "TMA_HURRY_100"
pattern TMA_HURRY_50 = Sym "TMA_HURRY_50"

levelInc :: Include
levelInc = include "level.inc" $ do
    -- Level numbers
    equ LEVEL_1_1                0x11   -- hLevel: world << 4 | level
    equ LEVEL_4_3                0x43
    equ LEVEL_NUM_LAST           0x03   -- low digit of hLevel: last level of a world
    equ LEVEL_INDEX_4_3          0x0B   -- hLevelIndex: 0-11 for 1-1 to 4-3
    equ LEVEL_INDEX_TITLE        0x0C   -- hLevelIndex: the title picture, stored as a level

    -- Background tiles
    equ TILE_BLANK               0x2C
    equ TILE_HIDDEN_BLOCK        0x5F   -- invisible block with a content
    equ TILE_SOLID_MIN           0x60   -- solid from here up for the player and the shots
    equ TILE_OBJ_SOLID_MIN       0x5F   -- for the objects, $5F-$EF are solid
    equ TILE_OBJ_SOLID_END       0xF0   -- first tile that is free again for the objects
    equ TILE_PIPE_ENTRANCE       0x70   -- pipe mouth; its content is the screen of the room, 0 = closed
    equ TILE_SIDE_PIPE           0x77   -- mouth of the side pipe that leaves a room; works only while hInRoom is not 0
    equ TILE_USED_BLOCK          0x7F   -- what a content block becomes
    equ TILE_DISGUISED_BLOCK     0x80   -- block with a content that looks like TILE_PLAIN_BLOCK
    equ TILE_MARKED_BLOCK        0x81   -- block with a content and its own picture
    equ TILE_PLAIN_BLOCK         0x82   -- empty block: it bounces, or breaks under the big player
    equ TILE_COIN                0xF4   -- free-standing coin
    equ TILE_COIN_SPIN           0xF6   -- first tile of the spinning coin, $F6-$F8

    -- Death figure (sprite tiles)
    equ TILE_DEATH_TOP           0x0F   -- upper half; the right side is the same tile mirrored
    equ TILE_DEATH_BOTTOM        0x1F   -- lower half

    -- Bonus game tiles
    equ TILE_BONUS_FLOOR         0x2D
    equ TILE_BONUS_LADDER_TOP    0x2E   -- the figure climbs down from here
    equ TILE_BONUS_LADDER        0x2F
    equ TILE_BONUS_LADDER_BOTTOM 0x30   -- the figure climbs up from here
    equ TILE_BONUS_FLOWER        0xE5   -- prize that gives the fire power

    -- Content of a block, kept in wBlockShadow: 0 = a coin, OBJT_* = an item, or
    equ CONTENT_MULTI_COIN       0xC0   -- coins until wMultiCoinTimer runs out
    equ CONTENT_NONE             0xF0
    equ SHADOW_PAGES             0x30   -- HIGH(wBlockShadow - vBGMap0): from a tile-map address to its content byte

    -- hBlockRequest
    equ BLOCK_REQ_ERASE          0x01   -- the block becomes TILE_BLANK
    equ BLOCK_REQ_BOUNCE         0x02   -- start the bounce sprite
    equ BLOCK_REQ_BOUNCING       0x03
    equ BLOCK_REQ_BOUNCE_END     0x04
    equ BLOCK_REQ_COIN           0xC0   -- a coin tile was taken

    -- Level data
    equ SCREEN_COLUMNS           0x14   -- columns in one screen
    equ LEVEL_COLUMN_END         0xFE   -- end of a column
    equ LEVEL_FILL               0xFD   -- the next tile fills the rest of the segment
    equ LEVEL_END                0xFF   -- screen list: no more screens (low byte of the address)
    equ PIPE_LIST_END            0xFF
    equ BLOCK_LIST_END           0xFF

    -- hColumnState: copy of the next column to the tile map
    equ COLUMN_IDLE              0x00   -- the next 8-pixel boundary decodes a column
    equ COLUMN_READY             0x01   -- wColumnBuffer is full, VBlank must copy it
    equ COLUMN_COPIED            0x02   -- VBlank copied it
    equ COLUMN_HOLD              0x03   -- wait until the scroll moves

    -- Scrolling
    equ RESTART_FIRST_BLOCK      0x0C   -- wLevelBlock at the start of a level: the decoding edge is 12 blocks in
    equ CAMERA_LOCK_X            0x50   -- the player goes no further right on screen: the level scrolls instead
    equ PAST_END_STOP            0x07   -- wPastLevelEnd from which the screen no longer scrolls

    -- Time (wHurry) and tempo of the music when time runs short
    equ TIME_TICK_FRAMES         0x28   -- frames per unit of time
    equ HURRY_100                0x01   -- time below 100
    equ HURRY_50                 0x02   -- time below 50
    equ HURRY_TIME_UP            0x03
    equ HURRY_LIFE_TAKEN         0xFF   -- the life was taken for it
    equ TMA_HURRY_100            0x30   -- rTMA below 100: music about 1.23 times faster
    equ TMA_HURRY_50             0x50   -- rTMA below 50: about 1.45 times
