{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Objects.Data.Scripts where

import Game.Common

source :: Source
source = sourceFile "objects/data/scripts"
    [ section "Object Scripts" ROM0
        [ objScript_Chibibo
        , objScript_ChibiboFlat
        , objScript_Pakkun
        , objScript_GanchanSpawner
        , objScript_Nokobon
        , objScript_NokobonBomb
        , objScript_StompingFist
        , objScript_LiftRiseIn
        , objScript_KingTotomesu
        , objScript_PomponFlower
        , objScript_Platform3Vertical
        , objScript_Platform3Horizontal
        , objScript_TimedFaller2w
        , objScript_KnockedOff
        , objScript_Fly
        , objScript_FlyStomped
        , objScript_Honen
        , objScript_ChibiboKnocked
        , objScript_NokobonKnocked
        , objScript_LiftIdle
        , objScript_LiftRising
        , objScript_FlyKnocked
        , objScript_Mekabon
        , objScript_MekabonHead
        , objScript_MekabonHeadless
        , objScript_MekabonKnocked
        , objScript_Dragonzamasu
        , objScript_TotomesuFireStart
        , objScript_MekabonStomped
        , objScript_Yurarin
        , objScript_TotomesuFire
        , objScript_ShotLeftStart
        , objScript_Gunion
        , objScript_GunionBurst
        , objScript_GunionHalf
        , objScript_AimedShot
        , objScript_YurarinBoo
        , objScript_Suu
        , objScript_Null
        , objScript_Vanish
        , objScript_MushroomOut
        , objScript_Mushroom
        , objScript_HeartOut
        , objScript_Heart
        , objScript_StarOut
        , objScript_FlowerOut
        , objScript_Flower
        , objScript_TorionGroup
        , objScript_Torion
        , objScript_Tokotoko
        , objScript_Hiyoihoi
        , objScript_GanchanThrown
        , objScript_Star
        , objScript_DropHazard
        , objScript_FallPlatformIdle
        , objScript_FallPlatform
        , objScript_Platform3DiagDown
        , objScript_Platform3DiagUp
        , objScript_Platform2Vertical
        , objScript_Platform2Horizontal
        , objScript_Batadon
        , objScript_BatadonStomped
        , objScript_BatadonKnocked
        , objScript_Gao
        , objScript_GaoStomped
        , objScript_GaoKnocked
        , objScript_Bunbun
        , objScript_BunbunStomped
        , objScript_BunbunKnocked
        , objScript_BunbunArrow
        , objScript_Blast
        , objScript_Ganchan
        , objScript_Tamao
        , objScript_GiraLauncher
        , objScript_GiraStart
        , objScript_Gira
        , objScript_RidePlatformIdle
        , objScript_RidePlatformUp
        , objScript_RidePlatformRight
        , objScript_Explosion
        , objScript_RoketonShotStart
        , objScript_PomponPollen
        , objScript_Roketon
        , objScript_Chicken
        , objScript_OrbitingFire
        , objScript_PakkunUpsideDown
        , objScript_Pionpi
        , objScript_PionpiStunned
        , objScript_ShotLeft
        , objScript_Chikako
        , objScript_DiagShot
        , objScript_TatangaArrival
        , objScript_TatangaShotStart
        , objScript_TatangaShotUp
        , objScript_TatangaShotLevel
        , objScript_TatangaShotDown
        , objScript_Tatanga
        , objScript_Biokinton
        , objScript_BiokintonBreak
        ]
    ]

-- SECTION "Object Scripts"

-- What every object type does, frame by frame. RunScript (Game/Objects/ScriptVm.hs) reads these scripts; the commands SCR_* and
-- the direction bits DIR_* are described in Game/Include/Objects.hs.
--
-- A move is written `Y step << 4 | X step`, in pixels; SCR_REPEAT | n repeats the last move n times. The object starts facing
-- left and up (OBJ_DIR = 0). With SCR_SPEED n, a move is made every n + 1 frames.

-- Walks, falls, turns at walls but not at ledges.
objScript_Chibibo :: Asm ()
objScript_Chibibo = do
    label ObjScript_Chibibo
    db [SCR_FRAME, OBJF_CHIBIBO1]
    db [SCR_SPEED, 0x02]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_CHIBIBO2]
    db [SCR_REPEAT .|. 3]
    db [SCR_RESTART]

-- Stomped Chibibo: still for 46 frames, then gone.
objScript_ChibiboFlat :: Asm ()
objScript_ChibiboFlat = do
    label ObjScript_ChibiboFlat
    db [SCR_FRAME, OBJF_CHIBIBO_FLAT]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_FREE]

-- Comes 16 pixels out of its pipe and goes back; stays in while the player is close.
objScript_Pakkun :: Asm ()
objScript_Pakkun = do
    label ObjScript_Pakkun
    db [SCR_DIR, DIR_SET_DOWN]
    db [SCR_FRAME, OBJF_PAKKUN1]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_WAIT_PLAYER, WAIT_PLAYER_AWAY]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PAKKUN2]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PAKKUN1]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PAKKUN2]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PAKKUN1]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PAKKUN2]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PAKKUN1]
    db [SCR_REPEAT .|. 15]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Invisible and still: drops a GANCHAN every 228 frames.
objScript_GanchanSpawner :: Asm ()
objScript_GanchanSpawner = do
    label ObjScript_GanchanSpawner
    db [SCR_FRAME, OBJF_INVISIBLE]
    db [SCR_SPEED, 0x02]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_SPAWN, OBJT_GANCHAN]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Walks like CHIBIBO but also turns at ledges.
objScript_Nokobon :: Asm ()
objScript_Nokobon = do
    label ObjScript_Nokobon
    db [SCR_SPEED, 0x02]
    db [SCR_FRAME, OBJF_NOKOBON1]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_NOKOBON2]
    db [SCR_REPEAT .|. 3]
    db [SCR_RESTART]

-- Stomped Nokobon: lies 31 frames, blinks 32 more, then becomes BLAST.
objScript_NokobonBomb :: Asm ()
objScript_NokobonBomb = do
    label ObjScript_NokobonBomb
    db [SCR_FRAME, OBJF_NOKOBON_BOMB1]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_NOKOBON_BOMB2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_NOKOBON_BOMB1]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_NOKOBON_BOMB2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_NOKOBON_BOMB1]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_NOKOBON_BOMB2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_NOKOBON_BOMB1]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_NOKOBON_BOMB2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_NOKOBON_BOMB1]
    db [SCR_REPEAT .|. 4]
    db [SCR_BECOME, OBJT_BLAST]

-- Goes 16 pixels down and back up, rests, again; nothing destroys it.
objScript_StompingFist :: Asm ()
objScript_StompingFist = do
    label ObjScript_StompingFist
    db [SCR_FRAME, OBJF_STOMPING_FIST]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [SCR_SPEED, 0x01]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_DIR, DIR_SET_DOWN]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 8]
    db [SCR_RESTART]

-- 1-tile platform that rises 3 pixels, then becomes LIFT_IDLE.
objScript_LiftRiseIn :: Asm ()
objScript_LiftRiseIn = do
    label ObjScript_LiftRiseIn
    db [SCR_FRAME, OBJF_LIFT]
    db [SCR_SPEED, 0x01]
    db [SCR_DIR, DIR_SET_DOWN]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 2]
    db [SCR_BECOME, OBJT_LIFT_IDLE]

