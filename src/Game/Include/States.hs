{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

-- Game states (hGameState): index in GameStateTable.

module Game.Include.States where

import SM83

pattern GS_IN_LEVEL = Sym "GS_IN_LEVEL"
pattern GS_RESTART_WAIT = Sym "GS_RESTART_WAIT"
pattern GS_RESTART_LEVEL = Sym "GS_RESTART_LEVEL"
pattern GS_DEATH_FIGURE = Sym "GS_DEATH_FIGURE"
pattern GS_DEATH_FALL = Sym "GS_DEATH_FALL"
pattern GS_TIME_BONUS = Sym "GS_TIME_BONUS"
pattern GS_LEVEL_END_CHOICE = Sym "GS_LEVEL_END_CHOICE"
pattern GS_LEVEL_END_WAIT = Sym "GS_LEVEL_END_WAIT"
pattern GS_NEXT_LEVEL = Sym "GS_NEXT_LEVEL"
pattern GS_PIPE_DOWN = Sym "GS_PIPE_DOWN"
pattern GS_PIPE_ENTER_ROOM = Sym "GS_PIPE_ENTER_ROOM"
pattern GS_PIPE_WALK_OUT = Sym "GS_PIPE_WALK_OUT"
pattern GS_PIPE_RISE_OUT = Sym "GS_PIPE_RISE_OUT"
pattern GS_VEHICLE = Sym "GS_VEHICLE"
pattern GS_TITLE_SETUP = Sym "GS_TITLE_SETUP"
pattern GS_TITLE_MENU = Sym "GS_TITLE_MENU"
pattern GS_UNUSED_10 = Sym "GS_UNUSED_10"
pattern GS_GAME_START = Sym "GS_GAME_START"
pattern GS_BONUS_CLEAR = Sym "GS_BONUS_CLEAR"
pattern GS_BONUS_DRAW = Sym "GS_BONUS_DRAW"
pattern GS_BONUS_SETUP = Sym "GS_BONUS_SETUP"
pattern GS_BONUS_SELECT = Sym "GS_BONUS_SELECT"
pattern GS_BONUS_LADDER_DRAW = Sym "GS_BONUS_LADDER_DRAW"
pattern GS_BONUS_WALK = Sym "GS_BONUS_WALK"
pattern GS_BONUS_LADDER_DOWN = Sym "GS_BONUS_LADDER_DOWN"
pattern GS_BONUS_LADDER_UP = Sym "GS_BONUS_LADDER_UP"
pattern GS_BONUS_PRIZE = Sym "GS_BONUS_PRIZE"
pattern GS_BONUS_EXIT = Sym "GS_BONUS_EXIT"
pattern GS_WORLD_END_WAIT = Sym "GS_WORLD_END_WAIT"
pattern GS_WORLD_END_FIND_GATE = Sym "GS_WORLD_END_FIND_GATE"
pattern GS_WORLD_END_OPEN_GATE = Sym "GS_WORLD_END_OPEN_GATE"
pattern GS_WORLD_END_UNLOCK = Sym "GS_WORLD_END_UNLOCK"
pattern GS_WORLD_END_WALK_IN = Sym "GS_WORLD_END_WALK_IN"
pattern GS_WORLD_END_ROOM = Sym "GS_WORLD_END_ROOM"
pattern GS_WORLD_END_SCROLL = Sym "GS_WORLD_END_SCROLL"
pattern GS_WORLD_END_APPROACH = Sym "GS_WORLD_END_APPROACH"
pattern GS_WORLD_END_MESSAGE = Sym "GS_WORLD_END_MESSAGE"
pattern GS_WORLD_END_BLINK = Sym "GS_WORLD_END_BLINK"
pattern GS_WORLD_END_WALK_OFF = Sym "GS_WORLD_END_WALK_OFF"
pattern GS_ENDING_DISSOLVE = Sym "GS_ENDING_DISSOLVE"
pattern GS_ENDING_WALK_IN = Sym "GS_ENDING_WALK_IN"
pattern GS_ENDING_SETUP = Sym "GS_ENDING_SETUP"
pattern GS_ENDING_TEXT1 = Sym "GS_ENDING_TEXT1"
pattern GS_ENDING_TEXT2_WALK = Sym "GS_ENDING_TEXT2_WALK"
pattern GS_ENDING_RISE = Sym "GS_ENDING_RISE"
pattern GS_ENDING_TEXT3 = Sym "GS_ENDING_TEXT3"
pattern GS_ENDING_ROCKET_ARRIVES = Sym "GS_ENDING_ROCKET_ARRIVES"
pattern GS_ENDING_BOARD_ROCKET = Sym "GS_ENDING_BOARD_ROCKET"
pattern GS_ENDING_LIFT_OFF = Sym "GS_ENDING_LIFT_OFF"
pattern GS_ENDING_FLIGHT = Sym "GS_ENDING_FLIGHT"
pattern GS_ENDING_SCROLL_AWAY = Sym "GS_ENDING_SCROLL_AWAY"
pattern GS_CREDITS_PAGE = Sym "GS_CREDITS_PAGE"
pattern GS_CREDITS_IN = Sym "GS_CREDITS_IN"
pattern GS_CREDITS_HOLD = Sym "GS_CREDITS_HOLD"
pattern GS_CREDITS_OUT = Sym "GS_CREDITS_OUT"
pattern GS_ENDING_ROCKET_LEAVES = Sym "GS_ENDING_ROCKET_LEAVES"
pattern GS_ENDING_LAST = Sym "GS_ENDING_LAST"
pattern GS_GAME_OVER = Sym "GS_GAME_OVER"
pattern GS_GAME_OVER_WAIT = Sym "GS_GAME_OVER_WAIT"
pattern GS_TIME_UP = Sym "GS_TIME_UP"
pattern GS_TIME_UP_WAIT = Sym "GS_TIME_UP_WAIT"
pattern GS_UNUSED_3D = Sym "GS_UNUSED_3D"

statesInc :: Include
statesInc = include "states.inc" $ do
    equ GS_IN_LEVEL              0x00   -- normal play
    equ GS_RESTART_WAIT          0x01   -- after a lost life: wait, then free the objects
    equ GS_RESTART_LEVEL         0x02   -- draw the level from the restart point; every level starts here
    equ GS_DEATH_FIGURE          0x03   -- replace the player by the death figure
    equ GS_DEATH_FALL            0x04   -- the figure rises, then falls off the screen
    equ GS_TIME_BONUS            0x05   -- level end: the remaining time is paid out
    equ GS_LEVEL_END_CHOICE      0x06   -- level end: bonus game, next level or world end
    equ GS_LEVEL_END_WAIT        0x07   -- the end of the level was reached
    equ GS_NEXT_LEVEL            0x08   -- next level: map its bank, load its tiles
    equ GS_PIPE_DOWN             0x09   -- sinking into a pipe
    equ GS_PIPE_ENTER_ROOM       0x0A   -- draw the room
    equ GS_PIPE_WALK_OUT         0x0B   -- walking into the side pipe of the room
    equ GS_PIPE_RISE_OUT         0x0C   -- rising out of the return pipe
    equ GS_VEHICLE               0x0D   -- normal play in the submarine and plane levels, 2-3 and 4-3
    equ GS_TITLE_SETUP           0x0E   -- first state after reset
    equ GS_TITLE_MENU            0x0F
    equ GS_UNUSED_10             0x10
    equ GS_GAME_START            0x11   -- starts a game or a demo

    -- Bonus game
    equ GS_BONUS_CLEAR           0x12   -- clear the screen
    equ GS_BONUS_DRAW            0x13   -- draw the floors and the prizes
    equ GS_BONUS_SETUP           0x14   -- place the figure
    equ GS_BONUS_SELECT          0x15   -- the ladder moves until A is pressed
    equ GS_BONUS_LADDER_DRAW     0x16   -- draw or erase the ladder, then GS_BONUS_SELECT
    equ GS_BONUS_WALK            0x17
    equ GS_BONUS_LADDER_DOWN     0x18
    equ GS_BONUS_LADDER_UP       0x19
    equ GS_BONUS_PRIZE           0x1A
    equ GS_BONUS_EXIT            0x1B   -- redraw the status bar, then GS_NEXT_LEVEL

    -- End of a world
    equ GS_WORLD_END_WAIT        0x1C   -- the third level of the world is cleared
    equ GS_WORLD_END_FIND_GATE   0x1D   -- find the cells of the gate
    equ GS_WORLD_END_OPEN_GATE   0x1E   -- erase four cells, one every 8 frames
    equ GS_WORLD_END_UNLOCK      0x1F   -- let the screen scroll again
    equ GS_WORLD_END_WALK_IN     0x20   -- the player walks to the right edge
    equ GS_WORLD_END_ROOM        0x21   -- place the two actors
    equ GS_WORLD_END_SCROLL      0x22
    equ GS_WORLD_END_APPROACH    0x23   -- the player walks up to the other actor
    equ GS_WORLD_END_MESSAGE     0x24   -- text, letter by letter
    equ GS_WORLD_END_BLINK       0x25
    equ GS_WORLD_END_WALK_OFF    0x26   -- then the bonus game

    -- Ending, after 4-3
    equ GS_ENDING_DISSOLVE       0x27   -- the background loses its pixels
    equ GS_ENDING_WALK_IN        0x28   -- same handler as GS_WORLD_END_WALK_IN
    equ GS_ENDING_SETUP          0x29
    equ GS_ENDING_TEXT1          0x2A
    equ GS_ENDING_TEXT2_WALK     0x2B
    equ GS_ENDING_RISE           0x2C
    equ GS_ENDING_TEXT3          0x2D
    equ GS_ENDING_ROCKET_ARRIVES 0x2E
    equ GS_ENDING_BOARD_ROCKET   0x2F
    equ GS_ENDING_LIFT_OFF       0x30
    equ GS_ENDING_FLIGHT         0x31   -- the rocket flies
    equ GS_ENDING_SCROLL_AWAY    0x32   -- blank columns replace the landscape
    equ GS_CREDITS_PAGE          0x33   -- write one page
    equ GS_CREDITS_IN            0x34   -- the page slides in
    equ GS_CREDITS_HOLD          0x35
    equ GS_CREDITS_OUT           0x36   -- the page slides out
    equ GS_ENDING_ROCKET_LEAVES  0x37   -- the rocket leaves; prepare THE END
    equ GS_ENDING_LAST           0x38   -- THE END slides in, wait for a button, back to the title

    -- Game over, time up
    equ GS_GAME_OVER             0x39
    equ GS_GAME_OVER_WAIT        0x3A
    equ GS_TIME_UP               0x3B
    equ GS_TIME_UP_WAIT          0x3C
    equ GS_UNUSED_3D             0x3D
