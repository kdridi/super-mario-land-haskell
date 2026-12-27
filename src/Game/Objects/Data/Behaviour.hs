{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Objects.Data.Behaviour where

import Game.Common

source :: Source
source = sourceFile "objects/data/behaviour"
    [ section "Object Behaviour" ROM0
        [ objEventTable
        , objTypeTable
        , objScriptTable
        ]
    ]

-- SECTION "Object Behaviour"

-- Three tables indexed by the object type (OBJT_*). To add a type: one row in each of them, one script in Game/Objects/Data/Scripts.hs, and
-- one constant in Game/Include/Objects.hs. Nothing checks at run time that a type number is inside the tables.

-- What the object becomes when something happens to it: another type, EV_NONE (nothing happens) or, in the touch column,
-- EV_HURTS. The columns:
--   1. stomped; for a platform, the player stands on it
--   2. the block under it is bumped
--   3. the player touches it
--   4. hit by the superball, once OBJ_CLASS has no shot left to absorb
--   5. hit by a shot in a vehicle level, under the same condition, or touched by the invincible player
objEventTable :: Asm ()
objEventTable = do
    label ObjEventTable
    db [OBJT_CHIBIBO_FLAT,     OBJT_CHIBIBO_KNOCKED, EV_HURTS, OBJT_CHIBIBO_KNOCKED, OBJT_CHIBIBO_KNOCKED] -- CHIBIBO
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- CHIBIBO_FLAT
    db [EV_NONE,               EV_NONE,              EV_HURTS, OBJT_FREE,            OBJT_FREE] -- PAKKUN
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- GANCHAN_SPAWNER
    db [OBJT_NOKOBON_BOMB,     OBJT_NOKOBON_KNOCKED, EV_HURTS, OBJT_NOKOBON_KNOCKED, OBJT_NOKOBON_KNOCKED] -- NOKOBON
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- NOKOBON_BOMB
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- STOMPING_FIST
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- LIFT_RISE_IN
    db [EV_NONE,               EV_NONE,              EV_HURTS, OBJT_EXPLOSION,       OBJT_EXPLOSION] -- KING_TOTOMESU
    db [OBJT_FREE,             OBJT_FREE,            EV_HURTS, OBJT_FREE,            OBJT_FREE] -- POMPON_FLOWER
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- PLATFORM3_VERTICAL
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- PLATFORM3_HORIZONTAL
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- TIMED_FALLER_2W
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- KNOCKED_OFF
    db [OBJT_FLY_STOMPED,      OBJT_FLY_KNOCKED,     EV_HURTS, OBJT_FLY_KNOCKED,     OBJT_FLY_KNOCKED] -- FLY
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- FLY_STOMPED
    db [OBJT_FREE,             EV_NONE,              EV_HURTS, EV_NONE,              OBJT_VANISH] -- HONEN
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- CHIBIBO_KNOCKED
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- NOKOBON_KNOCKED
    db [OBJT_LIFT_RISING,      EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- LIFT_IDLE
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- LIFT_RISING
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- FLY_KNOCKED
    db [OBJT_MEKABON_STOMPED,  OBJT_MEKABON_KNOCKED, EV_HURTS, OBJT_MEKABON_KNOCKED, OBJT_MEKABON_KNOCKED] -- MEKABON
    db [OBJT_FREE,             OBJT_FREE,            EV_HURTS, OBJT_FREE,            OBJT_FREE] -- MEKABON_HEAD
    db [OBJT_FREE,             OBJT_FREE,            EV_HURTS, OBJT_FREE,            OBJT_FREE] -- MEKABON_HEADLESS
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- MEKABON_KNOCKED
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              OBJT_EXPLOSION] -- DRAGONZAMASU
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- TOTOMESU_FIRE_START
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- MEKABON_STOMPED
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              OBJT_VANISH] -- YURARIN
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- TOTOMESU_FIRE
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- SHOT_LEFT_START
    db [OBJT_FREE,             EV_NONE,              EV_HURTS, OBJT_GUNION_BURST,    OBJT_GUNION_BURST] -- GUNION
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- GUNION_BURST
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- GUNION_HALF
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- AIMED_SHOT
    db [OBJT_FREE,             EV_NONE,              EV_HURTS, EV_NONE,              OBJT_VANISH] -- YURARIN_BOO
    db [OBJT_MEKABON_STOMPED,  OBJT_MEKABON_KNOCKED, EV_HURTS, OBJT_MEKABON_KNOCKED, OBJT_MEKABON_KNOCKED] -- SUU
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- NULL
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- VANISH
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- MUSHROOM_OUT
    db [EV_NONE,               OBJT_MUSHROOM_OUT,    EV_NONE,  EV_NONE,              EV_NONE] -- MUSHROOM
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- HEART_OUT
    db [EV_NONE,               OBJT_HEART_OUT,       EV_NONE,  EV_NONE,              EV_NONE] -- HEART
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- STAR_OUT
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- FLOWER_OUT
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- FLOWER
    db [EV_NONE,               EV_NONE,              EV_HURTS, OBJT_VANISH,          OBJT_VANISH] -- TORION_GROUP
    db [EV_NONE,               EV_NONE,              EV_HURTS, OBJT_VANISH,          OBJT_VANISH] -- TORION
    db [OBJT_GAO_STOMPED,      OBJT_GAO_KNOCKED,     EV_HURTS, OBJT_GAO_KNOCKED,     OBJT_GAO_KNOCKED] -- TOKOTOKO
    db [EV_NONE,               EV_NONE,              EV_HURTS, OBJT_EXPLOSION,       OBJT_EXPLOSION] -- HIYOIHOI
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- GANCHAN_THROWN
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- STAR
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- DROP_HAZARD
    db [OBJT_FALL_PLATFORM,    EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- FALL_PLATFORM_IDLE
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- FALL_PLATFORM
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- PLATFORM3_DIAG_DOWN
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- PLATFORM3_DIAG_UP
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- PLATFORM2_VERTICAL
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- PLATFORM2_HORIZONTAL
    db [OBJT_BATADON_STOMPED,  OBJT_BATADON_KNOCKED, EV_HURTS, OBJT_BATADON_KNOCKED, OBJT_BATADON_KNOCKED] -- BATADON
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- BATADON_STOMPED
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- BATADON_KNOCKED
    db [OBJT_GAO_STOMPED,      OBJT_GAO_KNOCKED,     EV_HURTS, OBJT_GAO_KNOCKED,     OBJT_GAO_KNOCKED] -- GAO
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- GAO_STOMPED
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- GAO_KNOCKED
    db [OBJT_BUNBUN_STOMPED,   OBJT_BUNBUN_KNOCKED,  EV_HURTS, OBJT_BUNBUN_KNOCKED,  OBJT_BUNBUN_KNOCKED] -- BUNBUN
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- BUNBUN_STOMPED
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- BUNBUN_KNOCKED
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- BUNBUN_ARROW
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- BLAST
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- GANCHAN
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- TAMAO
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- GIRA_LAUNCHER
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- GIRA_START
    db [OBJT_KNOCKED_OFF,      OBJT_KNOCKED_OFF,     EV_HURTS, EV_NONE,              OBJT_KNOCKED_OFF] -- GIRA
    db [OBJT_RIDE_PLATFORM_UP, EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- RIDE_PLATFORM_IDLE
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- RIDE_PLATFORM_UP
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- RIDE_PLATFORM_RIGHT
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- EXPLOSION
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- ROKETON_SHOT_START
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- POMPON_POLLEN
    db [OBJT_FREE,             OBJT_FREE,            EV_HURTS, OBJT_FREE,            OBJT_VANISH] -- ROKETON
    db [OBJT_FREE,             OBJT_FREE,            EV_HURTS, OBJT_FREE,            OBJT_VANISH] -- CHICKEN
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- ORBITING_FIRE
    db [EV_NONE,               EV_NONE,              EV_HURTS, OBJT_FREE,            OBJT_FREE] -- PAKKUN_UPSIDE_DOWN
    db [OBJT_PIONPI_STUNNED,   OBJT_FLY_KNOCKED,     EV_HURTS, OBJT_FLY_KNOCKED,     OBJT_FLY_KNOCKED] -- PIONPI
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- PIONPI_STUNNED
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- SHOT_LEFT
    db [OBJT_FREE,             OBJT_FREE,            EV_HURTS, OBJT_FREE,            OBJT_VANISH] -- CHIKAKO
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              EV_NONE] -- DIAG_SHOT
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- TATANGA_ARRIVAL
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              OBJT_FREE] -- TATANGA_SHOT_START
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              OBJT_FREE] -- TATANGA_SHOT_UP
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              OBJT_FREE] -- TATANGA_SHOT_LEVEL
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              OBJT_FREE] -- TATANGA_SHOT_DOWN
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              OBJT_EXPLOSION] -- TATANGA
    db [EV_NONE,               EV_NONE,              EV_HURTS, EV_NONE,              OBJT_BIOKINTON_BREAK] -- BIOKINTON
    db [EV_NONE,               EV_NONE,              EV_NONE,  EV_NONE,              EV_NONE] -- BIOKINTON_BREAK