-- Boss of 1-3: bobs 20 pixels and spits TOTOMESU_FIRE; 5 shots.
objScript_KingTotomesu :: Asm ()
objScript_KingTotomesu = do
    label ObjScript_KingTotomesu
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT]
    db [SCR_SPEED, 0x01]
    db [SCR_FRAME, OBJF_KING_TOTOMESU1]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_KING_TOTOMESU2]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_NOISE, NOISE_ENEMY_FIRE]
    db [SCR_SPAWN, OBJT_TOTOMESU_FIRE_START]
    db [SCR_REPEAT .|. 8]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 4]
    db [SCR_NOISE, NOISE_ENEMY_FIRE]
    db [SCR_SPAWN, OBJT_TOTOMESU_FIRE_START]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 4]
    db [SCR_RESTART]

-- Walks, turns at ledges, stops every 154 frames to throw POMPON_POLLEN; 2 shots.
objScript_PomponFlower :: Asm ()
objScript_PomponFlower = do
    label ObjScript_PomponFlower
    db [SCR_SPEED, 0x03]
    db [SCR_FRAME, OBJF_POMPON_FLOWER1]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_POMPON_FLOWER2]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_POMPON_FLOWER1]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_POMPON_FLOWER2]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_POMPON_FLOWER1]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_POMPON_FLOWER2]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_POMPON_FLOWER1]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_POMPON_FLOWER2]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_POMPON_FLOWER1]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_POMPON_FLOWER2]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_POMPON_FLOWER1]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_POMPON_FLOWER2]
    db [SCR_NOISE, NOISE_ENEMY_FIRE]
    db [SCR_SPAWN, OBJT_POMPON_POLLEN]
    db [SCR_REPEAT .|. 8]
    db [SCR_RESTART]

-- 3-tile platform: 60 pixels down, 60 up.
objScript_Platform3Vertical :: Asm ()
objScript_Platform3Vertical = do
    label ObjScript_Platform3Vertical
    db [SCR_FRAME, OBJF_PLATFORM3]
    db [SCR_SPEED, 0x01]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 14]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_DIR, DIR_SET_DOWN]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- 3-tile platform: 53 pixels left, 53 right.
objScript_Platform3Horizontal :: Asm ()
objScript_Platform3Horizontal = do
    label ObjScript_Platform3Horizontal
    db [SCR_FRAME, OBJF_PLATFORM3]
    db [SCR_SPEED, 0x01]
    db [SCR_DIR, DIR_SET_RIGHT]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 14]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 8]
    db [SCR_DIR, DIR_SET_RIGHT .|. DIR_RIGHT]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 8]
    db [SCR_RESTART]

-- 2-tile platform: falls 176 frames after it appears, hurts from the side.
objScript_TimedFaller2w :: Asm ()
objScript_TimedFaller2w = do
    label ObjScript_TimedFaller2w
    db [SCR_FRAME, OBJF_TIMED_FALLER_2W]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [SCR_SPEED, 0x0F]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 10]
    db [SCR_SPEED, 0x00]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Common end of a defeated object: hops away from the player and falls off the screen.
objScript_KnockedOff :: Asm ()
objScript_KnockedOff = do
    label ObjScript_KnockedOff
    db [SCR_DIR, DIR_FACE_PLAYER_X .|. DIR_SET_DOWN .|. DIR_FLIP_RIGHT]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 5]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(0 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 5]
    db [(2 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Hops towards the player; 2 shots.
objScript_Fly :: Asm ()
objScript_Fly = do
    label ObjScript_Fly
    db [SCR_FRAME, OBJF_WORLD_HOPPER1]
    db [SCR_DIR, DIR_FACE_PLAYER_X .|. DIR_SET_DOWN]
    db [SCR_SPEED, 0x02]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_WORLD_HOPPER2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_WORLD_HOPPER1]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_WORLD_HOPPER2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_WORLD_HOPPER1]
    db [SCR_DIR, DIR_FACE_PLAYER_X .|. DIR_SET_DOWN]
    db [(4 .<<. 4) .|. 2]
    db [(4 .<<. 4) .|. 2]
    db [(2 .<<. 4) .|. 2]
    db [(2 .<<. 4) .|. 2]
    db [SCR_FRAME, OBJF_WORLD_HOPPER2]
    db [(1 .<<. 4) .|. 2]
    db [(1 .<<. 4) .|. 2]
    db [(1 .<<. 4) .|. 2]
    db [(0 .<<. 4) .|. 2]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [SCR_FRAME, OBJF_WORLD_HOPPER1]
    db [(0 .<<. 4) .|. 2]
    db [(1 .<<. 4) .|. 2]
    db [(1 .<<. 4) .|. 2]
    db [(1 .<<. 4) .|. 2]
    db [SCR_FRAME, OBJF_WORLD_HOPPER2]
    db [(2 .<<. 4) .|. 2]
    db [(2 .<<. 4) .|. 2]
    db [(4 .<<. 4) .|. 2]
    db [(4 .<<. 4) .|. 2]
    db [SCR_FRAME, OBJF_WORLD_HOPPER1]
    db [(4 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- 46 frames on the ground, then FLY_KNOCKED.
objScript_FlyStomped :: Asm ()
objScript_FlyStomped = do
    label ObjScript_FlyStomped
    db [SCR_FRAME, OBJF_WORLD_HOPPER_STOMPED]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_FLY_KNOCKED]

-- Leaps 114 pixels straight up out of the water and falls back.
objScript_Honen :: Asm ()
objScript_Honen = do
    label ObjScript_Honen
    db [SCR_FRAME, OBJF_HONEN1]
    db [SCR_DIR, DIR_SET_DOWN]
    db [(2 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 14]
    db [SCR_FRAME, OBJF_HONEN2]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_HONEN1]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_HONEN2]
    db [SCR_REPEAT .|. 8]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 7]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 3]
    db [SCR_FRAME, OBJF_HONEN1]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 3]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 7]
    db [(2 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 7]
    db [SCR_FRAME, OBJF_HONEN2]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_HONEN1]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_HONEN2]
    db [SCR_REPEAT .|. 15]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Upside-down picture, then KNOCKED_OFF at once.
objScript_ChibiboKnocked :: Asm ()
objScript_ChibiboKnocked = do
    label ObjScript_ChibiboKnocked
    db [SCR_FRAME, OBJF_CHIBIBO_KNOCKED]
    db [SCR_BECOME, OBJT_KNOCKED_OFF]

-- Upside-down picture, then KNOCKED_OFF at once.
objScript_NokobonKnocked :: Asm ()
objScript_NokobonKnocked = do
    label ObjScript_NokobonKnocked
    db [SCR_FRAME, OBJF_NOKOBON_KNOCKED]
    db [SCR_BECOME, OBJT_KNOCKED_OFF]

-- 1-tile platform, still until the player stands on it, then LIFT_RISING.
objScript_LiftIdle :: Asm ()
objScript_LiftIdle = do
    label ObjScript_LiftIdle
    db [SCR_FRAME, OBJF_LIFT]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Rises 68 pixels, 1 every 2 frames, waits 256 frames, then disappears.
objScript_LiftRising :: Asm ()
objScript_LiftRising = do
    label ObjScript_LiftRising
    db [SCR_FRAME, OBJF_LIFT]
    db [SCR_DIR, DIR_SET_DOWN]
    db [SCR_SPEED, 0x01]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 14]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 8]
    db [SCR_SPEED, 0x0F]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_FREE]

