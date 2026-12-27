{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

-- Objects: enemies, items, platforms and their shots. See Game/Objects/ScriptVm.hs for the way they work.

module Game.Include.Objects where

import SM83

pattern OBJ_SLOTS = Sym "OBJ_SLOTS"
pattern OBJ_SLOT_SIZE = Sym "OBJ_SLOT_SIZE"
pattern OBJ_MOVE = Sym "OBJ_MOVE"
pattern OBJ_Y = Sym "OBJ_Y"
pattern OBJ_X = Sym "OBJ_X"
pattern OBJ_SCRIPT_POS = Sym "OBJ_SCRIPT_POS"
pattern OBJ_DIR = Sym "OBJ_DIR"
pattern OBJ_FRAME = Sym "OBJ_FRAME"
pattern OBJ_EDGE = Sym "OBJ_EDGE"
pattern OBJ_REPEAT = Sym "OBJ_REPEAT"
pattern OBJ_SPEED = Sym "OBJ_SPEED"
pattern OBJ_SIZE = Sym "OBJ_SIZE"
pattern OBJ_CARRY = Sym "OBJ_CARRY"
pattern OBJ_CLASS = Sym "OBJ_CLASS"
pattern OBJ_GONE_X = Sym "OBJ_GONE_X"
pattern OBJ_GONE_Y = Sym "OBJ_GONE_Y"
pattern OBJ_SPRITES_MAX = Sym "OBJ_SPRITES_MAX"
pattern SPRITE_Y_HIDDEN = Sym "SPRITE_Y_HIDDEN"
pattern OBJT_CHIBIBO = Sym "OBJT_CHIBIBO"
pattern OBJT_CHIBIBO_FLAT = Sym "OBJT_CHIBIBO_FLAT"
pattern OBJT_PAKKUN = Sym "OBJT_PAKKUN"
pattern OBJT_GANCHAN_SPAWNER = Sym "OBJT_GANCHAN_SPAWNER"
pattern OBJT_NOKOBON = Sym "OBJT_NOKOBON"
pattern OBJT_NOKOBON_BOMB = Sym "OBJT_NOKOBON_BOMB"
pattern OBJT_STOMPING_FIST = Sym "OBJT_STOMPING_FIST"
pattern OBJT_LIFT_RISE_IN = Sym "OBJT_LIFT_RISE_IN"
pattern OBJT_KING_TOTOMESU = Sym "OBJT_KING_TOTOMESU"
pattern OBJT_POMPON_FLOWER = Sym "OBJT_POMPON_FLOWER"
pattern OBJT_PLATFORM3_VERTICAL = Sym "OBJT_PLATFORM3_VERTICAL"
pattern OBJT_PLATFORM3_HORIZONTAL = Sym "OBJT_PLATFORM3_HORIZONTAL"
pattern OBJT_TIMED_FALLER_2W = Sym "OBJT_TIMED_FALLER_2W"
pattern OBJT_KNOCKED_OFF = Sym "OBJT_KNOCKED_OFF"
pattern OBJT_FLY = Sym "OBJT_FLY"
pattern OBJT_FLY_STOMPED = Sym "OBJT_FLY_STOMPED"
pattern OBJT_HONEN = Sym "OBJT_HONEN"
pattern OBJT_CHIBIBO_KNOCKED = Sym "OBJT_CHIBIBO_KNOCKED"
pattern OBJT_NOKOBON_KNOCKED = Sym "OBJT_NOKOBON_KNOCKED"
pattern OBJT_LIFT_IDLE = Sym "OBJT_LIFT_IDLE"
pattern OBJT_LIFT_RISING = Sym "OBJT_LIFT_RISING"
pattern OBJT_FLY_KNOCKED = Sym "OBJT_FLY_KNOCKED"
pattern OBJT_MEKABON = Sym "OBJT_MEKABON"
pattern OBJT_MEKABON_HEAD = Sym "OBJT_MEKABON_HEAD"
pattern OBJT_MEKABON_HEADLESS = Sym "OBJT_MEKABON_HEADLESS"
pattern OBJT_MEKABON_KNOCKED = Sym "OBJT_MEKABON_KNOCKED"
pattern OBJT_DRAGONZAMASU = Sym "OBJT_DRAGONZAMASU"
pattern OBJT_TOTOMESU_FIRE_START = Sym "OBJT_TOTOMESU_FIRE_START"
pattern OBJT_MEKABON_STOMPED = Sym "OBJT_MEKABON_STOMPED"
pattern OBJT_YURARIN = Sym "OBJT_YURARIN"
pattern OBJT_TOTOMESU_FIRE = Sym "OBJT_TOTOMESU_FIRE"
pattern OBJT_SHOT_LEFT_START = Sym "OBJT_SHOT_LEFT_START"
pattern OBJT_GUNION = Sym "OBJT_GUNION"
pattern OBJT_GUNION_BURST = Sym "OBJT_GUNION_BURST"
pattern OBJT_GUNION_HALF = Sym "OBJT_GUNION_HALF"
pattern OBJT_AIMED_SHOT = Sym "OBJT_AIMED_SHOT"
pattern OBJT_YURARIN_BOO = Sym "OBJT_YURARIN_BOO"
pattern OBJT_SUU = Sym "OBJT_SUU"
pattern OBJT_NULL = Sym "OBJT_NULL"
pattern OBJT_VANISH = Sym "OBJT_VANISH"
pattern OBJT_MUSHROOM_OUT = Sym "OBJT_MUSHROOM_OUT"
pattern OBJT_MUSHROOM = Sym "OBJT_MUSHROOM"
pattern OBJT_HEART_OUT = Sym "OBJT_HEART_OUT"
pattern OBJT_HEART = Sym "OBJT_HEART"
pattern OBJT_STAR_OUT = Sym "OBJT_STAR_OUT"
pattern OBJT_FLOWER_OUT = Sym "OBJT_FLOWER_OUT"
pattern OBJT_FLOWER = Sym "OBJT_FLOWER"
pattern OBJT_TORION_GROUP = Sym "OBJT_TORION_GROUP"
pattern OBJT_TORION = Sym "OBJT_TORION"
pattern OBJT_TOKOTOKO = Sym "OBJT_TOKOTOKO"
pattern OBJT_HIYOIHOI = Sym "OBJT_HIYOIHOI"
pattern OBJT_GANCHAN_THROWN = Sym "OBJT_GANCHAN_THROWN"
pattern OBJT_STAR = Sym "OBJT_STAR"
pattern OBJT_DROP_HAZARD = Sym "OBJT_DROP_HAZARD"
pattern OBJT_FALL_PLATFORM_IDLE = Sym "OBJT_FALL_PLATFORM_IDLE"
pattern OBJT_FALL_PLATFORM = Sym "OBJT_FALL_PLATFORM"
pattern OBJT_PLATFORM3_DIAG_DOWN = Sym "OBJT_PLATFORM3_DIAG_DOWN"
pattern OBJT_PLATFORM3_DIAG_UP = Sym "OBJT_PLATFORM3_DIAG_UP"
pattern OBJT_PLATFORM2_VERTICAL = Sym "OBJT_PLATFORM2_VERTICAL"
pattern OBJT_PLATFORM2_HORIZONTAL = Sym "OBJT_PLATFORM2_HORIZONTAL"
pattern OBJT_BATADON = Sym "OBJT_BATADON"
pattern OBJT_BATADON_STOMPED = Sym "OBJT_BATADON_STOMPED"
pattern OBJT_BATADON_KNOCKED = Sym "OBJT_BATADON_KNOCKED"
pattern OBJT_GAO = Sym "OBJT_GAO"
pattern OBJT_GAO_STOMPED = Sym "OBJT_GAO_STOMPED"
pattern OBJT_GAO_KNOCKED = Sym "OBJT_GAO_KNOCKED"
pattern OBJT_BUNBUN = Sym "OBJT_BUNBUN"
pattern OBJT_BUNBUN_STOMPED = Sym "OBJT_BUNBUN_STOMPED"
pattern OBJT_BUNBUN_KNOCKED = Sym "OBJT_BUNBUN_KNOCKED"
pattern OBJT_BUNBUN_ARROW = Sym "OBJT_BUNBUN_ARROW"
pattern OBJT_BLAST = Sym "OBJT_BLAST"
pattern OBJT_GANCHAN = Sym "OBJT_GANCHAN"
pattern OBJT_TAMAO = Sym "OBJT_TAMAO"
pattern OBJT_GIRA_LAUNCHER = Sym "OBJT_GIRA_LAUNCHER"
pattern OBJT_GIRA_START = Sym "OBJT_GIRA_START"
pattern OBJT_GIRA = Sym "OBJT_GIRA"
pattern OBJT_RIDE_PLATFORM_IDLE = Sym "OBJT_RIDE_PLATFORM_IDLE"
pattern OBJT_RIDE_PLATFORM_UP = Sym "OBJT_RIDE_PLATFORM_UP"
pattern OBJT_RIDE_PLATFORM_RIGHT = Sym "OBJT_RIDE_PLATFORM_RIGHT"
pattern OBJT_EXPLOSION = Sym "OBJT_EXPLOSION"
pattern OBJT_ROKETON_SHOT_START = Sym "OBJT_ROKETON_SHOT_START"
pattern OBJT_POMPON_POLLEN = Sym "OBJT_POMPON_POLLEN"
pattern OBJT_ROKETON = Sym "OBJT_ROKETON"
pattern OBJT_CHICKEN = Sym "OBJT_CHICKEN"
pattern OBJT_ORBITING_FIRE = Sym "OBJT_ORBITING_FIRE"
pattern OBJT_PAKKUN_UPSIDE_DOWN = Sym "OBJT_PAKKUN_UPSIDE_DOWN"
pattern OBJT_PIONPI = Sym "OBJT_PIONPI"
pattern OBJT_PIONPI_STUNNED = Sym "OBJT_PIONPI_STUNNED"
pattern OBJT_SHOT_LEFT = Sym "OBJT_SHOT_LEFT"
pattern OBJT_CHIKAKO = Sym "OBJT_CHIKAKO"
pattern OBJT_DIAG_SHOT = Sym "OBJT_DIAG_SHOT"
pattern OBJT_TATANGA_ARRIVAL = Sym "OBJT_TATANGA_ARRIVAL"
pattern OBJT_TATANGA_SHOT_START = Sym "OBJT_TATANGA_SHOT_START"
pattern OBJT_TATANGA_SHOT_UP = Sym "OBJT_TATANGA_SHOT_UP"
pattern OBJT_TATANGA_SHOT_LEVEL = Sym "OBJT_TATANGA_SHOT_LEVEL"
pattern OBJT_TATANGA_SHOT_DOWN = Sym "OBJT_TATANGA_SHOT_DOWN"
pattern OBJT_TATANGA = Sym "OBJT_TATANGA"
pattern OBJT_BIOKINTON = Sym "OBJT_BIOKINTON"
pattern OBJT_BIOKINTON_BREAK = Sym "OBJT_BIOKINTON_BREAK"
pattern OBJT_FREE = Sym "OBJT_FREE"
pattern EV_NONE = Sym "EV_NONE"
pattern EV_HURTS = Sym "EV_HURTS"
pattern EDGE_LEDGE_TURN = Sym "EDGE_LEDGE_TURN"
pattern EDGE_GRAVITY = Sym "EDGE_GRAVITY"
pattern EDGE_SIDE_TURN = Sym "EDGE_SIDE_TURN"
pattern EDGE_SIDE_STOP = Sym "EDGE_SIDE_STOP"
pattern EDGE_SIDE_RESTART = Sym "EDGE_SIDE_RESTART"
pattern EDGE_DOWN_TURN = Sym "EDGE_DOWN_TURN"
pattern EDGE_DOWN_STOP = Sym "EDGE_DOWN_STOP"
pattern EDGE_DOWN_RESTART = Sym "EDGE_DOWN_RESTART"
pattern EDGE_UP_TURN = Sym "EDGE_UP_TURN"
pattern EDGE_UP_STOP = Sym "EDGE_UP_STOP"
pattern EDGE_UP_RESTART = Sym "EDGE_UP_RESTART"
pattern SIZE_PLATFORM = Sym "SIZE_PLATFORM"
pattern PTS_100 = Sym "PTS_100"
pattern PTS_400 = Sym "PTS_400"
pattern PTS_800 = Sym "PTS_800"
pattern PTS_5000 = Sym "PTS_5000"
pattern SCR_STAY = Sym "SCR_STAY"
pattern SCR_REPEAT = Sym "SCR_REPEAT"
pattern SCR_DIR = Sym "SCR_DIR"
pattern SCR_SPAWN = Sym "SCR_SPAWN"
pattern SCR_EDGE = Sym "SCR_EDGE"
pattern SCR_BECOME = Sym "SCR_BECOME"
pattern SCR_SPEED = Sym "SCR_SPEED"
pattern SCR_SPAWN_RANDOM = Sym "SCR_SPAWN_RANDOM"
pattern SCR_WAIT_PLAYER = Sym "SCR_WAIT_PLAYER"
pattern SCR_ALL_VANISH = Sym "SCR_ALL_VANISH"
pattern SCR_FRAME = Sym "SCR_FRAME"
pattern SCR_NOISE = Sym "SCR_NOISE"
pattern SCR_SFX = Sym "SCR_SFX"
pattern SCR_RESTART_IF_FAR = Sym "SCR_RESTART_IF_FAR"
pattern SCR_PLACE = Sym "SCR_PLACE"
pattern SCR_SONG = Sym "SCR_SONG"
pattern SCR_RESTART = Sym "SCR_RESTART"
pattern WAIT_PLAYER_AWAY = Sym "WAIT_PLAYER_AWAY"
pattern WAIT_PLAYER_NEAR = Sym "WAIT_PLAYER_NEAR"
pattern DIR_RIGHT = Sym "DIR_RIGHT"
pattern DIR_DOWN = Sym "DIR_DOWN"
pattern DIR_FLIP_RIGHT = Sym "DIR_FLIP_RIGHT"
pattern DIR_FLIP_DOWN = Sym "DIR_FLIP_DOWN"
pattern DIR_SET_RIGHT = Sym "DIR_SET_RIGHT"
pattern DIR_SET_DOWN = Sym "DIR_SET_DOWN"
pattern DIR_FACE_PLAYER_X = Sym "DIR_FACE_PLAYER_X"
pattern DIR_FACE_PLAYER_Y = Sym "DIR_FACE_PLAYER_Y"
pattern SPR_RIGHT = Sym "SPR_RIGHT"
pattern SPR_LEFT = Sym "SPR_LEFT"
pattern SPR_DOWN = Sym "SPR_DOWN"
pattern SPR_UP = Sym "SPR_UP"
pattern SPR_XFLIP = Sym "SPR_XFLIP"
pattern SPR_YFLIP = Sym "SPR_YFLIP"
pattern SPR_BEHIND = Sym "SPR_BEHIND"
pattern SPR_END = Sym "SPR_END"
pattern LIST_HARD_ONLY = Sym "LIST_HARD_ONLY"
pattern LIST_END = Sym "LIST_END"

objectsInc :: Include
objectsInc = include "objects.inc" $ do
    -- Object slots (wObjSlots)
    equ OBJ_SLOTS                 0x0A
    equ OBJ_SLOT_SIZE             16

    -- Fields of a slot; byte 0 is the type
    equ OBJ_MOVE                  1     -- move byte in progress: Y step << 4 | X step
    equ OBJ_Y                     2     -- screen Y of the bottom left tile
    equ OBJ_X                     3     -- screen X of the bottom left tile
    equ OBJ_SCRIPT_POS            4     -- offset of the next script byte
    equ OBJ_DIR                   5     -- DIR_RIGHT, DIR_DOWN
    equ OBJ_FRAME                 6     -- OBJF_*
    equ OBJ_EDGE                  7     -- EDGE_*
    equ OBJ_REPEAT                8     -- moves left for the current move byte
    equ OBJ_SPEED                 9     -- high nibble counts up to the low nibble; one move each time it gets there
    equ OBJ_SIZE                  10    -- SIZE_PLATFORM | width << 4 | height, in tiles
    equ OBJ_CARRY                 11    -- 1 = the player stands on it and moves with it
    equ OBJ_CLASS                 12    -- PTS_* | shots it still absorbs

    -- Limits checked by DrawSlots
    equ OBJ_GONE_X                0xE0  -- X from here up: the object left the screen, its slot is freed
    equ OBJ_GONE_Y                0xC0  -- Y from here up: it fell out, its slot is freed
    equ OBJ_SPRITES_MAX           0x14  -- sprites that all objects together can show
    equ SPRITE_Y_HIDDEN           0xB4  -- Y of the unused sprites, below the screen

    -- Object types: index in the tables of Game/Objects/Data/Behaviour.hs. "N shots" is the number of hits that destroys the
    -- object; one shot is enough for the others that a shot can hit.
    equ OBJT_CHIBIBO              0x00  -- walks, falls, turns at walls but not at ledges. Levels 1-1 to 2-2, 4-1, 4-2
    equ OBJT_CHIBIBO_FLAT         0x01  -- stomped Chibibo: still for 46 frames, then gone
    equ OBJT_PAKKUN               0x02  -- comes 16 pixels out of its pipe and goes back; stays in while the player is close
    equ OBJT_GANCHAN_SPAWNER      0x03  -- invisible and still: drops a GANCHAN every 228 frames. Levels 3-1, 3-2
    equ OBJT_NOKOBON              0x04  -- walks like CHIBIBO but also turns at ledges. In every level on foot
    equ OBJT_NOKOBON_BOMB         0x05  -- stomped Nokobon: lies 31 frames, blinks 32 more, then becomes BLAST
    equ OBJT_STOMPING_FIST        0x06  -- goes 16 pixels down and back up, rests, again; nothing destroys it. Level 4-3
    equ OBJT_LIFT_RISE_IN         0x07  -- 1-tile platform that rises 3 pixels, then becomes LIFT_IDLE. Levels 1-3, 3-2
    equ OBJT_KING_TOTOMESU        0x08  -- boss of 1-3: bobs 20 pixels and spits TOTOMESU_FIRE; 5 shots
    equ OBJT_POMPON_FLOWER        0x09  -- walks, turns at ledges, stops every 154 frames to throw POMPON_POLLEN; 2 shots. Level 4-2
    equ OBJT_PLATFORM3_VERTICAL   0x0A  -- 3-tile platform: 60 pixels down, 60 up
    equ OBJT_PLATFORM3_HORIZONTAL 0x0B  -- 3-tile platform: 53 pixels left, 53 right
    equ OBJT_TIMED_FALLER_2W      0x0C  -- 2-tile platform: falls 176 frames after it appears, hurts from the side. Levels 1-3, 4-1
    equ OBJT_KNOCKED_OFF          0x0D  -- common end of a defeated object: hops away from the player and falls off the screen
    equ OBJT_FLY                  0x0E  -- hops towards the player; 2 shots. Levels 1-1, 3-2, 3-3
    equ OBJT_FLY_STOMPED          0x0F  -- 46 frames on the ground, then FLY_KNOCKED
    equ OBJT_HONEN                0x10  -- leaps 114 pixels straight up out of the water and falls back. Levels 2-1, 2-3
    equ OBJT_CHIBIBO_KNOCKED      0x11  -- upside-down picture, then KNOCKED_OFF at once
    equ OBJT_NOKOBON_KNOCKED      0x12  -- upside-down picture, then KNOCKED_OFF at once
    equ OBJT_LIFT_IDLE            0x13  -- 1-tile platform, still until the player stands on it, then LIFT_RISING
    equ OBJT_LIFT_RISING          0x14  -- rises 68 pixels, 1 every 2 frames, waits 256 frames, then disappears
    equ OBJT_FLY_KNOCKED          0x15  -- upside-down picture, then KNOCKED_OFF; also for PIONPI
    equ OBJT_MEKABON              0x16  -- walks, turns at ledges; every 162 frames throws its head (MEKABON_HEADLESS). Level 2-2
    equ OBJT_MEKABON_HEAD         0x17  -- flies out towards the player in a loop and comes back, 122 frames
    equ OBJT_MEKABON_HEADLESS     0x18  -- stands for 121 frames, then MEKABON again
    equ OBJT_MEKABON_KNOCKED      0x19  -- upside-down picture, then KNOCKED_OFF; also for SUU
    equ OBJT_DRAGONZAMASU         0x1A  -- boss of 2-3: swims up and down and fires SHOT_LEFT; 20 shots
    equ OBJT_TOTOMESU_FIRE_START  0x1B  -- places the fire at the mouth of the boss, then TOTOMESU_FIRE
    equ OBJT_MEKABON_STOMPED      0x1C  -- 92 frames on the ground, then MEKABON_KNOCKED; also for SUU
    equ OBJT_YURARIN              0x1D  -- swims left, drifting towards the height of the player; 2 shots. Level 2-3
    equ OBJT_TOTOMESU_FIRE        0x1E  -- flies left 1 pixel per frame
    equ OBJT_SHOT_LEFT_START      0x1F  -- places the shot at the mouth of DRAGONZAMASU, then SHOT_LEFT
    equ OBJT_GUNION               0x20  -- bobs 8 pixels; 3 shots, then GUNION_BURST. Level 2-3
    equ OBJT_GUNION_BURST         0x21  -- puff that releases two GUNION_HALF
    equ OBJT_GUNION_HALF          0x22  -- flies left 1 pixel every 2 frames
    equ OBJT_AIMED_SHOT           0x23  -- flies diagonally towards where the player was when it was fired
    equ OBJT_YURARIN_BOO          0x24  -- leaps like HONEN and fires AIMED_SHOT at the top; 2 shots. Levels 2-1 to 2-3
    equ OBJT_SUU                  0x25  -- waits until the player is below, drops to the ground, climbs back; 2 shots. Level 3-2
    equ OBJT_NULL                 0x26  -- frees its slot at once; nothing creates it
    equ OBJT_VANISH               0x27  -- puff for 32 frames, then gone; what SCR_ALL_VANISH turns every object into
    equ OBJT_MUSHROOM_OUT         0x28  -- hops out of its block for 50 frames, then MUSHROOM
    equ OBJT_MUSHROOM             0x29  -- walks, falls, turns at walls; makes the player big. A bump from below makes it hop
    equ OBJT_HEART_OUT            0x2A  -- hops out of its block for 50 frames, then HEART
    equ OBJT_HEART                0x2B  -- walks like the mushroom; one more life
    equ OBJT_STAR_OUT             0x2C  -- leaves its block in 4 frames, then STAR
    equ OBJT_FLOWER_OUT           0x2D  -- rises out of its block in 21 frames, then FLOWER
    equ OBJT_FLOWER               0x2E  -- still; gives the fire power to the big player, makes the small one big
    equ OBJT_TORION_GROUP         0x2F  -- swims right, releases two TORION, then becomes one itself. Level 2-3
    equ OBJT_TORION               0x30  -- swims left, turns towards the height of the player and comes back faster to the right
    equ OBJT_TOKOTOKO             0x31  -- runs 6 pixels every 5 frames, falls, turns at walls. Levels 3-1, 3-3
    equ OBJT_HIYOIHOI             0x32  -- boss of 3-3: steps 12 pixels aside and back, throws a rock every 116 frames; 10 shots
    equ OBJT_GANCHAN_THROWN       0x33  -- places the rock in the hands of HIYOIHOI, then GANCHAN
    equ OBJT_STAR                 0x34  -- bounces away; the player is invincible for STAR_STEPS
    equ OBJT_DROP_HAZARD          0x35  -- waits until the player is below, then falls; hurts. Level 3-2
    equ OBJT_FALL_PLATFORM_IDLE   0x36  -- 1-tile platform, still until the player stands on it, then FALL_PLATFORM. 9 levels
    equ OBJT_FALL_PLATFORM        0x37  -- waits 8 frames, then falls 1 pixel per frame
    equ OBJT_PLATFORM3_DIAG_DOWN  0x38  -- 3-tile platform: 38 pixels down-left and back. Levels 3-3, 4-1
    equ OBJT_PLATFORM3_DIAG_UP    0x39  -- 3-tile platform: 38 pixels up-left and back. Levels 3-3, 4-1
    equ OBJT_PLATFORM2_VERTICAL   0x3A  -- 2-tile platform: 60 pixels down, 60 up
    equ OBJT_PLATFORM2_HORIZONTAL 0x3B  -- 2-tile platform: 53 pixels left, 53 right
    equ OBJT_BATADON              0x3C  -- hops towards the player, higher than FLY; 3 shots. Levels 3-1, 3-3
    equ OBJT_BATADON_STOMPED      0x3D  -- 46 frames on the ground, then BATADON_KNOCKED
    equ OBJT_BATADON_KNOCKED      0x3E  -- upside-down picture, then KNOCKED_OFF
    equ OBJT_GAO                  0x3F  -- sits and fires AIMED_SHOT every 137 frames. Levels 1-1 (hard mode), 1-3, 4-2
    equ OBJT_GAO_STOMPED          0x40  -- 46 frames on the ground, then GAO_KNOCKED; also for TOKOTOKO
    equ OBJT_GAO_KNOCKED          0x41  -- upside-down picture, then KNOCKED_OFF; also for TOKOTOKO
    equ OBJT_BUNBUN               0x42  -- flies left 41 pixels, hovers and drops BUNBUN_ARROW, again. Level 1-2
    equ OBJT_BUNBUN_STOMPED       0x43  -- 46 frames on the ground, then BUNBUN_KNOCKED
    equ OBJT_BUNBUN_KNOCKED       0x44  -- upside-down picture, then KNOCKED_OFF
    equ OBJT_BUNBUN_ARROW         0x45  -- falls 1 pixel per frame
    equ OBJT_BLAST                0x46  -- explosion of the NOKOBON_BOMB: hurts for 43 frames, then gone
    equ OBJT_GANCHAN              0x47  -- rock that bounces to the left; the player can stand on it. Placed in 3-3, or thrown
    equ OBJT_TAMAO                0x48  -- drifts diagonally, turns at every obstacle; nothing destroys it. Level 2-3
    equ OBJT_GIRA_LAUNCHER        0x49  -- column that rises 16 pixels, fires GIRA, goes down. Levels 3-1, 3-2, 4-1, 4-2
    equ OBJT_GIRA_START           0x4A  -- places the shot at the mouth of the launcher, then GIRA towards the player
    equ OBJT_GIRA                 0x4B  -- flies 1 pixel per frame; can be stomped
    equ OBJT_RIDE_PLATFORM_IDLE   0x4C  -- 1-tile platform, still until stood on, then RIDE_PLATFORM_UP; nothing creates it
    equ OBJT_RIDE_PLATFORM_UP     0x4D  -- rises 105 pixels, then RIDE_PLATFORM_RIGHT
    equ OBJT_RIDE_PLATFORM_RIGHT  0x4E  -- moves right 2 pixels per frame until it leaves the screen
    equ OBJT_EXPLOSION            0x4F  -- a boss is destroyed: puff for 33 frames, then every object vanishes
    equ OBJT_ROKETON_SHOT_START   0x50  -- becomes DIAG_SHOT, to the right, at once
    equ OBJT_POMPON_POLLEN        0x51  -- thrown 71 pixels up, then falls off the screen
    equ OBJT_ROKETON              0x52  -- flies left 2 pixels per step with a 22-pixel jink, fires backwards. Level 4-3
    equ OBJT_CHICKEN              0x53  -- flies left; swoops 28 pixels and back near the player. Level 4-3, also from BIOKINTON
    equ OBJT_ORBITING_FIRE        0x54  -- moves round a circle of 48 pixels; nothing destroys it. Levels 4-2, 4-3
    equ OBJT_PAKKUN_UPSIDE_DOWN   0x55  -- hangs from the ceiling: 16 pixels down and back. Levels 4-1, 4-2
    equ OBJT_PIONPI               0x56  -- hops towards the player; stomped it gets up again; 2 shots. Level 4-1
    equ OBJT_PIONPI_STUNNED       0x57  -- 183 frames on the ground, then PIONPI again
    equ OBJT_SHOT_LEFT            0x58  -- flies left 1 pixel per frame
    equ OBJT_CHIKAKO              0x59  -- bobs 8 pixels; 10 shots. Level 4-3
    equ OBJT_DIAG_SHOT            0x5A  -- flies 2 pixels sideways and 1 up or down per step
    equ OBJT_TATANGA_ARRIVAL      0x5B  -- asks for the final song, waits 256 frames, rises 46 pixels, then TATANGA
    equ OBJT_TATANGA_SHOT_START   0x5C  -- grows at the mouth of TATANGA, then splits into the three shots below; 51 shots
    equ OBJT_TATANGA_SHOT_UP      0x5D  -- flies left, faster and faster, rising 38 pixels; 3 shots
    equ OBJT_TATANGA_SHOT_LEVEL   0x5E  -- flies left, faster and faster; 6 shots
    equ OBJT_TATANGA_SHOT_DOWN    0x5F  -- flies left, faster and faster, sinking 38 pixels; 3 shots
    equ OBJT_TATANGA              0x60  -- last boss: follows the height of the player and fires; 25 shots, then the game is won
    equ OBJT_BIOKINTON            0x61  -- cloud, first boss of 4-3: drifts diagonally, throws CHICKEN; 20 shots
    equ OBJT_BIOKINTON_BREAK      0x62  -- puff for 33 frames, then TATANGA_ARRIVAL
    equ OBJT_FREE                 0xFF  -- the slot is free

    -- ObjEventTable: anything else is the type that replaces the object
    equ EV_NONE                   0x00  -- nothing happens
    equ EV_HURTS                  0xFF  -- touch column: the player is hurt

    -- OBJ_EDGE: what to do at an obstacle. Without a flag for a side, the object goes through.
    equ EDGE_LEDGE_TURN           0x01  -- turn where the ground ends
    equ EDGE_GRAVITY              0x02  -- fall 1 pixel per frame while there is no ground; the script waits
    equ EDGE_SIDE_TURN            0x04  -- wall: turn round
    equ EDGE_SIDE_STOP            0x08  -- wall: stay
    equ EDGE_SIDE_RESTART         0x0C  -- wall: restart the script
    equ EDGE_DOWN_TURN            0x10  -- ground: go up
    equ EDGE_DOWN_STOP            0x20  -- ground: stay
    equ EDGE_DOWN_RESTART         0x30  -- ground: restart the script
    equ EDGE_UP_TURN              0x40  -- ceiling: go down
    equ EDGE_UP_STOP              0x80  -- ceiling: stay
    equ EDGE_UP_RESTART           0xC0  -- ceiling: restart the script

    -- OBJ_SIZE
    equ SIZE_PLATFORM             0x80  -- the player can stand on it; shots go through

    -- OBJ_CLASS: points, in bits 6-7
    equ PTS_100                   0x00
    equ PTS_400                   0x40
    equ PTS_800                   0x80
    equ PTS_5000                  0xC0  -- also asks for SONG_BOSS when the object appears

    -- Scripts: a byte below $E0 is a move, Y step << 4 | X step in pixels
    equ SCR_STAY                  0x00  -- a move without movement
    equ SCR_REPEAT                0xE0  -- SCR_REPEAT | n: do the last move n more times

    -- Scripts: commands, each followed by one operand unless noted
    equ SCR_DIR                   0xF0  -- set the directions: DIR_*
    equ SCR_SPAWN                 0xF1  -- create an object of this type here
    equ SCR_EDGE                  0xF2  -- set OBJ_EDGE
    equ SCR_BECOME                0xF3  -- change into this type and run its script; OBJT_FREE frees the slot
    equ SCR_SPEED                 0xF4  -- n: one move every n + 1 frames
    equ SCR_SPAWN_RANDOM          0xF5  -- SCR_SPAWN, one time in four
    equ SCR_WAIT_PLAYER           0xF6  -- wait for WAIT_PLAYER_NEAR or WAIT_PLAYER_AWAY
    equ SCR_ALL_VANISH            0xF7  -- every object, this one included, becomes OBJT_VANISH; no operand
    equ SCR_FRAME                 0xF8  -- show this picture: OBJF_*
    equ SCR_NOISE                 0xF9  -- noise effect; the script goes on in the next frame
    equ SCR_SFX                   0xFA  -- square-channel effect; the script goes on in the next frame
    equ SCR_RESTART_IF_FAR        0xFB  -- restart unless the object is less than n pixels to the right of the player
    equ SCR_PLACE                 0xFC  -- set Y to the operand and X to $70
    equ SCR_SONG                  0xFD  -- play a song; the script goes on in the next frame
    equ SCR_RESTART               0xFF  -- back to the start; no operand

    -- Operand of SCR_WAIT_PLAYER; near = the player is at most 20 pixels right or 11 pixels left of the object
    equ WAIT_PLAYER_AWAY          0x00
    equ WAIT_PLAYER_NEAR          0x01

    -- OBJ_DIR uses DIR_RIGHT and DIR_DOWN. In SCR_DIR they are the new directions, and the other bits say what to do.
    equ DIR_RIGHT                 0x01
    equ DIR_DOWN                  0x02
    equ DIR_FLIP_RIGHT            0x04  -- turn round left / right
    equ DIR_FLIP_DOWN             0x08  -- turn round up / down
    equ DIR_SET_RIGHT             0x10  -- go right if DIR_RIGHT is there too, else left
    equ DIR_SET_DOWN              0x20  -- go down if DIR_DOWN is there too, else up
    equ DIR_FACE_PLAYER_X         0x40  -- go to the side of the player
    equ DIR_FACE_PLAYER_Y         0x80  -- go towards the height of the player

    -- Sprite lists (Game/Objects/Data/Sprites.hs): move the cursor by 8 pixels and set the attributes of the next tiles
    equ SPR_RIGHT                 0x01
    equ SPR_LEFT                  0x02
    equ SPR_DOWN                  0x04
    equ SPR_UP                    0x08
    equ SPR_XFLIP                 0x10
    equ SPR_YFLIP                 0x20
    equ SPR_BEHIND                0x40  -- behind background colours 1-3
    equ SPR_END                   0xFF

    -- Enemy lists of the levels
    equ LIST_HARD_ONLY            0x80  -- in the type byte: only once the game has been completed
    equ LIST_END                  0xFF
