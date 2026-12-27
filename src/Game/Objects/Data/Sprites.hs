{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Objects.Data.Sprites where

import Game.Common

source :: Source
source = sourceFile "objects/data/sprites"
    [ section "Object Sprites" ROM0
        [ objSprite_Chibibo1
        , objSprite_Chibibo2
        , objSprite_ChibiboFlat
        , objSprite_ChibiboKnocked
        , objSprite_Pakkun1
        , objSprite_Pakkun2
        , objSprite_Nokobon1_Left
        , objSprite_Nokobon2_Left
        , objSprite_Nokobon1
        , objSprite_Nokobon2
        , objSprite_NokobonBomb1
        , objSprite_NokobonKnocked
        , objSprite_Unused0A
        , objSprite_Unused0B
        , objSprite_Unused0A_Left
        , objSprite_Unused0B_Left
        , objSprite_Unused0C
        , objSprite_Unused0C_Left
        , objSprite_Unused0D
        , objSprite_NokobonBomb2
        , objSprite_Blast1
        , objSprite_Blast2
        , objSprite_Platform3
        , objSprite_TimedFaller2w
        , objSprite_Puff1
        , objSprite_Puff2
        , objSprite_Mushroom
        , objSprite_Heart
        , objSprite_Unused18
        , objSprite_Star
        , objSprite_Flower1
        , objSprite_Flower2
        , objSprite_Unused1C
        , objSprite_Unused1D
        , objSprite_Unused1E
        , objSprite_Invisible
        , objSprite_DropHazard
        , objSprite_FallPlatform
        , objSprite_Platform2
        , objSprite_WorldHopper1_Left
        , objSprite_WorldHopper1
        , objSprite_Ganchan
        , objSprite_WorldHopper2_Left
        , objSprite_WorldHopper2
        , objSprite_WorldShooter1_Left
        , objSprite_WorldShooter1
        , objSprite_WorldShooter2_Left
        , objSprite_WorldShooter2
        , objSprite_WorldHopperStomped_Left
        , objSprite_WorldHopperStomped
        , objSprite_FlyKnocked
        , objSprite_WorldShooterStomped_Left
        , objSprite_WorldShooterStomped
        , objSprite_GaoKnocked
        , objSprite_Bunbun_Left
        , objSprite_Bunbun
        , objSprite_WorldFlyer_Left
        , objSprite_WorldFlyer
        , objSprite_WorldDropper1_Left
        , objSprite_WorldDropper1
        , objSprite_WorldDropper2_Left
        , objSprite_WorldDropper2
        , objSprite_BunbunStomped_Left
        , objSprite_BunbunStomped
        , objSprite_BunbunKnocked
        , objSprite_MekabonStomped_Left
        , objSprite_MekabonStomped
        , objSprite_MekabonKnocked
        , objSprite_Unused38
        , objSprite_Unused39
        , objSprite_Unused3A
        , objSprite_Unused3B_Left
        , objSprite_Unused3B
        , objSprite_Unused3C
        , objSprite_Unused3D
        , objSprite_MekabonHead
        , objSprite_Unused3F
        , objSprite_MekabonHeadless
        , objSprite_Unused41
        , objSprite_Honen1
        , objSprite_Honen2
        , objSprite_BunbunArrow
        , objSprite_Shot
        , objSprite_ShotTurned
        , objSprite_TotomesuFire1
        , objSprite_TotomesuFire2
        , objSprite_Unused50
        , objSprite_Unused5A
        , objSprite_Unused5C
        , objSprite_Chikako1
        , objSprite_Chikako2
        , objSprite_TatangaShotStart
        , objSprite_Lift
        , objSprite_Batadon1
        , objSprite_Batadon2
        , objSprite_Batadon3
        , objSprite_BatadonStomped
        , objSprite_BatadonKnocked
        , objSprite_KingTotomesu1
        , objSprite_KingTotomesu2
        , objSprite_Tamao1
        , objSprite_Tamao2
        , objSprite_Dragonzamasu1
        , objSprite_Dragonzamasu2
        , objSprite_GiraLauncher
        , objSprite_Gira1_Left
        , objSprite_Gira2_Left
        , objSprite_Gira1
        , objSprite_Gira2
        , objSprite_Hiyoihoi1
        , objSprite_Hiyoihoi2
        , objSprite_PomponFlower1
        , objSprite_PomponFlower2
        , objSprite_Unused5D
        , objSprite_Unused5E
        , objSprite_PakkunUpsideDown1
        , objSprite_PakkunUpsideDown2
        , objSprite_Tatanga
        , objSprite_StompingFist
        , objSprite_Biokinton1
        , objSprite_Biokinton2
        ]
    ]

-- SECTION "Object Sprites"

-- Pictures of the objects, drawn by DrawObject (Game/Objects/Draw.hs). A byte below $80 moves the cursor by 8 pixels (SPR_UP,
-- SPR_DOWN, SPR_LEFT, SPR_RIGHT) and sets the attributes of the tiles that follow (SPR_XFLIP, SPR_YFLIP, SPR_BEHIND). A byte
-- from $80 up draws that sprite tile at the cursor. SPR_END ends the list.
--
-- The cursor starts at the position of the object, its bottom left tile. A list named _Left is used when the object faces
-- left; a list without a _Left partner serves both directions.

objSprite_Chibibo1 :: Asm ()
objSprite_Chibibo1 = do
    label ObjSprite_Chibibo1
    db [0x90, SPR_END]

objSprite_Chibibo2 :: Asm ()
objSprite_Chibibo2 = do
    label ObjSprite_Chibibo2
    db [SPR_XFLIP, 0x90, SPR_END]

objSprite_ChibiboFlat :: Asm ()
objSprite_ChibiboFlat = do
    label ObjSprite_ChibiboFlat
    db [0x91, SPR_END]

objSprite_ChibiboKnocked :: Asm ()
objSprite_ChibiboKnocked = do
    label ObjSprite_ChibiboKnocked
    db [SPR_YFLIP, 0x90, SPR_END]

objSprite_Pakkun1 :: Asm ()
objSprite_Pakkun1 = do
    label ObjSprite_Pakkun1
    db [SPR_BEHIND, 0x93, SPR_UP .|. SPR_BEHIND, 0x92, SPR_END]

objSprite_Pakkun2 :: Asm ()
objSprite_Pakkun2 = do
    label ObjSprite_Pakkun2
    db [SPR_BEHIND, 0x95, SPR_UP .|. SPR_BEHIND, 0x94, SPR_END]

objSprite_Nokobon1_Left :: Asm ()
objSprite_Nokobon1_Left = do
    label ObjSprite_Nokobon1_Left
    db [0x97, SPR_UP, 0x96, SPR_END]

objSprite_Nokobon2_Left :: Asm ()
objSprite_Nokobon2_Left = do
    label ObjSprite_Nokobon2_Left
    db [0x99, SPR_UP, 0x98, SPR_END]

objSprite_Nokobon1 :: Asm ()
objSprite_Nokobon1 = do
    label ObjSprite_Nokobon1
    db [SPR_XFLIP, 0x97, SPR_UP .|. SPR_XFLIP, 0x96, SPR_END]

objSprite_Nokobon2 :: Asm ()
objSprite_Nokobon2 = do
    label ObjSprite_Nokobon2
    db [SPR_XFLIP, 0x99, SPR_UP .|. SPR_XFLIP, 0x98, SPR_END]

objSprite_NokobonBomb1 :: Asm ()
objSprite_NokobonBomb1 = do
    label ObjSprite_NokobonBomb1
    db [0x9A, SPR_END]

objSprite_NokobonKnocked :: Asm ()
objSprite_NokobonKnocked = do
    label ObjSprite_NokobonKnocked
    db [SPR_YFLIP, 0x96, SPR_UP .|. SPR_YFLIP, 0x97, SPR_END]

objSprite_Unused0A :: Asm ()
objSprite_Unused0A = do
    label ObjSprite_Unused0A
    db [SPR_XFLIP, 0x89, SPR_RIGHT .|. SPR_XFLIP, 0x88, SPR_UP .|. SPR_XFLIP, 0x87, SPR_END]

objSprite_Unused0B :: Asm ()
objSprite_Unused0B = do
    label ObjSprite_Unused0B
    db [SPR_XFLIP, 0x8C, SPR_RIGHT .|. SPR_XFLIP, 0x8B, SPR_UP .|. SPR_XFLIP, 0x8A, SPR_END]

objSprite_Unused0A_Left :: Asm ()
objSprite_Unused0A_Left = do
    label ObjSprite_Unused0A_Left
    db [0x88, SPR_RIGHT, 0x89, SPR_UP .|. SPR_LEFT, 0x87, SPR_END]

objSprite_Unused0B_Left :: Asm ()
objSprite_Unused0B_Left = do
    label ObjSprite_Unused0B_Left
    db [0x8B, SPR_RIGHT, 0x8C, SPR_UP .|. SPR_LEFT, 0x8A, SPR_END]

objSprite_Unused0C :: Asm ()
objSprite_Unused0C = do
    label ObjSprite_Unused0C
    db [SPR_XFLIP, 0x9C, SPR_RIGHT .|. SPR_XFLIP, 0x8D, SPR_END]

objSprite_Unused0C_Left :: Asm ()
objSprite_Unused0C_Left = do
    label ObjSprite_Unused0C_Left
    db [0x8D, SPR_RIGHT, 0x9C, SPR_END]

objSprite_Unused0D :: Asm ()
objSprite_Unused0D = do
    label ObjSprite_Unused0D
    db [SPR_YFLIP, 0x8D, SPR_RIGHT .|. SPR_YFLIP, 0x9C, SPR_END]

objSprite_NokobonBomb2 :: Asm ()
objSprite_NokobonBomb2 = do
    label ObjSprite_NokobonBomb2
    db [0x9B, SPR_END]

objSprite_Blast1 :: Asm ()
objSprite_Blast1 = do
    label ObjSprite_Blast1
    db [0x9D, SPR_RIGHT .|. SPR_XFLIP, 0x9D, SPR_END]

objSprite_Blast2 :: Asm ()
objSprite_Blast2 = do
    label ObjSprite_Blast2
    db [0x9E, SPR_RIGHT .|. SPR_XFLIP, 0x9E, SPR_END]

objSprite_Platform3 :: Asm ()
objSprite_Platform3 = do
    label ObjSprite_Platform3
    db [0xEF, SPR_RIGHT, 0xEF, SPR_RIGHT, 0xEF, SPR_END]

objSprite_TimedFaller2w :: Asm ()
objSprite_TimedFaller2w = do
    label ObjSprite_TimedFaller2w
    db [0xDD, SPR_RIGHT, 0xDE, SPR_END]

objSprite_Puff1 :: Asm ()
objSprite_Puff1 = do
    label ObjSprite_Puff1
    db [SPR_YFLIP, 0x9D, SPR_RIGHT .|. SPR_XFLIP .|. SPR_YFLIP, 0x9D, SPR_UP .|. SPR_LEFT, 0x9D, SPR_RIGHT .|. SPR_XFLIP, 0x9D, SPR_END]

objSprite_Puff2 :: Asm ()
objSprite_Puff2 = do
    label ObjSprite_Puff2
    db [SPR_YFLIP, 0x9E, SPR_RIGHT .|. SPR_XFLIP .|. SPR_YFLIP, 0x9E, SPR_UP .|. SPR_LEFT, 0x9E, SPR_RIGHT .|. SPR_XFLIP, 0x9E, SPR_END]

objSprite_Mushroom :: Asm ()
objSprite_Mushroom = do
    label ObjSprite_Mushroom
    db [0x83, SPR_END]

objSprite_Heart :: Asm ()
objSprite_Heart = do
    label ObjSprite_Heart
    db [0x84, SPR_END]

objSprite_Unused18 :: Asm ()
objSprite_Unused18 = do
    label ObjSprite_Unused18
    db [0x85, SPR_END]

objSprite_Star :: Asm ()
objSprite_Star = do
    label ObjSprite_Star
    db [0x86, SPR_END]

objSprite_Flower1 :: Asm ()
objSprite_Flower1 = do
    label ObjSprite_Flower1
    db [SPR_BEHIND, 0xE0, SPR_END]

objSprite_Flower2 :: Asm ()
objSprite_Flower2 = do
    label ObjSprite_Flower2
    db [0xE5, SPR_END]

objSprite_Unused1C :: Asm ()
objSprite_Unused1C = do
    label ObjSprite_Unused1C
    db [SPR_BEHIND, 0xF6, SPR_END]

objSprite_Unused1D :: Asm ()
objSprite_Unused1D = do
    label ObjSprite_Unused1D
    db [SPR_BEHIND, 0xF7, SPR_END]

objSprite_Unused1E :: Asm ()
objSprite_Unused1E = do
    label ObjSprite_Unused1E
    db [SPR_BEHIND, 0xF8, SPR_END]

objSprite_Invisible :: Asm ()
objSprite_Invisible = do
    label ObjSprite_Invisible
    db [0xFE, SPR_END]

objSprite_DropHazard :: Asm ()
objSprite_DropHazard = do
    label ObjSprite_DropHazard
    db [0xDF, SPR_END]

objSprite_FallPlatform :: Asm ()
objSprite_FallPlatform = do
    label ObjSprite_FallPlatform
    db [SPR_BEHIND, 0xEE, SPR_END]

objSprite_Platform2 :: Asm ()
objSprite_Platform2 = do
    label ObjSprite_Platform2
    db [0xEF, SPR_RIGHT, 0xEF, SPR_END]

objSprite_WorldHopper1_Left :: Asm ()
objSprite_WorldHopper1_Left = do
    label ObjSprite_WorldHopper1_Left
    db [0xB0, SPR_RIGHT, 0xB1, SPR_UP .|. SPR_LEFT, 0xA0, SPR_RIGHT, 0xA1, SPR_END]

objSprite_WorldHopper1 :: Asm ()
objSprite_WorldHopper1 = do
    label ObjSprite_WorldHopper1
    db [SPR_XFLIP, 0xB1, SPR_RIGHT .|. SPR_XFLIP, 0xB0, SPR_UP .|. SPR_LEFT .|. SPR_XFLIP, 0xA1, SPR_RIGHT .|. SPR_XFLIP, 0xA0, SPR_END]

objSprite_Ganchan :: Asm ()
objSprite_Ganchan = do
    label ObjSprite_Ganchan
    db [SPR_XFLIP .|. SPR_YFLIP, 0xC3, SPR_RIGHT .|. SPR_XFLIP .|. SPR_YFLIP, 0xC2, SPR_UP .|. SPR_LEFT .|. SPR_XFLIP .|. SPR_YFLIP, 0xD3, SPR_RIGHT .|. SPR_XFLIP .|. SPR_YFLIP, 0xD2, SPR_END]

objSprite_WorldHopper2_Left :: Asm ()
objSprite_WorldHopper2_Left = do
    label ObjSprite_WorldHopper2_Left
    db [0xB2, SPR_RIGHT, 0xB3, SPR_UP .|. SPR_LEFT, 0xA2, SPR_RIGHT, 0xA3, SPR_END]

objSprite_WorldHopper2 :: Asm ()
objSprite_WorldHopper2 = do
    label ObjSprite_WorldHopper2
    db [SPR_XFLIP, 0xB3, SPR_RIGHT .|. SPR_XFLIP, 0xB2, SPR_UP .|. SPR_LEFT .|. SPR_XFLIP, 0xA3, SPR_RIGHT .|. SPR_XFLIP, 0xA2, SPR_END]

objSprite_WorldShooter1_Left :: Asm ()
objSprite_WorldShooter1_Left = do
    label ObjSprite_WorldShooter1_Left
    db [0xB4, SPR_RIGHT, 0xB5, SPR_UP .|. SPR_LEFT, 0xA4, SPR_RIGHT, 0xA5, SPR_END]

objSprite_WorldShooter1 :: Asm ()
objSprite_WorldShooter1 = do
    label ObjSprite_WorldShooter1
    db [SPR_XFLIP, 0xB5, SPR_RIGHT .|. SPR_XFLIP, 0xB4, SPR_UP .|. SPR_LEFT .|. SPR_XFLIP, 0xA5, SPR_RIGHT .|. SPR_XFLIP, 0xA4, SPR_END]

objSprite_WorldShooter2_Left :: Asm ()
objSprite_WorldShooter2_Left = do
    label ObjSprite_WorldShooter2_Left
    db [0xB6, SPR_RIGHT, 0xB7, SPR_UP .|. SPR_LEFT, 0xA6, SPR_RIGHT, 0xA7, SPR_END]

objSprite_WorldShooter2 :: Asm ()
objSprite_WorldShooter2 = do
    label ObjSprite_WorldShooter2
    db [SPR_XFLIP, 0xB7, SPR_RIGHT .|. SPR_XFLIP, 0xB6, SPR_UP .|. SPR_LEFT .|. SPR_XFLIP, 0xA7, SPR_RIGHT .|. SPR_XFLIP, 0xA6, SPR_END]

objSprite_WorldHopperStomped_Left :: Asm ()
objSprite_WorldHopperStomped_Left = do
    label ObjSprite_WorldHopperStomped_Left
    db [0xA8, SPR_RIGHT, 0xA9, SPR_END]

objSprite_WorldHopperStomped :: Asm ()
objSprite_WorldHopperStomped = do
    label ObjSprite_WorldHopperStomped
    db [SPR_XFLIP, 0xA9, SPR_RIGHT .|. SPR_XFLIP, 0xA8, SPR_END]

objSprite_FlyKnocked :: Asm ()
objSprite_FlyKnocked = do
    label ObjSprite_FlyKnocked
    db [SPR_YFLIP, 0xA8, SPR_RIGHT .|. SPR_YFLIP, 0xA9, SPR_END]

objSprite_WorldShooterStomped_Left :: Asm ()
objSprite_WorldShooterStomped_Left = do
    label ObjSprite_WorldShooterStomped_Left
    db [0xB8, SPR_RIGHT, 0xB9, SPR_END]

objSprite_WorldShooterStomped :: Asm ()
objSprite_WorldShooterStomped = do
    label ObjSprite_WorldShooterStomped
    db [SPR_XFLIP, 0xB9, SPR_RIGHT .|. SPR_XFLIP, 0xB8, SPR_END]

objSprite_GaoKnocked :: Asm ()
objSprite_GaoKnocked = do
    label ObjSprite_GaoKnocked
    db [SPR_YFLIP, 0xB8, SPR_RIGHT .|. SPR_YFLIP, 0xB9, SPR_END]

objSprite_Bunbun_Left :: Asm ()
objSprite_Bunbun_Left = do
    label ObjSprite_Bunbun_Left
    db [0xD0, SPR_RIGHT, 0xD1, SPR_UP .|. SPR_LEFT, 0xC0, SPR_RIGHT, 0xC1, SPR_END]

objSprite_Bunbun :: Asm ()
objSprite_Bunbun = do
    label ObjSprite_Bunbun
    db [SPR_XFLIP, 0xD1, SPR_RIGHT .|. SPR_XFLIP, 0xD0, SPR_UP .|. SPR_LEFT .|. SPR_XFLIP, 0xC1, SPR_RIGHT .|. SPR_XFLIP, 0xC0, SPR_END]

objSprite_WorldFlyer_Left :: Asm ()
objSprite_WorldFlyer_Left = do
    label ObjSprite_WorldFlyer_Left
    db [0xD2, SPR_RIGHT, 0xD3, SPR_UP .|. SPR_LEFT, 0xC2, SPR_RIGHT, 0xC3, SPR_END]

objSprite_WorldFlyer :: Asm ()
objSprite_WorldFlyer = do
    label ObjSprite_WorldFlyer
    db [SPR_XFLIP, 0xD3, SPR_RIGHT .|. SPR_XFLIP, 0xD2, SPR_UP .|. SPR_LEFT .|. SPR_XFLIP, 0xC3, SPR_RIGHT .|. SPR_XFLIP, 0xC2, SPR_END]

objSprite_WorldDropper1_Left :: Asm ()
objSprite_WorldDropper1_Left = do
    label ObjSprite_WorldDropper1_Left
    db [0xD4, SPR_RIGHT, 0xD5, SPR_UP .|. SPR_LEFT, 0xC4, SPR_RIGHT, 0xC5, SPR_END]

objSprite_WorldDropper1 :: Asm ()
objSprite_WorldDropper1 = do
    label ObjSprite_WorldDropper1
    db [SPR_XFLIP, 0xD5, SPR_RIGHT .|. SPR_XFLIP, 0xD4, SPR_UP .|. SPR_LEFT .|. SPR_XFLIP, 0xC5, SPR_RIGHT .|. SPR_XFLIP, 0xC4, SPR_END]

objSprite_WorldDropper2_Left :: Asm ()
objSprite_WorldDropper2_Left = do
    label ObjSprite_WorldDropper2_Left
    db [0xD6, SPR_RIGHT, 0xD7, SPR_UP .|. SPR_LEFT, 0xC6, SPR_RIGHT, 0xC7, SPR_END]

objSprite_WorldDropper2 :: Asm ()
objSprite_WorldDropper2 = do
    label ObjSprite_WorldDropper2
    db [SPR_XFLIP, 0xD7, SPR_RIGHT .|. SPR_XFLIP, 0xD6, SPR_UP .|. SPR_LEFT .|. SPR_XFLIP, 0xC7, SPR_RIGHT .|. SPR_XFLIP, 0xC6, SPR_END]

objSprite_BunbunStomped_Left :: Asm ()
objSprite_BunbunStomped_Left = do
    label ObjSprite_BunbunStomped_Left
    db [0xC8, SPR_RIGHT, 0xC9, SPR_END]

objSprite_BunbunStomped :: Asm ()
objSprite_BunbunStomped = do
    label ObjSprite_BunbunStomped
    db [SPR_XFLIP, 0xC9, SPR_RIGHT .|. SPR_XFLIP, 0xC8, SPR_END]

objSprite_BunbunKnocked :: Asm ()
objSprite_BunbunKnocked = do
    label ObjSprite_BunbunKnocked
    db [SPR_YFLIP, 0xC8, SPR_RIGHT .|. SPR_YFLIP, 0xC9, SPR_END]

objSprite_MekabonStomped_Left :: Asm ()
objSprite_MekabonStomped_Left = do
    label ObjSprite_MekabonStomped_Left
    db [0xD8, SPR_RIGHT, 0xD9, SPR_END]

objSprite_MekabonStomped :: Asm ()
objSprite_MekabonStomped = do
    label ObjSprite_MekabonStomped
    db [SPR_XFLIP, 0xD9, SPR_RIGHT .|. SPR_XFLIP, 0xD8, SPR_END]

objSprite_MekabonKnocked :: Asm ()
objSprite_MekabonKnocked = do
    label ObjSprite_MekabonKnocked
    db [SPR_YFLIP, 0xD8, SPR_RIGHT .|. SPR_YFLIP, 0xD9, SPR_END]

objSprite_Unused38 :: Asm ()
objSprite_Unused38 = do
    label ObjSprite_Unused38
    db [0xAC, SPR_END]

objSprite_Unused39 :: Asm ()
objSprite_Unused39 = do
    label ObjSprite_Unused39
    db [0xAE, SPR_END]

objSprite_Unused3A :: Asm ()
objSprite_Unused3A = do
    label ObjSprite_Unused3A
    db [0xAF, SPR_END]

objSprite_Unused3B_Left :: Asm ()
objSprite_Unused3B_Left = do
    label ObjSprite_Unused3B_Left
    db [0xBD, SPR_RIGHT, 0xBE, SPR_RIGHT, 0xBF, SPR_END]

objSprite_Unused3B :: Asm ()
objSprite_Unused3B = do
    label ObjSprite_Unused3B
    db [SPR_XFLIP, 0xBF, SPR_RIGHT .|. SPR_XFLIP, 0xBE, SPR_RIGHT .|. SPR_XFLIP, 0xBD, SPR_END]

objSprite_Unused3C :: Asm ()
objSprite_Unused3C = do
    label ObjSprite_Unused3C
    db [0xBA, SPR_END]

objSprite_Unused3D :: Asm ()
objSprite_Unused3D = do
    label ObjSprite_Unused3D
    db [0xBB, SPR_END]

objSprite_MekabonHead :: Asm ()
objSprite_MekabonHead = do
    label ObjSprite_MekabonHead
    db [0xC6, SPR_RIGHT, 0xC7, SPR_END]

objSprite_Unused3F :: Asm ()
objSprite_Unused3F = do
    label ObjSprite_Unused3F
    db [SPR_YFLIP, 0xC6, SPR_RIGHT .|. SPR_YFLIP, 0xC7, SPR_END]

objSprite_MekabonHeadless :: Asm ()
objSprite_MekabonHeadless = do
    label ObjSprite_MekabonHeadless
    db [0xD6, SPR_RIGHT, 0xD7, SPR_END]

objSprite_Unused41 :: Asm ()
objSprite_Unused41 = do
    label ObjSprite_Unused41
    db [SPR_YFLIP, 0xD6, SPR_RIGHT .|. SPR_YFLIP, 0xD7, SPR_END]

objSprite_Honen1 :: Asm ()
objSprite_Honen1 = do
    label ObjSprite_Honen1
    db [SPR_BEHIND, 0xD0, SPR_UP .|. SPR_BEHIND, 0xC0, SPR_END]

objSprite_Honen2 :: Asm ()
objSprite_Honen2 = do
    label ObjSprite_Honen2
    db [SPR_BEHIND, 0xD1, SPR_UP .|. SPR_BEHIND, 0xC1, SPR_END]

objSprite_BunbunArrow :: Asm ()
objSprite_BunbunArrow = do
    label ObjSprite_BunbunArrow
    db [0xBC, SPR_UP, 0xAC, SPR_END]

objSprite_Shot :: Asm ()
objSprite_Shot = do
    label ObjSprite_Shot
    db [0xE2, SPR_END]

objSprite_ShotTurned :: Asm ()
objSprite_ShotTurned = do
    label ObjSprite_ShotTurned
    db [0xE3, SPR_END]

objSprite_TotomesuFire1 :: Asm ()
objSprite_TotomesuFire1 = do
    label ObjSprite_TotomesuFire1
    db [0xC4, SPR_RIGHT, 0xC5, SPR_END]

objSprite_TotomesuFire2 :: Asm ()
objSprite_TotomesuFire2 = do
    label ObjSprite_TotomesuFire2
    db [0xD4, SPR_RIGHT, 0xD5, SPR_END]

objSprite_Unused50 :: Asm ()
objSprite_Unused50 = do
    label ObjSprite_Unused50
    db [0x9F, SPR_END]

objSprite_Unused5A :: Asm ()
objSprite_Unused5A = do
    label ObjSprite_Unused5A
    db [0xAA, SPR_END]

objSprite_Unused5C :: Asm ()
objSprite_Unused5C = do
    label ObjSprite_Unused5C
    db [0xAD, SPR_END]

objSprite_Chikako1 :: Asm ()
objSprite_Chikako1 = do
    label ObjSprite_Chikako1
    db [0xD8, SPR_END]

objSprite_Chikako2 :: Asm ()
objSprite_Chikako2 = do
    label ObjSprite_Chikako2
    db [0xD9, SPR_END]

objSprite_TatangaShotStart :: Asm ()
objSprite_TatangaShotStart = do
    label ObjSprite_TatangaShotStart
    db [0xBA, SPR_RIGHT, 0xBB, SPR_UP .|. SPR_LEFT, 0xAA, SPR_RIGHT, 0xAB, SPR_END]

objSprite_Lift :: Asm ()
objSprite_Lift = do
    label ObjSprite_Lift
    db [SPR_BEHIND, 0xE6, SPR_END]

objSprite_Batadon1 :: Asm ()
objSprite_Batadon1 = do
    label ObjSprite_Batadon1
    db [0xBB, SPR_UP .|. SPR_LEFT, 0xAA, SPR_RIGHT, 0xAB, SPR_RIGHT .|. SPR_XFLIP, 0xAA, SPR_END]

objSprite_Batadon2 :: Asm ()
objSprite_Batadon2 = do
    label ObjSprite_Batadon2
    db [0xBB, SPR_UP .|. SPR_LEFT, 0xBA, SPR_RIGHT, 0xAB, SPR_RIGHT .|. SPR_XFLIP, 0xBA, SPR_END]

objSprite_Batadon3 :: Asm ()
objSprite_Batadon3 = do
    label ObjSprite_Batadon3
    db [0xBB, SPR_UP .|. SPR_LEFT, 0xAC, SPR_RIGHT, 0xAB, SPR_RIGHT .|. SPR_XFLIP, 0xAC, SPR_END]

objSprite_BatadonStomped :: Asm ()
objSprite_BatadonStomped = do
    label ObjSprite_BatadonStomped
    db [0xAC, SPR_RIGHT, 0xAD, SPR_RIGHT .|. SPR_XFLIP, 0xAC, SPR_END]

objSprite_BatadonKnocked :: Asm ()
objSprite_BatadonKnocked = do
    label ObjSprite_BatadonKnocked
    db [SPR_YFLIP, 0xAC, SPR_RIGHT .|. SPR_YFLIP, 0xAD, SPR_RIGHT .|. SPR_XFLIP .|. SPR_YFLIP, 0xAC, SPR_END]

objSprite_KingTotomesu1 :: Asm ()
objSprite_KingTotomesu1 = do
    label ObjSprite_KingTotomesu1
    db [0xDA, SPR_RIGHT, 0xDB, SPR_RIGHT, 0xDC, SPR_UP .|. SPR_LEFT, SPR_LEFT, 0xCA, SPR_RIGHT, 0xCB, SPR_RIGHT, 0xCC, SPR_RIGHT, 0xBA, SPR_UP .|. SPR_LEFT, SPR_LEFT, SPR_LEFT, 0xCD, SPR_RIGHT, 0xCE, SPR_END]

objSprite_KingTotomesu2 :: Asm ()
objSprite_KingTotomesu2 = do
    label ObjSprite_KingTotomesu2
    db [0xBB, SPR_RIGHT, 0xD6, SPR_RIGHT, 0xD7, SPR_UP .|. SPR_LEFT, SPR_LEFT, 0xAB, SPR_RIGHT, 0xC6, SPR_RIGHT, 0xC7, SPR_RIGHT, 0xAA, SPR_UP .|. SPR_LEFT, SPR_LEFT, SPR_LEFT, 0xCD, SPR_RIGHT, 0xCE, SPR_END]

objSprite_Tamao1 :: Asm ()
objSprite_Tamao1 = do
    label ObjSprite_Tamao1
    db [SPR_YFLIP, 0xAA, SPR_RIGHT .|. SPR_XFLIP .|. SPR_YFLIP, 0xAA, SPR_UP .|. SPR_LEFT, 0xAA, SPR_RIGHT .|. SPR_XFLIP, 0xAA, SPR_END]

objSprite_Tamao2 :: Asm ()
objSprite_Tamao2 = do
    label ObjSprite_Tamao2
    db [SPR_YFLIP, 0xAB, SPR_RIGHT .|. SPR_XFLIP .|. SPR_YFLIP, 0xAB, SPR_UP .|. SPR_LEFT, 0xAB, SPR_RIGHT .|. SPR_XFLIP, 0xAB, SPR_END]

objSprite_Dragonzamasu1 :: Asm ()
objSprite_Dragonzamasu1 = do
    label ObjSprite_Dragonzamasu1
    db [0xBC, SPR_RIGHT, 0xBD, SPR_UP .|. SPR_LEFT, 0xCE, SPR_RIGHT, 0xCF, SPR_UP .|. SPR_LEFT, 0xBE, SPR_RIGHT, 0xBF, SPR_UP .|. SPR_LEFT, 0xAE, SPR_RIGHT, 0xAF, SPR_END]

objSprite_Dragonzamasu2 :: Asm ()
objSprite_Dragonzamasu2 = do
    label ObjSprite_Dragonzamasu2
    db [0xCC, SPR_RIGHT, 0xCD, SPR_UP .|. SPR_LEFT, 0xDA, SPR_RIGHT, 0xDB, SPR_UP .|. SPR_LEFT, 0xCA, SPR_RIGHT, 0xCB, SPR_UP .|. SPR_LEFT, 0xBA, SPR_RIGHT, 0xBB, SPR_END]

objSprite_GiraLauncher :: Asm ()
objSprite_GiraLauncher = do
    label ObjSprite_GiraLauncher
    db [SPR_BEHIND, 0x88, SPR_UP .|. SPR_BEHIND, 0x87, SPR_END]

objSprite_Gira1_Left :: Asm ()
objSprite_Gira1_Left = do
    label ObjSprite_Gira1_Left
    db [0xF9, SPR_RIGHT, 0xFB, SPR_END]

objSprite_Gira2_Left :: Asm ()
objSprite_Gira2_Left = do
    label ObjSprite_Gira2_Left
    db [0xF9, SPR_RIGHT, 0xFA, SPR_END]

objSprite_Gira1 :: Asm ()
objSprite_Gira1 = do
    label ObjSprite_Gira1
    db [SPR_XFLIP, 0xF9, SPR_LEFT .|. SPR_XFLIP, 0xFB, SPR_END]

objSprite_Gira2 :: Asm ()
objSprite_Gira2 = do
    label ObjSprite_Gira2
    db [SPR_XFLIP, 0xF9, SPR_LEFT .|. SPR_XFLIP, 0xFA, SPR_END]

objSprite_Hiyoihoi1 :: Asm ()
objSprite_Hiyoihoi1 = do
    label ObjSprite_Hiyoihoi1
    db [0xCE, SPR_RIGHT, 0xCF, SPR_UP .|. SPR_LEFT, 0xBE, SPR_RIGHT, 0xBF, SPR_UP .|. SPR_LEFT, 0xAE, SPR_RIGHT, 0xAF, SPR_END]

objSprite_Hiyoihoi2 :: Asm ()
objSprite_Hiyoihoi2 = do
    label ObjSprite_Hiyoihoi2
    db [0xCA, SPR_RIGHT, 0xCB, SPR_UP .|. SPR_LEFT, 0xCC, SPR_RIGHT, 0xCD, SPR_UP .|. SPR_LEFT, 0xBC, SPR_RIGHT, 0xBD, SPR_END]

objSprite_PomponFlower1 :: Asm ()
objSprite_PomponFlower1 = do
    label ObjSprite_PomponFlower1
    db [0xD0, SPR_RIGHT .|. SPR_XFLIP, 0xD0, SPR_UP .|. SPR_LEFT, 0xC0, SPR_RIGHT .|. SPR_XFLIP, 0xC0, SPR_END]

objSprite_PomponFlower2 :: Asm ()
objSprite_PomponFlower2 = do
    label ObjSprite_PomponFlower2
    db [0xD1, SPR_RIGHT .|. SPR_XFLIP, 0xD1, SPR_UP .|. SPR_LEFT, 0xC1, SPR_RIGHT .|. SPR_XFLIP, 0xC1, SPR_END]

objSprite_Unused5D :: Asm ()
objSprite_Unused5D = do
    label ObjSprite_Unused5D
    db [0xBA, SPR_RIGHT, 0xBB, SPR_RIGHT, 0xBC, SPR_UP .|. SPR_LEFT, 0xAB, SPR_END]

objSprite_Unused5E :: Asm ()
objSprite_Unused5E = do
    label ObjSprite_Unused5E
    db [0xBD, SPR_RIGHT, 0xBE, SPR_RIGHT, 0xBF, SPR_UP .|. SPR_LEFT, 0xAE, SPR_END]

objSprite_PakkunUpsideDown1 :: Asm ()
objSprite_PakkunUpsideDown1 = do
    label ObjSprite_PakkunUpsideDown1
    db [SPR_YFLIP .|. SPR_BEHIND, 0x93, SPR_DOWN .|. SPR_YFLIP .|. SPR_BEHIND, 0x92, SPR_END]

objSprite_PakkunUpsideDown2 :: Asm ()
objSprite_PakkunUpsideDown2 = do
    label ObjSprite_PakkunUpsideDown2
    db [SPR_YFLIP .|. SPR_BEHIND, 0x95, SPR_DOWN .|. SPR_YFLIP .|. SPR_BEHIND, 0x94, SPR_END]

objSprite_Tatanga :: Asm ()
objSprite_Tatanga = do
    label ObjSprite_Tatanga
    db [SPR_BEHIND, 0xCC, SPR_RIGHT .|. SPR_BEHIND, 0xCD, SPR_RIGHT .|. SPR_BEHIND, 0xCE, SPR_RIGHT .|. SPR_BEHIND, 0xCF, SPR_UP .|. SPR_LEFT .|. SPR_BEHIND, SPR_LEFT .|. SPR_BEHIND, SPR_LEFT .|. SPR_BEHIND, 0xBC, SPR_RIGHT .|. SPR_BEHIND, 0xBD, SPR_RIGHT .|. SPR_BEHIND, 0xBE, SPR_RIGHT .|. SPR_BEHIND, 0xBF, SPR_UP .|. SPR_LEFT .|. SPR_BEHIND, SPR_LEFT .|. SPR_BEHIND, SPR_LEFT .|. SPR_BEHIND, 0xAC, SPR_RIGHT .|. SPR_BEHIND, 0xAD, SPR_RIGHT .|. SPR_BEHIND, 0xAE, SPR_RIGHT .|. SPR_BEHIND, 0xAF, SPR_UP .|. SPR_LEFT .|. SPR_BEHIND, 0xCB, SPR_END]

objSprite_StompingFist :: Asm ()
objSprite_StompingFist = do
    label ObjSprite_StompingFist
    db [SPR_BEHIND, 0xF2, SPR_RIGHT .|. SPR_BEHIND, 0xF3, SPR_UP .|. SPR_LEFT .|. SPR_BEHIND, 0xF0, SPR_RIGHT .|. SPR_BEHIND, 0xF1, SPR_END]

objSprite_Biokinton1 :: Asm ()
objSprite_Biokinton1 = do
    label ObjSprite_Biokinton1
    db [0x8C, SPR_RIGHT, 0x8D, SPR_RIGHT, 0x9C, SPR_UP .|. SPR_LEFT, SPR_LEFT, 0x89, SPR_RIGHT, 0x8A, SPR_RIGHT, 0x8B, SPR_END]

objSprite_Biokinton2 :: Asm ()
objSprite_Biokinton2 = do
    label ObjSprite_Biokinton2
    db [0xDA, SPR_RIGHT, 0xC8, SPR_RIGHT, 0xC9, SPR_UP .|. SPR_LEFT, SPR_LEFT, 0xCA, SPR_RIGHT, 0xDB, SPR_RIGHT, 0xDC, SPR_END]