-- Upside-down picture, then KNOCKED_OFF; also for PIONPI.
objScript_FlyKnocked :: Asm ()
objScript_FlyKnocked = do
    label ObjScript_FlyKnocked
    db [SCR_NOISE, NOISE_BLINK]
    db [SCR_FRAME, OBJF_FLY_KNOCKED]
    db [SCR_BECOME, OBJT_KNOCKED_OFF]

-- Walks, turns at ledges; every 162 frames throws its head (MEKABON_HEADLESS).
objScript_Mekabon :: Asm ()
objScript_Mekabon = do
    label ObjScript_Mekabon
    db [SCR_SPEED, 0x02]
    db [SCR_DIR, DIR_FACE_PLAYER_X]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 9]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_REPEAT .|. 9]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 9]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_REPEAT .|. 9]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 9]
    db [SCR_SPAWN, OBJT_MEKABON_HEAD]
    db [SCR_BECOME, OBJT_MEKABON_HEADLESS]

-- Flies out towards the player in a loop and comes back, 122 frames.
objScript_MekabonHead :: Asm ()
objScript_MekabonHead = do
    label ObjScript_MekabonHead
    db [SCR_FRAME, OBJF_MEKABON_HEAD]
    db [(7 .<<. 4) .|. 0]
    db [SCR_DIR, DIR_SET_DOWN]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 14]
    db [SCR_REPEAT .|. 8]
    db [SCR_DIR, DIR_FACE_PLAYER_X]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 14]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 14]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 14]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 7]
    db [SCR_DIR, DIR_FLIP_RIGHT]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 14]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 14]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_FREE]

-- Stands for 121 frames, then MEKABON again.
objScript_MekabonHeadless :: Asm ()
objScript_MekabonHeadless = do
    label ObjScript_MekabonHeadless
    db [SCR_FRAME, OBJF_MEKABON_HEADLESS]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_MEKABON]

-- Upside-down picture, then KNOCKED_OFF; also for SUU.
objScript_MekabonKnocked :: Asm ()
objScript_MekabonKnocked = do
    label ObjScript_MekabonKnocked
    db [SCR_NOISE, NOISE_BLINK]
    db [SCR_FRAME, OBJF_MEKABON_KNOCKED]
    db [SCR_BECOME, OBJT_KNOCKED_OFF]

-- Boss of 2-3: swims up and down and fires SHOT_LEFT; 20 shots.
objScript_Dragonzamasu :: Asm ()
objScript_Dragonzamasu = do
    label ObjScript_Dragonzamasu
    db [SCR_FRAME, OBJF_DRAGONZAMASU2]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_DRAGONZAMASU1]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 8]
    db [SCR_NOISE, NOISE_ENEMY_FIRE]
    db [SCR_SPAWN, OBJT_SHOT_LEFT_START]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Places the fire at the mouth of the boss, then TOTOMESU_FIRE.
objScript_TotomesuFireStart :: Asm ()
objScript_TotomesuFireStart = do
    label ObjScript_TotomesuFireStart
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT]
    db [SCR_FRAME, OBJF_INVISIBLE]
    db [(3 .<<. 4) .|. 7]
    db [(4 .<<. 4) .|. 4]
    db [SCR_BECOME, OBJT_TOTOMESU_FIRE]

-- 92 frames on the ground, then MEKABON_KNOCKED; also for SUU.
objScript_MekabonStomped :: Asm ()
objScript_MekabonStomped = do
    label ObjScript_MekabonStomped
    db [SCR_SPEED, 0x01]
    db [SCR_FRAME, OBJF_MEKABON_STOMPED]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_MEKABON_KNOCKED]

-- Swims left, drifting towards the height of the player; 2 shots.
objScript_Yurarin :: Asm ()
objScript_Yurarin = do
    label ObjScript_Yurarin
    db [SCR_FRAME, OBJF_WORLD_SHOOTER1]
    db [SCR_DIR, DIR_FACE_PLAYER_Y .|. DIR_SET_RIGHT]
    db [SCR_SPEED, 0x02]
    db [(1 .<<. 4) .|. 2]
    db [SCR_REPEAT .|. 7]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER2]
    db [SCR_REPEAT .|. 8]
    db [SCR_RESTART]

-- Flies left 1 pixel per frame.
objScript_TotomesuFire :: Asm ()
objScript_TotomesuFire = do
    label ObjScript_TotomesuFire
    db [SCR_FRAME, OBJF_TOTOMESU_FIRE1]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 7]
    db [SCR_FRAME, OBJF_TOTOMESU_FIRE2]
    db [SCR_REPEAT .|. 8]
    db [SCR_RESTART]

-- Places the shot at the mouth of DRAGONZAMASU, then SHOT_LEFT.
objScript_ShotLeftStart :: Asm ()
objScript_ShotLeftStart = do
    label ObjScript_ShotLeftStart
    db [SCR_FRAME, OBJF_INVISIBLE]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT]
    db [(7 .<<. 4) .|. 0]
    db [(7 .<<. 4) .|. 0]
    db [(4 .<<. 4) .|. 0]
    db [SCR_BECOME, OBJT_SHOT_LEFT]

-- Bobs 8 pixels; 3 shots, then GUNION_BURST.
objScript_Gunion :: Asm ()
objScript_Gunion = do
    label ObjScript_Gunion
    db [SCR_FRAME, OBJF_WORLD_HOPPER1]
    db [SCR_DIR, DIR_FLIP_DOWN]
    db [SCR_SPEED, 0x02]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 3]
    db [SCR_FRAME, OBJF_WORLD_HOPPER2]
    db [SCR_REPEAT .|. 4]
    db [SCR_RESTART]

-- Puff that releases two GUNION_HALF.
objScript_GunionBurst :: Asm ()
objScript_GunionBurst = do
    label ObjScript_GunionBurst
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(4 .<<. 4) .|. 0]
    db [SCR_SPAWN, OBJT_GUNION_HALF]
    db [SCR_DIR, DIR_SET_DOWN]
    db [(5 .<<. 4) .|. 0]
    db [(5 .<<. 4) .|. 0]
    db [(6 .<<. 4) .|. 0]
    db [SCR_SPAWN, OBJT_GUNION_HALF]
    db [SCR_FRAME, OBJF_PUFF1]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PUFF2]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_INVISIBLE]
    db [SCR_BECOME, OBJT_FREE]

-- Flies left 1 pixel every 2 frames.
objScript_GunionHalf :: Asm ()
objScript_GunionHalf = do
    label ObjScript_GunionHalf
    db [SCR_FRAME, OBJF_SHOT]
    db [SCR_SPEED, 0x01]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 3]
    db [SCR_FRAME, OBJF_SHOT_TURNED]
    db [SCR_REPEAT .|. 4]
    db [SCR_RESTART]

-- Flies diagonally towards where the player was when it was fired.
objScript_AimedShot :: Asm ()
objScript_AimedShot = do
    label ObjScript_AimedShot
    db [SCR_FRAME, OBJF_SHOT]
    db [SCR_DIR, DIR_FACE_PLAYER_Y .|. DIR_FACE_PLAYER_X]
    db [SCR_SPEED, 0x01]
    db [(1 .<<. 4) .|. 2]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_FREE]

