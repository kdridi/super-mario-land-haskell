{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

-- Player, sprite records, jump, shots, points.

module Game.Include.Player where

import SM83

pattern REC_Y = Sym "REC_Y"
pattern REC_X = Sym "REC_X"
pattern REC_FRAME = Sym "REC_FRAME"
pattern REC_PRIORITY = Sym "REC_PRIORITY"
pattern REC_FLIP = Sym "REC_FLIP"
pattern REC_ATTR = Sym "REC_ATTR"
pattern REC_JUMP_STATE = Sym "REC_JUMP_STATE"
pattern REC_ARC_INDEX = Sym "REC_ARC_INDEX"
pattern REC_ARC_RESUME = Sym "REC_ARC_RESUME"
pattern REC_ON_GROUND = Sym "REC_ON_GROUND"
pattern REC_MOVE_TIMER = Sym "REC_MOVE_TIMER"
pattern REC_SPEED = Sym "REC_SPEED"
pattern REC_MOVE_DIR = Sym "REC_MOVE_DIR"
pattern REC_RUN_MODE = Sym "REC_RUN_MODE"
pattern REC_STEP_TOGGLE = Sym "REC_STEP_TOGGLE"
pattern REC_HIDDEN = Sym "REC_HIDDEN"
pattern FRAME_LIST_END = Sym "FRAME_LIST_END"
pattern FRAME_LIST_SKIP = Sym "FRAME_LIST_SKIP"
pattern FRAME_LIST_TOGGLE = Sym "FRAME_LIST_TOGGLE"
pattern POWER_SMALL = Sym "POWER_SMALL"
pattern POWER_GROWING = Sym "POWER_GROWING"
pattern POWER_BIG = Sym "POWER_BIG"
pattern POWER_HIT = Sym "POWER_HIT"
pattern POWER_BLINK = Sym "POWER_BLINK"
pattern POWER_FLICKER_FRAMES = Sym "POWER_FLICKER_FRAMES"
pattern ANIM_CROUCH = Sym "ANIM_CROUCH"
pattern SPEED_INDEX_MAX = Sym "SPEED_INDEX_MAX"
pattern MOVE_DIR_SKID = Sym "MOVE_DIR_SKID"
pattern RUN_MODE_WALK = Sym "RUN_MODE_WALK"
pattern RUN_MODE_RUN = Sym "RUN_MODE_RUN"
pattern JUMP_NONE = Sym "JUMP_NONE"
pattern JUMP_RISING = Sym "JUMP_RISING"
pattern JUMP_FALLING = Sym "JUMP_FALLING"
pattern JUMP_AIR_MOMENTUM = Sym "JUMP_AIR_MOMENTUM"
pattern ARC_CUT_INDEX = Sym "ARC_CUT_INDEX"
pattern STOMP_BOUNCE_ARC = Sym "STOMP_BOUNCE_ARC"
pattern ARC_APEX = Sym "ARC_APEX"
pattern ARC_END = Sym "ARC_END"
pattern STAR_STEPS = Sym "STAR_STEPS"
pattern SHOT_RIGHT = Sym "SHOT_RIGHT"
pattern SHOT_LEFT = Sym "SHOT_LEFT"
pattern SHOT_UP = Sym "SHOT_UP"
pattern SHOT_DOWN = Sym "SHOT_DOWN"
pattern AUTO_FIRE_DELAY = Sym "AUTO_FIRE_DELAY"
pattern VEHICLE_BLOCKED = Sym "VEHICLE_BLOCKED"
pattern LIVES_LOSE = Sym "LIVES_LOSE"
pattern LIVES_MAX = Sym "LIVES_MAX"
pattern POPUP_COIN = Sym "POPUP_COIN"
pattern POPUP_LIFE = Sym "POPUP_LIFE"
pattern POPUP_FRAMES = Sym "POPUP_FRAMES"

playerInc :: Include
playerInc = include "player.inc" $ do
    -- Fields of a sprite record (wPlayer, wRecord1-wRecord4); byte 0: 0 = shown, REC_HIDDEN, $FF = free
    equ REC_Y                1
    equ REC_X                2
    equ REC_FRAME            3          -- index in FrameTable
    equ REC_PRIORITY         4          -- ORed into the sprite attributes
    equ REC_FLIP             5          -- ORed into the sprite attributes: facing
    equ REC_ATTR             6          -- base sprite attributes
    equ REC_JUMP_STATE       7          -- JUMP_*
    equ REC_ARC_INDEX        8          -- index in JumpArcTable
    equ REC_ARC_RESUME       9          -- index to go back to after a cut jump
    equ REC_ON_GROUND        10
    equ REC_MOVE_TIMER       11         -- movement counter: drives the walk animation, ends the skid
    equ REC_SPEED            12
    equ REC_MOVE_DIR         13
    equ REC_RUN_MODE         14         -- RUN_MODE_*
    equ REC_STEP_TOGGLE      15
    equ REC_HIDDEN           0x80       -- byte 0: not visible

    -- Tile list of a frame
    equ FRAME_LIST_END       0xFF
    equ FRAME_LIST_SKIP      0xFE       -- leave this position empty
    equ FRAME_LIST_TOGGLE    0xFD       -- meant to switch the palette of the next tile; has no effect, see DrawObjects

    -- hPower
    equ POWER_SMALL          0x00
    equ POWER_GROWING        0x01
    equ POWER_BIG            0x02
    equ POWER_HIT            0x03       -- just hit, shrinking
    equ POWER_BLINK          0x04       -- small and invulnerable for $40 frames
    equ POWER_FLICKER_FRAMES 0x50       -- hTimer for POWER_GROWING and POWER_HIT

    -- Walking (wPlayerAnim, wPlayerSpeed, wPlayerMoveDir, wPlayerRunMode)
    equ ANIM_CROUCH          0x18       -- frame of the crouching big player; he then has the small height
    equ SPEED_INDEX_MAX      0x06       -- top speed on the ground
    equ MOVE_DIR_SKID        0x01       -- skidding after a reversal (otherwise PAD_RIGHT, PAD_LEFT or 0)
    equ RUN_MODE_WALK        0x02
    equ RUN_MODE_RUN         0x04       -- B held at speed 3 or more; jumps are higher

    -- Jump
    equ JUMP_NONE            0x00
    equ JUMP_RISING          0x01
    equ JUMP_FALLING         0x02
    equ JUMP_AIR_MOMENTUM    0x30       -- wPlayerSpeed at take-off, high enough to last the whole jump
    equ ARC_CUT_INDEX        0x0F       -- a released jump skips to this arc index, the slow top part
    equ STOMP_BOUNCE_ARC     0x0D       -- arc index after a stomp: a short bounce
    equ ARC_APEX             0x7F       -- step table: top of the arc, falling starts
    equ ARC_END              0x7F       -- step table: end marker (the same byte as ARC_APEX)

    -- Star
    equ STAR_STEPS           0xF8       -- wStarTimer: one step every 4 frames

    -- Shots (hShotFlags)
    equ SHOT_RIGHT           0x01
    equ SHOT_LEFT            0x02       -- only SHOT_RIGHT is tested
    equ SHOT_UP              0x04
    equ SHOT_DOWN            0x08       -- only SHOT_UP is tested
    equ AUTO_FIRE_DELAY      0x0C       -- vehicle levels: with A held, one shot every 13 frames

    -- Vehicle levels
    equ VEHICLE_BLOCKED      0xFF       -- answer of VehicleProbeUp and VehicleProbeDown: no vertical move

    -- Lives
    equ LIVES_LOSE           0xFF       -- wLivesRequest: lose one life; any other value but 0 gains one
    equ LIVES_MAX            0x99       -- BCD

    -- Score popups (hPopupValue, wPopupMode)
    equ POPUP_COIN           0xC0       -- a spinning coin, no points
    equ POPUP_LIFE           0xFF       -- a life was won, no points
    equ POPUP_FRAMES         0x20       -- steps of the rise, 1 pixel each