-- First values of OBJ_EDGE, OBJ_SIZE and OBJ_CLASS:
--   1. gravity and what to do at an obstacle, EDGE_*
--   2. SIZE_PLATFORM | width << 4 | height, in tiles
--   3. PTS_* | number of shots absorbed before the object reacts
objTypeTable :: Asm ()
objTypeTable = do
    label ObjTypeTable
    db [EDGE_GRAVITY .|. EDGE_SIDE_TURN,                     (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- CHIBIBO
    db [EDGE_GRAVITY,                                      (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- CHIBIBO_FLAT
    db [EDGE_LEDGE_TURN,                                   (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- PAKKUN
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- GANCHAN_SPAWNER
    db [EDGE_LEDGE_TURN .|. EDGE_GRAVITY .|. EDGE_SIDE_TURN,   (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- NOKOBON
    db [EDGE_GRAVITY,                                      (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- NOKOBON_BOMB
    db [0,                                                 (2 .<<. 4) .|. 2,                 PTS_100 .|. 0] -- STOMPING_FIST
    db [0,                                                 SIZE_PLATFORM .|. (1 .<<. 4) .|. 1, PTS_100 .|. 0] -- LIFT_RISE_IN
    db [EDGE_LEDGE_TURN .|. EDGE_SIDE_STOP,                  (3 .<<. 4) .|. 3,                 PTS_5000 .|. 4] -- KING_TOTOMESU
    db [EDGE_LEDGE_TURN .|. EDGE_GRAVITY .|. EDGE_SIDE_TURN,   (2 .<<. 4) .|. 2,                 PTS_800 .|. 1] -- POMPON_FLOWER
    db [0,                                                 SIZE_PLATFORM .|. (3 .<<. 4) .|. 1, PTS_100 .|. 0] -- PLATFORM3_VERTICAL
    db [0,                                                 SIZE_PLATFORM .|. (3 .<<. 4) .|. 1, PTS_100 .|. 0] -- PLATFORM3_HORIZONTAL
    db [0,                                                 SIZE_PLATFORM .|. (2 .<<. 4) .|. 1, PTS_100 .|. 0] -- TIMED_FALLER_2W
    db [0,                                                 (0 .<<. 4) .|. 0,                 PTS_100 .|. 0] -- KNOCKED_OFF
    db [EDGE_SIDE_TURN .|. EDGE_DOWN_RESTART,                (2 .<<. 4) .|. 2,                 PTS_400 .|. 1] -- FLY
    db [EDGE_GRAVITY,                                      (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- FLY_STOMPED
    db [0,                                                 (1 .<<. 4) .|. 2,                 PTS_100 .|. 0] -- HONEN
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- CHIBIBO_KNOCKED
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- NOKOBON_KNOCKED
    db [0,                                                 SIZE_PLATFORM .|. (1 .<<. 4) .|. 1, PTS_100 .|. 0] -- LIFT_IDLE
    db [EDGE_SIDE_STOP,                                    SIZE_PLATFORM .|. (1 .<<. 4) .|. 1, PTS_100 .|. 0] -- LIFT_RISING
    db [0,                                                 (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- FLY_KNOCKED
    db [EDGE_LEDGE_TURN .|. EDGE_GRAVITY .|. EDGE_SIDE_TURN,   (2 .<<. 4) .|. 2,                 PTS_400 .|. 0] -- MEKABON
    db [0,                                                 (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- MEKABON_HEAD
    db [0,                                                 (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- MEKABON_HEADLESS
    db [0,                                                 (2 .<<. 4) .|. 2,                 PTS_100 .|. 0] -- MEKABON_KNOCKED
    db [EDGE_DOWN_TURN .|. EDGE_UP_TURN,                     (2 .<<. 4) .|. 4,                 PTS_5000 .|. 19] -- DRAGONZAMASU
    db [0,                                                 (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- TOTOMESU_FIRE_START
    db [EDGE_GRAVITY,                                      (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- MEKABON_STOMPED
    db [0,                                                 (2 .<<. 4) .|. 2,                 PTS_400 .|. 1] -- YURARIN
    db [0,                                                 (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- TOTOMESU_FIRE
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- SHOT_LEFT_START
    db [0,                                                 (2 .<<. 4) .|. 2,                 PTS_800 .|. 2] -- GUNION
    db [0,                                                 (2 .<<. 4) .|. 2,                 PTS_100 .|. 0] -- GUNION_BURST
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- GUNION_HALF
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- AIMED_SHOT
    db [0,                                                 (2 .<<. 4) .|. 2,                 PTS_400 .|. 1] -- YURARIN_BOO
    db [EDGE_DOWN_STOP .|. EDGE_UP_RESTART,                  (2 .<<. 4) .|. 2,                 PTS_400 .|. 1] -- SUU
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- NULL
    db [0,                                                 (2 .<<. 4) .|. 2,                 PTS_100 .|. 0] -- VANISH
    db [EDGE_SIDE_TURN .|. EDGE_DOWN_STOP,                   (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- MUSHROOM_OUT
    db [EDGE_GRAVITY .|. EDGE_SIDE_TURN,                     (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- MUSHROOM
    db [EDGE_SIDE_TURN .|. EDGE_DOWN_STOP,                   (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- HEART_OUT
    db [EDGE_GRAVITY .|. EDGE_SIDE_TURN,                     (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- HEART
    db [EDGE_SIDE_TURN,                                    (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- STAR_OUT
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- FLOWER_OUT
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- FLOWER
    db [0,                                                 (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- TORION_GROUP
    db [0,                                                 (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- TORION
    db [EDGE_GRAVITY .|. EDGE_SIDE_TURN,                     (2 .<<. 4) .|. 2,                 PTS_400 .|. 0] -- TOKOTOKO
    db [0,                                                 (2 .<<. 4) .|. 3,                 PTS_5000 .|. 9] -- HIYOIHOI
    db [0,                                                 SIZE_PLATFORM .|. (2 .<<. 4) .|. 2, PTS_100 .|. 0] -- GANCHAN_THROWN
    db [EDGE_SIDE_RESTART,                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- STAR
    db [0,                                                 SIZE_PLATFORM .|. (1 .<<. 4) .|. 1, PTS_100 .|. 0] -- DROP_HAZARD
    db [0,                                                 SIZE_PLATFORM .|. (1 .<<. 4) .|. 1, PTS_100 .|. 0] -- FALL_PLATFORM_IDLE
    db [0,                                                 SIZE_PLATFORM .|. (1 .<<. 4) .|. 1, PTS_100 .|. 0] -- FALL_PLATFORM
    db [0,                                                 SIZE_PLATFORM .|. (3 .<<. 4) .|. 1, PTS_100 .|. 0] -- PLATFORM3_DIAG_DOWN
    db [0,                                                 SIZE_PLATFORM .|. (3 .<<. 4) .|. 1, PTS_100 .|. 0] -- PLATFORM3_DIAG_UP
    db [0,                                                 SIZE_PLATFORM .|. (2 .<<. 4) .|. 1, PTS_100 .|. 0] -- PLATFORM2_VERTICAL
    db [0,                                                 SIZE_PLATFORM .|. (2 .<<. 4) .|. 1, PTS_100 .|. 0] -- PLATFORM2_HORIZONTAL
    db [EDGE_DOWN_RESTART,                                 (1 .<<. 4) .|. 2,                 PTS_800 .|. 2] -- BATADON
    db [EDGE_GRAVITY,                                      (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- BATADON_STOMPED
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- BATADON_KNOCKED
    db [0,                                                 (2 .<<. 4) .|. 2,                 PTS_800 .|. 0] -- GAO
    db [EDGE_GRAVITY,                                      (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- GAO_STOMPED
    db [0,                                                 (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- GAO_KNOCKED
    db [0,                                                 (2 .<<. 4) .|. 2,                 PTS_800 .|. 0] -- BUNBUN
    db [EDGE_GRAVITY,                                      (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- BUNBUN_STOMPED
    db [0,                                                 (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- BUNBUN_KNOCKED
    db [0,                                                 (1 .<<. 4) .|. 2,                 PTS_100 .|. 0] -- BUNBUN_ARROW
    db [0,                                                 (2 .<<. 4) .|. 2,                 PTS_100 .|. 0] -- BLAST
    db [EDGE_SIDE_TURN .|. EDGE_DOWN_RESTART,                SIZE_PLATFORM .|. (2 .<<. 4) .|. 2, PTS_100 .|. 0] -- GANCHAN
    db [EDGE_SIDE_TURN .|. EDGE_DOWN_TURN .|. EDGE_UP_TURN,    (2 .<<. 4) .|. 2,                 PTS_5000 .|. 63] -- TAMAO
    db [0,                                                 SIZE_PLATFORM .|. (1 .<<. 4) .|. 2, PTS_100 .|. 0] -- GIRA_LAUNCHER
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- GIRA_START
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_400 .|. 0] -- GIRA
    db [0,                                                 SIZE_PLATFORM .|. (1 .<<. 4) .|. 1, PTS_100 .|. 0] -- RIDE_PLATFORM_IDLE
    db [0,                                                 SIZE_PLATFORM .|. (1 .<<. 4) .|. 1, PTS_100 .|. 0] -- RIDE_PLATFORM_UP
    db [0,                                                 SIZE_PLATFORM .|. (1 .<<. 4) .|. 1, PTS_100 .|. 0] -- RIDE_PLATFORM_RIGHT
    db [0,                                                 (2 .<<. 4) .|. 2,                 PTS_100 .|. 0] -- EXPLOSION
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- ROKETON_SHOT_START
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- POMPON_POLLEN
    db [0,                                                 (2 .<<. 4) .|. 2,                 PTS_400 .|. 0] -- ROKETON
    db [0,                                                 (2 .<<. 4) .|. 2,                 PTS_400 .|. 0] -- CHICKEN
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- ORBITING_FIRE
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_400 .|. 0] -- PAKKUN_UPSIDE_DOWN
    db [EDGE_SIDE_TURN .|. EDGE_DOWN_RESTART .|. EDGE_UP_STOP, (2 .<<. 4) .|. 2,                 PTS_800 .|. 1] -- PIONPI
    db [EDGE_GRAVITY,                                      (2 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- PIONPI_STUNNED
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- SHOT_LEFT
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_800 .|. 9] -- CHIKAKO
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 0] -- DIAG_SHOT
    db [0,                                                 (4 .<<. 4) .|. 3,                 PTS_5000 .|. 0] -- TATANGA_ARRIVAL
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 50] -- TATANGA_SHOT_START
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 2] -- TATANGA_SHOT_UP
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 5] -- TATANGA_SHOT_LEVEL
    db [0,                                                 (1 .<<. 4) .|. 1,                 PTS_100 .|. 2] -- TATANGA_SHOT_DOWN
    db [0,                                                 (4 .<<. 4) .|. 3,                 PTS_5000 .|. 24] -- TATANGA
    db [EDGE_SIDE_TURN .|. EDGE_DOWN_TURN .|. EDGE_UP_TURN,    (3 .<<. 4) .|. 2,                 PTS_5000 .|. 19] -- BIOKINTON
    db [EDGE_SIDE_TURN .|. EDGE_DOWN_TURN .|. EDGE_UP_TURN,    (2 .<<. 4) .|. 2,                 PTS_100 .|. 0] -- BIOKINTON_BREAK

-- Script of each type.
objScriptTable :: Asm ()
objScriptTable = do
    label ObjScriptTable
    dw [ObjScript_Chibibo]              -- CHIBIBO
    dw [ObjScript_ChibiboFlat]          -- CHIBIBO_FLAT
    dw [ObjScript_Pakkun]               -- PAKKUN
    dw [ObjScript_GanchanSpawner]       -- GANCHAN_SPAWNER
    dw [ObjScript_Nokobon]              -- NOKOBON
    dw [ObjScript_NokobonBomb]          -- NOKOBON_BOMB
    dw [ObjScript_StompingFist]         -- STOMPING_FIST
    dw [ObjScript_LiftRiseIn]           -- LIFT_RISE_IN
    dw [ObjScript_KingTotomesu]         -- KING_TOTOMESU
    dw [ObjScript_PomponFlower]         -- POMPON_FLOWER
    dw [ObjScript_Platform3Vertical]    -- PLATFORM3_VERTICAL
    dw [ObjScript_Platform3Horizontal]  -- PLATFORM3_HORIZONTAL
    dw [ObjScript_TimedFaller2w]        -- TIMED_FALLER_2W
    dw [ObjScript_KnockedOff]           -- KNOCKED_OFF
    dw [ObjScript_Fly]                  -- FLY
    dw [ObjScript_FlyStomped]           -- FLY_STOMPED
    dw [ObjScript_Honen]                -- HONEN
    dw [ObjScript_ChibiboKnocked]       -- CHIBIBO_KNOCKED
    dw [ObjScript_NokobonKnocked]       -- NOKOBON_KNOCKED
    dw [ObjScript_LiftIdle]             -- LIFT_IDLE
    dw [ObjScript_LiftRising]           -- LIFT_RISING
    dw [ObjScript_FlyKnocked]           -- FLY_KNOCKED
    dw [ObjScript_Mekabon]              -- MEKABON
    dw [ObjScript_MekabonHead]          -- MEKABON_HEAD
    dw [ObjScript_MekabonHeadless]      -- MEKABON_HEADLESS
    dw [ObjScript_MekabonKnocked]       -- MEKABON_KNOCKED
    dw [ObjScript_Dragonzamasu]         -- DRAGONZAMASU
    dw [ObjScript_TotomesuFireStart]    -- TOTOMESU_FIRE_START
    dw [ObjScript_MekabonStomped]       -- MEKABON_STOMPED
    dw [ObjScript_Yurarin]              -- YURARIN
    dw [ObjScript_TotomesuFire]         -- TOTOMESU_FIRE
    dw [ObjScript_ShotLeftStart]        -- SHOT_LEFT_START
    dw [ObjScript_Gunion]               -- GUNION
    dw [ObjScript_GunionBurst]          -- GUNION_BURST
    dw [ObjScript_GunionHalf]           -- GUNION_HALF
    dw [ObjScript_AimedShot]            -- AIMED_SHOT
    dw [ObjScript_YurarinBoo]           -- YURARIN_BOO
    dw [ObjScript_Suu]                  -- SUU
    dw [ObjScript_Null]                 -- NULL
    dw [ObjScript_Vanish]               -- VANISH
    dw [ObjScript_MushroomOut]          -- MUSHROOM_OUT
    dw [ObjScript_Mushroom]             -- MUSHROOM
    dw [ObjScript_HeartOut]             -- HEART_OUT
    dw [ObjScript_Heart]                -- HEART
    dw [ObjScript_StarOut]              -- STAR_OUT
    dw [ObjScript_FlowerOut]            -- FLOWER_OUT
    dw [ObjScript_Flower]               -- FLOWER
    dw [ObjScript_TorionGroup]          -- TORION_GROUP
    dw [ObjScript_Torion]               -- TORION
    dw [ObjScript_Tokotoko]             -- TOKOTOKO
    dw [ObjScript_Hiyoihoi]             -- HIYOIHOI
    dw [ObjScript_GanchanThrown]        -- GANCHAN_THROWN
    dw [ObjScript_Star]                 -- STAR
    dw [ObjScript_DropHazard]           -- DROP_HAZARD
    dw [ObjScript_FallPlatformIdle]     -- FALL_PLATFORM_IDLE
    dw [ObjScript_FallPlatform]         -- FALL_PLATFORM
    dw [ObjScript_Platform3DiagDown]    -- PLATFORM3_DIAG_DOWN
    dw [ObjScript_Platform3DiagUp]      -- PLATFORM3_DIAG_UP
    dw [ObjScript_Platform2Vertical]    -- PLATFORM2_VERTICAL
    dw [ObjScript_Platform2Horizontal]  -- PLATFORM2_HORIZONTAL
    dw [ObjScript_Batadon]              -- BATADON
    dw [ObjScript_BatadonStomped]       -- BATADON_STOMPED
    dw [ObjScript_BatadonKnocked]       -- BATADON_KNOCKED
    dw [ObjScript_Gao]                  -- GAO
    dw [ObjScript_GaoStomped]           -- GAO_STOMPED
    dw [ObjScript_GaoKnocked]           -- GAO_KNOCKED
    dw [ObjScript_Bunbun]               -- BUNBUN
    dw [ObjScript_BunbunStomped]        -- BUNBUN_STOMPED
    dw [ObjScript_BunbunKnocked]        -- BUNBUN_KNOCKED
    dw [ObjScript_BunbunArrow]          -- BUNBUN_ARROW
    dw [ObjScript_Blast]                -- BLAST
    dw [ObjScript_Ganchan]              -- GANCHAN
    dw [ObjScript_Tamao]                -- TAMAO
    dw [ObjScript_GiraLauncher]         -- GIRA_LAUNCHER
    dw [ObjScript_GiraStart]            -- GIRA_START
    dw [ObjScript_Gira]                 -- GIRA
    dw [ObjScript_RidePlatformIdle]     -- RIDE_PLATFORM_IDLE
    dw [ObjScript_RidePlatformUp]       -- RIDE_PLATFORM_UP
    dw [ObjScript_RidePlatformRight]    -- RIDE_PLATFORM_RIGHT
    dw [ObjScript_Explosion]            -- EXPLOSION
    dw [ObjScript_RoketonShotStart]     -- ROKETON_SHOT_START
    dw [ObjScript_PomponPollen]         -- POMPON_POLLEN
    dw [ObjScript_Roketon]              -- ROKETON
    dw [ObjScript_Chicken]              -- CHICKEN
    dw [ObjScript_OrbitingFire]         -- ORBITING_FIRE
    dw [ObjScript_PakkunUpsideDown]     -- PAKKUN_UPSIDE_DOWN
    dw [ObjScript_Pionpi]               -- PIONPI
    dw [ObjScript_PionpiStunned]        -- PIONPI_STUNNED
    dw [ObjScript_ShotLeft]             -- SHOT_LEFT
    dw [ObjScript_Chikako]              -- CHIKAKO
    dw [ObjScript_DiagShot]             -- DIAG_SHOT
    dw [ObjScript_TatangaArrival]       -- TATANGA_ARRIVAL
    dw [ObjScript_TatangaShotStart]     -- TATANGA_SHOT_START
    dw [ObjScript_TatangaShotUp]        -- TATANGA_SHOT_UP
    dw [ObjScript_TatangaShotLevel]     -- TATANGA_SHOT_LEVEL
    dw [ObjScript_TatangaShotDown]      -- TATANGA_SHOT_DOWN
    dw [ObjScript_Tatanga]              -- TATANGA
    dw [ObjScript_Biokinton]            -- BIOKINTON
    dw [ObjScript_BiokintonBreak]       -- BIOKINTON_BREAK