-- Leaps like HONEN and fires AIMED_SHOT at the top; 2 shots.
objScript_YurarinBoo :: Asm ()
objScript_YurarinBoo = do
    label ObjScript_YurarinBoo
    db [SCR_FRAME, OBJF_WORLD_SHOOTER1]
    db [SCR_DIR, DIR_FACE_PLAYER_X .|. DIR_SET_DOWN]
    db [(2 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 14]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER2]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER1]
    db [SCR_DIR, DIR_FACE_PLAYER_X .|. DIR_SET_DOWN]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER2]
    db [SCR_REPEAT .|. 8]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 7]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 3]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER1]
    db [SCR_DIR, DIR_FACE_PLAYER_X .|. DIR_SET_DOWN .|. DIR_DOWN]
    db [SCR_NOISE, NOISE_ENEMY_FIRE]
    db [SCR_SPAWN, OBJT_AIMED_SHOT]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 3]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 7]
    db [(2 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 7]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER2]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER1]
    db [SCR_DIR, DIR_FACE_PLAYER_X]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER2]
    db [SCR_REPEAT .|. 15]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Waits until the player is below, drops to the ground, climbs back; 2 shots.
objScript_Suu :: Asm ()
objScript_Suu = do
    label ObjScript_Suu
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_SPEED, 0x00]
    db [SCR_WAIT_PLAYER, WAIT_PLAYER_NEAR]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_DIR, DIR_SET_DOWN]
    db [SCR_SPEED, 0x01]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_REPEAT .|. 8]
    db [SCR_RESTART]

-- Frees its slot at once; nothing creates it.
objScript_Null :: Asm ()
objScript_Null = do
    label ObjScript_Null
    db [SCR_BECOME, OBJT_FREE]

-- Puff for 32 frames, then gone; what SCR_ALL_VANISH turns every object into.
objScript_Vanish :: Asm ()
objScript_Vanish = do
    label ObjScript_Vanish
    db [SCR_FRAME, OBJF_PUFF1]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 7]
    db [SCR_FRAME, OBJF_PUFF2]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_PUFF1]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_PUFF2]
    db [SCR_REPEAT .|. 8]
    db [SCR_BECOME, OBJT_FREE]

-- Hops out of its block for 50 frames, then MUSHROOM.
objScript_MushroomOut :: Asm ()
objScript_MushroomOut = do
    label ObjScript_MushroomOut
    db [SCR_SPEED, 0x01]
    db [SCR_FRAME, OBJF_MUSHROOM]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT .|. DIR_RIGHT]
    db [(7 .<<. 4) .|. 0]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 5]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(0 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 5]
    db [SCR_BECOME, OBJT_MUSHROOM]

-- Walks, falls, turns at walls; makes the player big. A bump from below makes it hop.
objScript_Mushroom :: Asm ()
objScript_Mushroom = do
    label ObjScript_Mushroom
    db [SCR_FRAME, OBJF_MUSHROOM]
    db [SCR_SPEED, 0x01]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Hops out of its block for 50 frames, then HEART.
objScript_HeartOut :: Asm ()
objScript_HeartOut = do
    label ObjScript_HeartOut
    db [SCR_SPEED, 0x01]
    db [SCR_FRAME, OBJF_HEART]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT .|. DIR_RIGHT]
    db [(7 .<<. 4) .|. 0]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 5]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(0 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 5]
    db [SCR_BECOME, OBJT_HEART]

-- Walks like the mushroom; one more life.
objScript_Heart :: Asm ()
objScript_Heart = do
    label ObjScript_Heart
    db [SCR_FRAME, OBJF_HEART]
    db [SCR_SPEED, 0x01]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Leaves its block in 4 frames, then STAR.
objScript_StarOut :: Asm ()
objScript_StarOut = do
    label ObjScript_StarOut
    db [SCR_SPEED, 0x01]
    db [SCR_FRAME, OBJF_STAR]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT .|. DIR_RIGHT]
    db [(4 .<<. 4) .|. 0]
    db [(4 .<<. 4) .|. 0]
    db [SCR_BECOME, OBJT_STAR]

-- Rises out of its block in 21 frames, then FLOWER.
objScript_FlowerOut :: Asm ()
objScript_FlowerOut = do
    label ObjScript_FlowerOut
    db [SCR_SPEED, 0x02]
    db [SCR_DIR, DIR_SET_DOWN]
    db [SCR_FRAME, OBJF_FLOWER1]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 3]
    db [SCR_FRAME, OBJF_FLOWER2]
    db [SCR_REPEAT .|. 3]
    db [SCR_BECOME, OBJT_FLOWER]

-- Still; gives the fire power to the big player, makes the small one big.
objScript_Flower :: Asm ()
objScript_Flower = do
    label ObjScript_Flower
    db [SCR_FRAME, OBJF_FLOWER1]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_FLOWER2]
    db [SCR_REPEAT .|. 8]
    db [SCR_RESTART]

-- Swims right, releases two TORION, then becomes one itself.
objScript_TorionGroup :: Asm ()
objScript_TorionGroup = do
    label ObjScript_TorionGroup
    db [SCR_FRAME, OBJF_WORLD_HOPPER_STOMPED]
    db [SCR_DIR, DIR_FACE_PLAYER_Y .|. DIR_SET_RIGHT .|. DIR_RIGHT]
    db [SCR_SPEED, 0x01]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 15]
    db [(4 .<<. 4) .|. 1]
    db [SCR_SPAWN, OBJT_TORION]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 15]
    db [(4 .<<. 4) .|. 1]
    db [SCR_SPAWN, OBJT_TORION]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 15]
    db [(4 .<<. 4) .|. 1]
    db [SCR_BECOME, OBJT_TORION]

-- Swims left, turns towards the height of the player and comes back faster to the right.
objScript_Torion :: Asm ()
objScript_Torion = do
    label ObjScript_Torion
    db [SCR_DIR, DIR_SET_RIGHT]
    db [SCR_FRAME, OBJF_WORLD_HOPPER_STOMPED]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 14]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER_STOMPED]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_HOPPER_STOMPED]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER_STOMPED]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_HOPPER_STOMPED]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER_STOMPED]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_HOPPER_STOMPED]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER_STOMPED]
    db [SCR_REPEAT .|. 8]
    db [SCR_DIR, DIR_FACE_PLAYER_Y]
    db [SCR_FRAME, OBJF_WORLD_HOPPER_STOMPED]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_DIR, DIR_SET_RIGHT .|. DIR_RIGHT]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER_STOMPED]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_HOPPER_STOMPED]
    db [(0 .<<. 4) .|. 2]
    db [SCR_REPEAT .|. 14]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER_STOMPED]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_HOPPER_STOMPED]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER_STOMPED]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_HOPPER_STOMPED]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER_STOMPED]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_HOPPER_STOMPED]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER_STOMPED]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_FREE]

-- Runs 6 pixels every 5 frames, falls, turns at walls.
objScript_Tokotoko :: Asm ()
objScript_Tokotoko = do
    label ObjScript_Tokotoko
    db [SCR_SPEED, 0x04]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER1]
    db [(0 .<<. 4) .|. 6]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER2]
    db [(0 .<<. 4) .|. 6]
    db [SCR_RESTART]

-- Boss of 3-3: steps 12 pixels aside and back, throws a rock every 116 frames; 10 shots.
objScript_Hiyoihoi :: Asm ()
objScript_Hiyoihoi = do
    label ObjScript_Hiyoihoi
    db [SCR_FRAME, OBJF_HIYOIHOI1]
    db [SCR_SPEED, 0x01]
    db [SCR_SPAWN, OBJT_GANCHAN_THROWN]
    db [SCR_DIR, DIR_FLIP_RIGHT]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 7]
    db [SCR_FRAME, OBJF_HIYOIHOI2]
    db [(0 .<<. 4) .|. 7]
    db [(0 .<<. 4) .|. 5]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_DIR, DIR_FACE_PLAYER_X]
    db [SCR_FRAME, OBJF_HIYOIHOI1]
    db [(0 .<<. 4) .|. 7]
    db [(0 .<<. 4) .|. 5]
    db [SCR_RESTART]

-- Places the rock in the hands of HIYOIHOI, then GANCHAN.
objScript_GanchanThrown :: Asm ()
objScript_GanchanThrown = do
    label ObjScript_GanchanThrown
    db [SCR_FRAME, OBJF_INVISIBLE]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT]
    db [(7 .<<. 4) .|. 2]
    db [(7 .<<. 4) .|. 2]
    db [(4 .<<. 4) .|. 2]
    db [SCR_BECOME, OBJT_GANCHAN]

-- Bounces away; the player is invincible for STAR_STEPS.
objScript_Star :: Asm ()
objScript_Star = do
    label ObjScript_Star
    db [SCR_FRAME, OBJF_STAR]
    db [SCR_SPEED, 0x02]
    db [SCR_DIR, DIR_SET_DOWN]
    db [(3 .<<. 4) .|. 1]
    db [(2 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 4]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 4]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 4]
    db [(2 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 4]
    db [(3 .<<. 4) .|. 1]
    db [(3 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Waits until the player is below, then falls; hurts.
objScript_DropHazard :: Asm ()
objScript_DropHazard = do
    label ObjScript_DropHazard
    db [SCR_FRAME, OBJF_DROP_HAZARD]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [SCR_SPEED, 0x01]
    db [SCR_WAIT_PLAYER, WAIT_PLAYER_NEAR]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- 1-tile platform, still until the player stands on it, then FALL_PLATFORM.
objScript_FallPlatformIdle :: Asm ()
objScript_FallPlatformIdle = do
    label ObjScript_FallPlatformIdle
    db [SCR_FRAME, OBJF_FALL_PLATFORM]
    db [SCR_STAY]
    db [SCR_RESTART]

-- Waits 8 frames, then falls 1 pixel per frame.
objScript_FallPlatform :: Asm ()
objScript_FallPlatform = do
    label ObjScript_FallPlatform
    db [SCR_FRAME, OBJF_FALL_PLATFORM]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 7]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- 3-tile platform: 38 pixels down-left and back.
objScript_Platform3DiagDown :: Asm ()
objScript_Platform3DiagDown = do
    label ObjScript_Platform3DiagDown
    db [SCR_FRAME, OBJF_PLATFORM3]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT .|. DIR_DOWN]
    db [SCR_SPEED, 0x02]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 14]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 8]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT .|. DIR_RIGHT]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 14]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 8]
    db [SCR_RESTART]

-- 3-tile platform: 38 pixels up-left and back.
objScript_Platform3DiagUp :: Asm ()
objScript_Platform3DiagUp = do
    label ObjScript_Platform3DiagUp
    db [SCR_FRAME, OBJF_PLATFORM3]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT]
    db [SCR_SPEED, 0x02]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 14]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 8]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT .|. DIR_DOWN .|. DIR_RIGHT]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 14]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 8]
    db [SCR_RESTART]

-- 2-tile platform: 60 pixels down, 60 up.
objScript_Platform2Vertical :: Asm ()
objScript_Platform2Vertical = do
    label ObjScript_Platform2Vertical
    db [SCR_FRAME, OBJF_PLATFORM2]
    db [SCR_SPEED, 0x01]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 14]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_DIR, DIR_SET_DOWN]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- 2-tile platform: 53 pixels left, 53 right.
objScript_Platform2Horizontal :: Asm ()
objScript_Platform2Horizontal = do
    label ObjScript_Platform2Horizontal
    db [SCR_FRAME, OBJF_PLATFORM2]
    db [SCR_SPEED, 0x01]
    db [SCR_DIR, DIR_SET_RIGHT]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 14]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 8]
    db [SCR_DIR, DIR_SET_RIGHT .|. DIR_RIGHT]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 8]
    db [SCR_RESTART]

-- Hops towards the player, higher than FLY; 3 shots.
objScript_Batadon :: Asm ()
objScript_Batadon = do
    label ObjScript_Batadon
    db [SCR_FRAME, OBJF_BATADON1]
    db [SCR_SPEED, 0x01]
    db [SCR_DIR, DIR_FACE_PLAYER_X .|. DIR_SET_DOWN]
    db [(3 .<<. 4) .|. 1]
    db [(2 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_BATADON2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BATADON3]
    db [SCR_REPEAT .|. 2]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 1]
    db [SCR_FRAME, OBJF_BATADON2]
    db [SCR_REPEAT .|. 4]
    db [(1 .<<. 4) .|. 1]
    db [SCR_FRAME, OBJF_BATADON1]
    db [SCR_STAY]
    db [(1 .<<. 4) .|. 1]
    db [SCR_STAY]
    db [(1 .<<. 4) .|. 1]
    db [SCR_FRAME, OBJF_BATADON2]
    db [SCR_STAY]
    db [(0 .<<. 4) .|. 1]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(0 .<<. 4) .|. 1]
    db [SCR_STAY]
    db [SCR_FRAME, OBJF_BATADON3]
    db [(1 .<<. 4) .|. 1]
    db [SCR_STAY]
    db [(1 .<<. 4) .|. 1]
    db [SCR_STAY]
    db [SCR_FRAME, OBJF_BATADON2]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 3]
    db [SCR_FRAME, OBJF_BATADON1]
    db [SCR_REPEAT .|. 3]
    db [(2 .<<. 4) .|. 1]
    db [SCR_FRAME, OBJF_BATADON2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BATADON3]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BATADON2]
    db [(3 .<<. 4) .|. 1]
    db [(4 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- 46 frames on the ground, then BATADON_KNOCKED.
objScript_BatadonStomped :: Asm ()
objScript_BatadonStomped = do
    label ObjScript_BatadonStomped
    db [SCR_FRAME, OBJF_BATADON_STOMPED]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_BATADON_KNOCKED]

-- Upside-down picture, then KNOCKED_OFF.
objScript_BatadonKnocked :: Asm ()
objScript_BatadonKnocked = do
    label ObjScript_BatadonKnocked
    db [SCR_NOISE, NOISE_BLINK]
    db [SCR_FRAME, OBJF_BATADON_KNOCKED]
    db [SCR_BECOME, OBJT_KNOCKED_OFF]

-- Sits and fires AIMED_SHOT every 137 frames.
objScript_Gao :: Asm ()
objScript_Gao = do
    label ObjScript_Gao
    db [SCR_FRAME, OBJF_WORLD_SHOOTER1]
    db [SCR_DIR, DIR_FACE_PLAYER_X]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_DIR, DIR_FACE_PLAYER_X]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_WORLD_SHOOTER2]
    db [SCR_NOISE, NOISE_ENEMY_FIRE]
    db [SCR_SPAWN, OBJT_AIMED_SHOT]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- 46 frames on the ground, then GAO_KNOCKED; also for TOKOTOKO.
objScript_GaoStomped :: Asm ()
objScript_GaoStomped = do
    label ObjScript_GaoStomped
    db [SCR_FRAME, OBJF_WORLD_SHOOTER_STOMPED]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_GAO_KNOCKED]

-- Upside-down picture, then KNOCKED_OFF; also for TOKOTOKO.
objScript_GaoKnocked :: Asm ()
objScript_GaoKnocked = do
    label ObjScript_GaoKnocked
    db [SCR_NOISE, NOISE_BLINK]
    db [SCR_FRAME, OBJF_GAO_KNOCKED]
    db [SCR_BECOME, OBJT_KNOCKED_OFF]

-- Flies left 41 pixels, hovers and drops BUNBUN_ARROW, again.
objScript_Bunbun :: Asm ()
objScript_Bunbun = do
    label ObjScript_Bunbun
    db [SCR_FRAME, OBJF_BUNBUN]
    db [SCR_DIR, DIR_SET_RIGHT]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_FLYER]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_BUNBUN]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_FLYER]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_BUNBUN]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_FLYER]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_BUNBUN]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_FLYER]
    db [SCR_SPAWN, OBJT_BUNBUN_ARROW]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_BUNBUN]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_WORLD_FLYER]
    db [SCR_RESTART]

-- 46 frames on the ground, then BUNBUN_KNOCKED.
objScript_BunbunStomped :: Asm ()
objScript_BunbunStomped = do
    label ObjScript_BunbunStomped
    db [SCR_FRAME, OBJF_BUNBUN_STOMPED]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_BUNBUN_KNOCKED]

-- Upside-down picture, then KNOCKED_OFF.
objScript_BunbunKnocked :: Asm ()
objScript_BunbunKnocked = do
    label ObjScript_BunbunKnocked
    db [SCR_NOISE, NOISE_BLINK]
    db [SCR_FRAME, OBJF_BUNBUN_KNOCKED]
    db [SCR_BECOME, OBJT_KNOCKED_OFF]

-- Falls 1 pixel per frame.
objScript_BunbunArrow :: Asm ()
objScript_BunbunArrow = do
    label ObjScript_BunbunArrow
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [SCR_FRAME, OBJF_BUNBUN_ARROW]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Explosion of the NOKOBON_BOMB: hurts for 43 frames, then gone.
objScript_Blast :: Asm ()
objScript_Blast = do
    label ObjScript_Blast
    db [SCR_DIR, DIR_SET_RIGHT]
    db [(0 .<<. 4) .|. 4]
    db [SCR_NOISE, NOISE_EXPLODE]
    db [SCR_FRAME, OBJF_BLAST1]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BLAST2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BLAST1]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BLAST2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BLAST1]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BLAST2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BLAST1]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BLAST2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BLAST1]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BLAST2]
    db [SCR_REPEAT .|. 4]
    db [SCR_BECOME, OBJT_FREE]

-- Rock that bounces to the left; the player can stand on it.
objScript_Ganchan :: Asm ()
objScript_Ganchan = do
    label ObjScript_Ganchan
    db [SCR_FRAME, OBJF_WORLD_FLYER]
    db [SCR_DIR, DIR_SET_DOWN]
    db [SCR_SPEED, 0x02]
    db [(4 .<<. 4) .|. 2]
    db [(4 .<<. 4) .|. 2]
    db [(2 .<<. 4) .|. 2]
    db [(2 .<<. 4) .|. 2]
    db [SCR_FRAME, OBJF_GANCHAN]
    db [(1 .<<. 4) .|. 2]
    db [(1 .<<. 4) .|. 2]
    db [(1 .<<. 4) .|. 2]
    db [(0 .<<. 4) .|. 2]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [SCR_FRAME, OBJF_WORLD_FLYER]
    db [(0 .<<. 4) .|. 2]
    db [(1 .<<. 4) .|. 2]
    db [(1 .<<. 4) .|. 2]
    db [(1 .<<. 4) .|. 2]
    db [SCR_FRAME, OBJF_GANCHAN]
    db [(2 .<<. 4) .|. 2]
    db [(2 .<<. 4) .|. 2]
    db [(4 .<<. 4) .|. 2]
    db [(4 .<<. 4) .|. 2]
    db [SCR_FRAME, OBJF_WORLD_FLYER]
    db [(4 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Drifts diagonally, turns at every obstacle; nothing destroys it.
objScript_Tamao :: Asm ()
objScript_Tamao = do
    label ObjScript_Tamao
    db [SCR_SPEED, 0x01]
    db [SCR_FRAME, OBJF_TAMAO1]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 14]
    db [SCR_FRAME, OBJF_TAMAO2]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Column that rises 16 pixels, fires GIRA, goes down.
objScript_GiraLauncher :: Asm ()
objScript_GiraLauncher = do
    label ObjScript_GiraLauncher
    db [SCR_FRAME, OBJF_GIRA_LAUNCHER]
    db [SCR_DIR, DIR_SET_DOWN]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_SFX, SFX_LAUNCH]
    db [SCR_SPAWN, OBJT_GIRA_START]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Places the shot at the mouth of the launcher, then GIRA towards the player.
objScript_GiraStart :: Asm ()
objScript_GiraStart = do
    label ObjScript_GiraStart
    db [SCR_FRAME, OBJF_INVISIBLE]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT]
    db [(7 .<<. 4) .|. 0]
    db [(3 .<<. 4) .|. 0]
    db [SCR_DIR, DIR_FACE_PLAYER_X]
    db [SCR_BECOME, OBJT_GIRA]

-- Flies 1 pixel per frame; can be stomped.
objScript_Gira :: Asm ()
objScript_Gira = do
    label ObjScript_Gira
    db [SCR_FRAME, OBJF_GIRA1]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 7]
    db [SCR_FRAME, OBJF_GIRA2]
    db [SCR_REPEAT .|. 8]
    db [SCR_RESTART]

-- 1-tile platform, still until stood on, then RIDE_PLATFORM_UP; nothing creates it.
objScript_RidePlatformIdle :: Asm ()
objScript_RidePlatformIdle = do
    label ObjScript_RidePlatformIdle
    db [SCR_FRAME, OBJF_FALL_PLATFORM]
    db [SCR_STAY]
    db [SCR_RESTART]

-- Rises 105 pixels, then RIDE_PLATFORM_RIGHT.
objScript_RidePlatformUp :: Asm ()
objScript_RidePlatformUp = do
    label ObjScript_RidePlatformUp
    db [SCR_FRAME, OBJF_FALL_PLATFORM]
    db [SCR_DIR, DIR_SET_DOWN]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 7]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 14]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_RIDE_PLATFORM_RIGHT]

-- Moves right 2 pixels per frame until it leaves the screen.
objScript_RidePlatformRight :: Asm ()
objScript_RidePlatformRight = do
    label ObjScript_RidePlatformRight
    db [SCR_FRAME, OBJF_FALL_PLATFORM]
    db [SCR_DIR, DIR_SET_RIGHT .|. DIR_RIGHT]
    db [(0 .<<. 4) .|. 2]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- A boss is destroyed: puff for 33 frames, then every object vanishes.
objScript_Explosion :: Asm ()
objScript_Explosion = do
    label ObjScript_Explosion
    db [SCR_NOISE, NOISE_EXPLODE]
    db [SCR_FRAME, OBJF_PUFF1]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PUFF2]
    db [SCR_REPEAT .|. 15]
    db [SCR_NOISE, NOISE_EXPLODE]
    db [SCR_ALL_VANISH]

-- Becomes DIAG_SHOT, to the right, at once.
objScript_RoketonShotStart :: Asm ()
objScript_RoketonShotStart = do
    label ObjScript_RoketonShotStart
    db [SCR_FRAME, OBJF_INVISIBLE]
    db [SCR_DIR, DIR_FACE_PLAYER_Y .|. DIR_SET_RIGHT .|. DIR_RIGHT]
    db [SCR_BECOME, OBJT_DIAG_SHOT]

-- Thrown 71 pixels up, then falls off the screen.
objScript_PomponPollen :: Asm ()
objScript_PomponPollen = do
    label ObjScript_PomponPollen
    db [SCR_FRAME, OBJF_SHOT_TURNED]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT .|. DIR_RIGHT]
    db [(7 .<<. 4) .|. 4]
    db [SCR_SPEED, 0x00]
    db [(2 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 8]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [(2 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Flies left 2 pixels per step with a 22-pixel jink, fires backwards.
objScript_Roketon :: Asm ()
objScript_Roketon = do
    label ObjScript_Roketon
    db [SCR_FRAME, OBJF_WORLD_FLYER]
    db [SCR_DIR, DIR_SET_RIGHT]
    db [SCR_SPEED, 0x01]
    db [(0 .<<. 4) .|. 2]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 4]
    db [SCR_DIR, DIR_FACE_PLAYER_Y .|. DIR_SET_RIGHT]
    db [(2 .<<. 4) .|. 2]
    db [SCR_REPEAT .|. 10]
    db [SCR_SFX, SFX_LAUNCH]
    db [SCR_SPAWN, OBJT_ROKETON_SHOT_START]
    db [SCR_RESTART]

-- Flies left; swoops 28 pixels and back near the player.
objScript_Chicken :: Asm ()
objScript_Chicken = do
    label ObjScript_Chicken
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [SCR_DIR, DIR_FACE_PLAYER_Y .|. DIR_SET_RIGHT]
    db [SCR_SPEED, 0x01]
    db [(0 .<<. 4) .|. 2]
    db [SCR_REPEAT .|. 3]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [SCR_REPEAT .|. 4]
    db [SCR_RESTART_IF_FAR, 0x20]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [(4 .<<. 4) .|. 1]
    db [(4 .<<. 4) .|. 1]
    db [(4 .<<. 4) .|. 1]
    db [(3 .<<. 4) .|. 1]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [(3 .<<. 4) .|. 1]
    db [(3 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(2 .<<. 4) .|. 1]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [(1 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [(1 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [SCR_DIR, DIR_FLIP_DOWN]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [(0 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [(1 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [SCR_FRAME, OBJF_WORLD_DROPPER1]
    db [(2 .<<. 4) .|. 1]
    db [(1 .<<. 4) .|. 1]
    db [(3 .<<. 4) .|. 1]
    db [(3 .<<. 4) .|. 1]
    db [SCR_FRAME, OBJF_WORLD_DROPPER2]
    db [(3 .<<. 4) .|. 1]
    db [(4 .<<. 4) .|. 1]
    db [(4 .<<. 4) .|. 1]
    db [(4 .<<. 4) .|. 1]
    db [(0 .<<. 4) .|. 2]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Moves round a circle of 48 pixels; nothing destroys it.
objScript_OrbitingFire :: Asm ()
objScript_OrbitingFire = do
    label ObjScript_OrbitingFire
    db [SCR_FRAME, OBJF_SHOT]
    db [SCR_SPEED, 0x03]
    db [(4 .<<. 4) .|. 1]
    db [(4 .<<. 4) .|. 1]
    db [(4 .<<. 4) .|. 1]
    db [(4 .<<. 4) .|. 3]
    db [(3 .<<. 4) .|. 3]
    db [(2 .<<. 4) .|. 3]
    db [(2 .<<. 4) .|. 4]
    db [(1 .<<. 4) .|. 4]
    db [(0 .<<. 4) .|. 4]
    db [SCR_DIR, DIR_FLIP_DOWN]
    db [(1 .<<. 4) .|. 4]
    db [(1 .<<. 4) .|. 4]
    db [(1 .<<. 4) .|. 4]
    db [(3 .<<. 4) .|. 4]
    db [(3 .<<. 4) .|. 3]
    db [(3 .<<. 4) .|. 2]
    db [(4 .<<. 4) .|. 2]
    db [(4 .<<. 4) .|. 1]
    db [(4 .<<. 4) .|. 0]
    db [SCR_DIR, DIR_FLIP_RIGHT]
    db [SCR_RESTART]

-- Hangs from the ceiling: 16 pixels down and back.
objScript_PakkunUpsideDown :: Asm ()
objScript_PakkunUpsideDown = do
    label ObjScript_PakkunUpsideDown
    db [SCR_FRAME, OBJF_PAKKUN_UPSIDE_DOWN1]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [SCR_FRAME, OBJF_PAKKUN_UPSIDE_DOWN1]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PAKKUN_UPSIDE_DOWN2]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PAKKUN_UPSIDE_DOWN1]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PAKKUN_UPSIDE_DOWN2]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PAKKUN_UPSIDE_DOWN1]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PAKKUN_UPSIDE_DOWN2]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_PAKKUN_UPSIDE_DOWN1]
    db [SCR_REPEAT .|. 15]
    db [SCR_DIR, DIR_SET_DOWN]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Hops towards the player; stomped it gets up again; 2 shots.
objScript_Pionpi :: Asm ()
objScript_Pionpi = do
    label ObjScript_Pionpi
    db [SCR_FRAME, OBJF_WORLD_HOPPER1]
    db [SCR_DIR, DIR_FACE_PLAYER_X .|. DIR_SET_DOWN]
    db [SCR_SPEED, 0x02]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_WORLD_HOPPER2]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_WORLD_HOPPER1]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_WORLD_HOPPER2]
    db [SCR_REPEAT .|. 2]
    db [SCR_FRAME, OBJF_WORLD_HOPPER1]
    db [SCR_DIR, DIR_FACE_PLAYER_X .|. DIR_SET_DOWN]
    db [(4 .<<. 4) .|. 2]
    db [(3 .<<. 4) .|. 2]
    db [(3 .<<. 4) .|. 2]
    db [(2 .<<. 4) .|. 2]
    db [(1 .<<. 4) .|. 2]
    db [(1 .<<. 4) .|. 2]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_DOWN]
    db [(1 .<<. 4) .|. 2]
    db [(2 .<<. 4) .|. 2]
    db [(2 .<<. 4) .|. 2]
    db [(3 .<<. 4) .|. 2]
    db [(3 .<<. 4) .|. 2]
    db [(4 .<<. 4) .|. 2]
    db [SCR_FRAME, OBJF_WORLD_HOPPER1]
    db [(4 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- 183 frames on the ground, then PIONPI again.
objScript_PionpiStunned :: Asm ()
objScript_PionpiStunned = do
    label ObjScript_PionpiStunned
    db [SCR_SPEED, 0x02]
    db [SCR_FRAME, OBJF_WORLD_HOPPER_STOMPED]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_PIONPI]

-- Flies left 1 pixel per frame.
objScript_ShotLeft :: Asm ()
objScript_ShotLeft = do
    label ObjScript_ShotLeft
    db [SCR_FRAME, OBJF_SHOT]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 3]
    db [SCR_FRAME, OBJF_SHOT_TURNED]
    db [SCR_REPEAT .|. 4]
    db [SCR_RESTART]

-- Bobs 8 pixels; 10 shots.
objScript_Chikako :: Asm ()
objScript_Chikako = do
    label ObjScript_Chikako
    db [SCR_DIR, DIR_FLIP_DOWN]
    db [SCR_SPEED, 0x02]
    db [SCR_FRAME, OBJF_CHIKAKO1]
    db [(1 .<<. 4) .|. 0]
    db [SCR_FRAME, OBJF_CHIKAKO2]
    db [(1 .<<. 4) .|. 0]
    db [SCR_FRAME, OBJF_CHIKAKO1]
    db [(1 .<<. 4) .|. 0]
    db [SCR_FRAME, OBJF_CHIKAKO2]
    db [(1 .<<. 4) .|. 0]
    db [SCR_FRAME, OBJF_CHIKAKO1]
    db [(1 .<<. 4) .|. 0]
    db [SCR_FRAME, OBJF_CHIKAKO2]
    db [(1 .<<. 4) .|. 0]
    db [SCR_FRAME, OBJF_CHIKAKO1]
    db [(1 .<<. 4) .|. 0]
    db [SCR_FRAME, OBJF_CHIKAKO2]
    db [(1 .<<. 4) .|. 0]
    db [SCR_RESTART]

-- Flies 2 pixels sideways and 1 up or down per step.
objScript_DiagShot :: Asm ()
objScript_DiagShot = do
    label ObjScript_DiagShot
    db [SCR_SPEED, 0x01]
    db [SCR_FRAME, OBJF_GIRA1]
    db [(1 .<<. 4) .|. 2]
    db [SCR_REPEAT .|. 7]
    db [SCR_FRAME, OBJF_GIRA2]
    db [SCR_REPEAT .|. 8]
    db [SCR_RESTART]

-- Asks for the final song, waits 256 frames, rises 46 pixels, then TATANGA.
objScript_TatangaArrival :: Asm ()
objScript_TatangaArrival = do
    label ObjScript_TatangaArrival
    db [SCR_SONG, SONG_FINAL_BOSS]
    db [SCR_FRAME, OBJF_INVISIBLE]
    db [SCR_SPEED, 0x0F]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 15]
    db [SCR_FRAME, OBJF_TATANGA]
    db [SCR_DIR, DIR_SET_DOWN]
    db [SCR_SPEED, 0x02]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_BECOME, OBJT_TATANGA]

-- Grows at the mouth of TATANGA, then splits into the three shots below; 51 shots.
objScript_TatangaShotStart :: Asm ()
objScript_TatangaShotStart = do
    label ObjScript_TatangaShotStart
    db [SCR_FRAME, OBJF_INVISIBLE]
    db [SCR_DIR, DIR_SET_RIGHT]
    db [(0 .<<. 4) .|. 4]
    db [SCR_FRAME, OBJF_TATANGA_SHOT_START]
    db [SCR_DIR, DIR_SET_DOWN]
    db [SCR_SPEED, 0x01]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 8]
    db [SCR_SPEED, 0x00]
    db [SCR_FRAME, OBJF_INVISIBLE]
    db [SCR_SPAWN, OBJT_TATANGA_SHOT_DOWN]
    db [(4 .<<. 4) .|. 0]
    db [SCR_SPAWN, OBJT_TATANGA_SHOT_LEVEL]
    db [(4 .<<. 4) .|. 0]
    db [SCR_BECOME, OBJT_TATANGA_SHOT_UP]

-- Flies left, faster and faster, rising 38 pixels; 3 shots.
objScript_TatangaShotUp :: Asm ()
objScript_TatangaShotUp = do
    label ObjScript_TatangaShotUp
    db [SCR_FRAME, OBJF_SHOT]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT]
    db [SCR_SPEED, 0x01]
    db [(2 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 10]
    db [SCR_SPEED, 0x00]
    db [SCR_REPEAT .|. 8]
    db [(0 .<<. 4) .|. 2]
    db [SCR_REPEAT .|. 8]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Flies left, faster and faster; 6 shots.
objScript_TatangaShotLevel :: Asm ()
objScript_TatangaShotLevel = do
    label ObjScript_TatangaShotLevel
    db [SCR_FRAME, OBJF_SHOT]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT]
    db [SCR_SPEED, 0x01]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 10]
    db [SCR_SPEED, 0x00]
    db [SCR_REPEAT .|. 8]
    db [(0 .<<. 4) .|. 2]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Flies left, faster and faster, sinking 38 pixels; 3 shots.
objScript_TatangaShotDown :: Asm ()
objScript_TatangaShotDown = do
    label ObjScript_TatangaShotDown
    db [SCR_FRAME, OBJF_SHOT]
    db [SCR_DIR, DIR_SET_DOWN .|. DIR_SET_RIGHT .|. DIR_DOWN]
    db [SCR_SPEED, 0x01]
    db [(2 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 10]
    db [SCR_SPEED, 0x00]
    db [SCR_REPEAT .|. 8]
    db [(0 .<<. 4) .|. 2]
    db [SCR_REPEAT .|. 8]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Last boss: follows the height of the player and fires; 25 shots, then the game is won.
objScript_Tatanga :: Asm ()
objScript_Tatanga = do
    label ObjScript_Tatanga
    db [SCR_FRAME, OBJF_TATANGA]
    db [SCR_SPAWN, OBJT_TATANGA_SHOT_START]
    db [SCR_DIR, DIR_FACE_PLAYER_Y .|. DIR_SET_RIGHT]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 15]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 15]
    db [SCR_SPAWN, OBJT_TATANGA_SHOT_START]
    db [SCR_DIR, DIR_FACE_PLAYER_Y .|. DIR_SET_RIGHT .|. DIR_RIGHT]
    db [(1 .<<. 4) .|. 0]
    db [SCR_REPEAT .|. 15]
    db [SCR_REPEAT .|. 8]
    db [(0 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 15]
    db [SCR_RESTART]

-- Cloud, first boss of 4-3: drifts diagonally, throws CHICKEN; 20 shots.
objScript_Biokinton :: Asm ()
objScript_Biokinton = do
    label ObjScript_Biokinton
    db [SCR_SPEED, 0x01]
    db [SCR_FRAME, OBJF_BIOKINTON1]
    db [(1 .<<. 4) .|. 1]
    db [SCR_REPEAT .|. 3]
    db [SCR_FRAME, OBJF_BIOKINTON2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BIOKINTON1]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BIOKINTON2]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BIOKINTON1]
    db [SCR_REPEAT .|. 4]
    db [SCR_FRAME, OBJF_BIOKINTON2]
    db [SCR_REPEAT .|. 4]
    db [SCR_SPAWN, OBJT_CHICKEN]
    db [SCR_RESTART]

-- Puff for 33 frames, then TATANGA_ARRIVAL.
objScript_BiokintonBreak :: Asm ()
objScript_BiokintonBreak = do
    label ObjScript_BiokintonBreak
    db [SCR_NOISE, NOISE_EXPLODE]
    db [SCR_FRAME, OBJF_PUFF1]
    db [SCR_STAY]
    db [SCR_REPEAT .|. 7]
    db [SCR_FRAME, OBJF_PUFF2]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_PUFF1]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_PUFF2]
    db [SCR_REPEAT .|. 8]
    db [SCR_FRAME, OBJF_INVISIBLE]
    db [SCR_PLACE, 0xA8]
    db [SCR_BECOME, OBJT_TATANGA_ARRIVAL]
