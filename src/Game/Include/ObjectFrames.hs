{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

-- Pictures of the objects: index in ObjSpriteTable and ObjSpriteTableLeft (Game/Objects/Data/SpriteTables.hs).

module Game.Include.ObjectFrames where

import SM83

pattern OBJF_CHIBIBO1 = Sym "OBJF_CHIBIBO1"
pattern OBJF_CHIBIBO2 = Sym "OBJF_CHIBIBO2"
pattern OBJF_CHIBIBO_FLAT = Sym "OBJF_CHIBIBO_FLAT"
pattern OBJF_CHIBIBO_KNOCKED = Sym "OBJF_CHIBIBO_KNOCKED"
pattern OBJF_PAKKUN1 = Sym "OBJF_PAKKUN1"
pattern OBJF_PAKKUN2 = Sym "OBJF_PAKKUN2"
pattern OBJF_NOKOBON1 = Sym "OBJF_NOKOBON1"
pattern OBJF_NOKOBON2 = Sym "OBJF_NOKOBON2"
pattern OBJF_NOKOBON_BOMB1 = Sym "OBJF_NOKOBON_BOMB1"
pattern OBJF_NOKOBON_KNOCKED = Sym "OBJF_NOKOBON_KNOCKED"
pattern OBJF_UNUSED_0A = Sym "OBJF_UNUSED_0A"
pattern OBJF_UNUSED_0B = Sym "OBJF_UNUSED_0B"
pattern OBJF_UNUSED_0C = Sym "OBJF_UNUSED_0C"
pattern OBJF_UNUSED_0D = Sym "OBJF_UNUSED_0D"
pattern OBJF_NOKOBON_BOMB2 = Sym "OBJF_NOKOBON_BOMB2"
pattern OBJF_BLAST1 = Sym "OBJF_BLAST1"
pattern OBJF_BLAST2 = Sym "OBJF_BLAST2"
pattern OBJF_UNUSED_11 = Sym "OBJF_UNUSED_11"
pattern OBJF_PLATFORM3 = Sym "OBJF_PLATFORM3"
pattern OBJF_TIMED_FALLER_2W = Sym "OBJF_TIMED_FALLER_2W"
pattern OBJF_PUFF1 = Sym "OBJF_PUFF1"
pattern OBJF_PUFF2 = Sym "OBJF_PUFF2"
pattern OBJF_MUSHROOM = Sym "OBJF_MUSHROOM"
pattern OBJF_HEART = Sym "OBJF_HEART"
pattern OBJF_UNUSED_18 = Sym "OBJF_UNUSED_18"
pattern OBJF_STAR = Sym "OBJF_STAR"
pattern OBJF_FLOWER1 = Sym "OBJF_FLOWER1"
pattern OBJF_FLOWER2 = Sym "OBJF_FLOWER2"
pattern OBJF_UNUSED_1C = Sym "OBJF_UNUSED_1C"
pattern OBJF_UNUSED_1D = Sym "OBJF_UNUSED_1D"
pattern OBJF_UNUSED_1E = Sym "OBJF_UNUSED_1E"
pattern OBJF_INVISIBLE = Sym "OBJF_INVISIBLE"
pattern OBJF_DROP_HAZARD = Sym "OBJF_DROP_HAZARD"
pattern OBJF_FALL_PLATFORM = Sym "OBJF_FALL_PLATFORM"
pattern OBJF_PLATFORM2 = Sym "OBJF_PLATFORM2"
pattern OBJF_BATADON1 = Sym "OBJF_BATADON1"
pattern OBJF_BATADON2 = Sym "OBJF_BATADON2"
pattern OBJF_BATADON3 = Sym "OBJF_BATADON3"
pattern OBJF_BATADON_STOMPED = Sym "OBJF_BATADON_STOMPED"
pattern OBJF_BATADON_KNOCKED = Sym "OBJF_BATADON_KNOCKED"
pattern OBJF_WORLD_HOPPER1 = Sym "OBJF_WORLD_HOPPER1"
pattern OBJF_WORLD_HOPPER2 = Sym "OBJF_WORLD_HOPPER2"
pattern OBJF_WORLD_SHOOTER1 = Sym "OBJF_WORLD_SHOOTER1"
pattern OBJF_WORLD_SHOOTER2 = Sym "OBJF_WORLD_SHOOTER2"
pattern OBJF_WORLD_HOPPER_STOMPED = Sym "OBJF_WORLD_HOPPER_STOMPED"
pattern OBJF_FLY_KNOCKED = Sym "OBJF_FLY_KNOCKED"
pattern OBJF_WORLD_SHOOTER_STOMPED = Sym "OBJF_WORLD_SHOOTER_STOMPED"
pattern OBJF_GAO_KNOCKED = Sym "OBJF_GAO_KNOCKED"
pattern OBJF_BUNBUN = Sym "OBJF_BUNBUN"
pattern OBJF_WORLD_FLYER = Sym "OBJF_WORLD_FLYER"
pattern OBJF_WORLD_DROPPER1 = Sym "OBJF_WORLD_DROPPER1"
pattern OBJF_WORLD_DROPPER2 = Sym "OBJF_WORLD_DROPPER2"
pattern OBJF_BUNBUN_STOMPED = Sym "OBJF_BUNBUN_STOMPED"
pattern OBJF_BUNBUN_KNOCKED = Sym "OBJF_BUNBUN_KNOCKED"
pattern OBJF_MEKABON_STOMPED = Sym "OBJF_MEKABON_STOMPED"
pattern OBJF_MEKABON_KNOCKED = Sym "OBJF_MEKABON_KNOCKED"
pattern OBJF_UNUSED_38 = Sym "OBJF_UNUSED_38"
pattern OBJF_UNUSED_39 = Sym "OBJF_UNUSED_39"
pattern OBJF_UNUSED_3A = Sym "OBJF_UNUSED_3A"
pattern OBJF_UNUSED_3B = Sym "OBJF_UNUSED_3B"
pattern OBJF_UNUSED_3C = Sym "OBJF_UNUSED_3C"
pattern OBJF_UNUSED_3D = Sym "OBJF_UNUSED_3D"
pattern OBJF_MEKABON_HEAD = Sym "OBJF_MEKABON_HEAD"
pattern OBJF_UNUSED_3F = Sym "OBJF_UNUSED_3F"
pattern OBJF_MEKABON_HEADLESS = Sym "OBJF_MEKABON_HEADLESS"
pattern OBJF_UNUSED_41 = Sym "OBJF_UNUSED_41"
pattern OBJF_HONEN1 = Sym "OBJF_HONEN1"
pattern OBJF_HONEN2 = Sym "OBJF_HONEN2"
pattern OBJF_BUNBUN_ARROW = Sym "OBJF_BUNBUN_ARROW"
pattern OBJF_SHOT = Sym "OBJF_SHOT"
pattern OBJF_SHOT_TURNED = Sym "OBJF_SHOT_TURNED"
pattern OBJF_GANCHAN = Sym "OBJF_GANCHAN"
pattern OBJF_KING_TOTOMESU1 = Sym "OBJF_KING_TOTOMESU1"
pattern OBJF_KING_TOTOMESU2 = Sym "OBJF_KING_TOTOMESU2"
pattern OBJF_TOTOMESU_FIRE1 = Sym "OBJF_TOTOMESU_FIRE1"
pattern OBJF_TOTOMESU_FIRE2 = Sym "OBJF_TOTOMESU_FIRE2"
pattern OBJF_TAMAO1 = Sym "OBJF_TAMAO1"
pattern OBJF_TAMAO2 = Sym "OBJF_TAMAO2"
pattern OBJF_DRAGONZAMASU1 = Sym "OBJF_DRAGONZAMASU1"
pattern OBJF_DRAGONZAMASU2 = Sym "OBJF_DRAGONZAMASU2"
pattern OBJF_UNUSED_50 = Sym "OBJF_UNUSED_50"
pattern OBJF_GIRA_LAUNCHER = Sym "OBJF_GIRA_LAUNCHER"
pattern OBJF_GIRA1 = Sym "OBJF_GIRA1"
pattern OBJF_GIRA2 = Sym "OBJF_GIRA2"
pattern OBJF_HIYOIHOI1 = Sym "OBJF_HIYOIHOI1"
pattern OBJF_HIYOIHOI2 = Sym "OBJF_HIYOIHOI2"
pattern OBJF_POMPON_FLOWER1 = Sym "OBJF_POMPON_FLOWER1"
pattern OBJF_POMPON_FLOWER2 = Sym "OBJF_POMPON_FLOWER2"
pattern OBJF_UNUSED_58 = Sym "OBJF_UNUSED_58"
pattern OBJF_UNUSED_59 = Sym "OBJF_UNUSED_59"
pattern OBJF_UNUSED_5A = Sym "OBJF_UNUSED_5A"
pattern OBJF_UNUSED_5B = Sym "OBJF_UNUSED_5B"
pattern OBJF_UNUSED_5C = Sym "OBJF_UNUSED_5C"
pattern OBJF_UNUSED_5D = Sym "OBJF_UNUSED_5D"
pattern OBJF_UNUSED_5E = Sym "OBJF_UNUSED_5E"
pattern OBJF_PAKKUN_UPSIDE_DOWN1 = Sym "OBJF_PAKKUN_UPSIDE_DOWN1"
pattern OBJF_PAKKUN_UPSIDE_DOWN2 = Sym "OBJF_PAKKUN_UPSIDE_DOWN2"
pattern OBJF_CHIKAKO1 = Sym "OBJF_CHIKAKO1"
pattern OBJF_CHIKAKO2 = Sym "OBJF_CHIKAKO2"
pattern OBJF_TATANGA = Sym "OBJF_TATANGA"
pattern OBJF_TATANGA_SHOT_START = Sym "OBJF_TATANGA_SHOT_START"
pattern OBJF_STOMPING_FIST = Sym "OBJF_STOMPING_FIST"
pattern OBJF_BIOKINTON1 = Sym "OBJF_BIOKINTON1"
pattern OBJF_BIOKINTON2 = Sym "OBJF_BIOKINTON2"
pattern OBJF_LIFT = Sym "OBJF_LIFT"

objectFramesInc :: Include
objectFramesInc = include "object_frames.inc" $ do
    -- The sprite tiles from $A0 up are loaded for each world, so the WORLD_* pictures show a different object in each of them.
    -- UNUSED_*: no script shows the picture.

    equ OBJF_CHIBIBO1              0x00
    equ OBJF_CHIBIBO2              0x01
    equ OBJF_CHIBIBO_FLAT          0x02
    equ OBJF_CHIBIBO_KNOCKED       0x03
    equ OBJF_PAKKUN1               0x04
    equ OBJF_PAKKUN2               0x05
    equ OBJF_NOKOBON1              0x06
    equ OBJF_NOKOBON2              0x07
    equ OBJF_NOKOBON_BOMB1         0x08
    equ OBJF_NOKOBON_KNOCKED       0x09
    equ OBJF_UNUSED_0A             0x0A
    equ OBJF_UNUSED_0B             0x0B
    equ OBJF_UNUSED_0C             0x0C
    equ OBJF_UNUSED_0D             0x0D
    equ OBJF_NOKOBON_BOMB2         0x0E
    equ OBJF_BLAST1                0x0F
    equ OBJF_BLAST2                0x10
    equ OBJF_UNUSED_11             0x11
    equ OBJF_PLATFORM3             0x12
    equ OBJF_TIMED_FALLER_2W       0x13
    equ OBJF_PUFF1                 0x14 -- object vanishing
    equ OBJF_PUFF2                 0x15
    equ OBJF_MUSHROOM              0x16
    equ OBJF_HEART                 0x17
    equ OBJF_UNUSED_18             0x18
    equ OBJF_STAR                  0x19
    equ OBJF_FLOWER1               0x1A
    equ OBJF_FLOWER2               0x1B
    equ OBJF_UNUSED_1C             0x1C
    equ OBJF_UNUSED_1D             0x1D
    equ OBJF_UNUSED_1E             0x1E
    equ OBJF_INVISIBLE             0x1F -- tile $FE, blank
    equ OBJF_DROP_HAZARD           0x20
    equ OBJF_FALL_PLATFORM         0x21
    equ OBJF_PLATFORM2             0x22
    equ OBJF_BATADON1              0x23
    equ OBJF_BATADON2              0x24
    equ OBJF_BATADON3              0x25
    equ OBJF_BATADON_STOMPED       0x26
    equ OBJF_BATADON_KNOCKED       0x27
    equ OBJF_WORLD_HOPPER1         0x28 -- Fly, Gunion, Pionpi
    equ OBJF_WORLD_HOPPER2         0x29
    equ OBJF_WORLD_SHOOTER1        0x2A -- Gao, Yurarin, Yurarin Boo, Tokotoko
    equ OBJF_WORLD_SHOOTER2        0x2B
    equ OBJF_WORLD_HOPPER_STOMPED  0x2C -- stomped Fly and Pionpi; Torion
    equ OBJF_FLY_KNOCKED           0x2D
    equ OBJF_WORLD_SHOOTER_STOMPED 0x2E -- stomped Gao and Tokotoko; Torion
    equ OBJF_GAO_KNOCKED           0x2F
    equ OBJF_BUNBUN                0x30
    equ OBJF_WORLD_FLYER           0x31 -- Bunbun, Ganchan, Roketon
    equ OBJF_WORLD_DROPPER1        0x32 -- Mekabon, Suu, Chicken
    equ OBJF_WORLD_DROPPER2        0x33
    equ OBJF_BUNBUN_STOMPED        0x34
    equ OBJF_BUNBUN_KNOCKED        0x35
    equ OBJF_MEKABON_STOMPED       0x36
    equ OBJF_MEKABON_KNOCKED       0x37
    equ OBJF_UNUSED_38             0x38
    equ OBJF_UNUSED_39             0x39
    equ OBJF_UNUSED_3A             0x3A
    equ OBJF_UNUSED_3B             0x3B
    equ OBJF_UNUSED_3C             0x3C
    equ OBJF_UNUSED_3D             0x3D
    equ OBJF_MEKABON_HEAD          0x3E
    equ OBJF_UNUSED_3F             0x3F
    equ OBJF_MEKABON_HEADLESS      0x40
    equ OBJF_UNUSED_41             0x41
    equ OBJF_HONEN1                0x42
    equ OBJF_HONEN2                0x43
    equ OBJF_BUNBUN_ARROW          0x44
    equ OBJF_SHOT                  0x45
    equ OBJF_SHOT_TURNED           0x46
    equ OBJF_GANCHAN               0x47
    equ OBJF_KING_TOTOMESU1        0x48
    equ OBJF_KING_TOTOMESU2        0x49
    equ OBJF_TOTOMESU_FIRE1        0x4A
    equ OBJF_TOTOMESU_FIRE2        0x4B
    equ OBJF_TAMAO1                0x4C
    equ OBJF_TAMAO2                0x4D
    equ OBJF_DRAGONZAMASU1         0x4E
    equ OBJF_DRAGONZAMASU2         0x4F
    equ OBJF_UNUSED_50             0x50
    equ OBJF_GIRA_LAUNCHER         0x51
    equ OBJF_GIRA1                 0x52
    equ OBJF_GIRA2                 0x53
    equ OBJF_HIYOIHOI1             0x54
    equ OBJF_HIYOIHOI2             0x55
    equ OBJF_POMPON_FLOWER1        0x56
    equ OBJF_POMPON_FLOWER2        0x57
    equ OBJF_UNUSED_58             0x58
    equ OBJF_UNUSED_59             0x59
    equ OBJF_UNUSED_5A             0x5A
    equ OBJF_UNUSED_5B             0x5B
    equ OBJF_UNUSED_5C             0x5C
    equ OBJF_UNUSED_5D             0x5D
    equ OBJF_UNUSED_5E             0x5E
    equ OBJF_PAKKUN_UPSIDE_DOWN1   0x5F
    equ OBJF_PAKKUN_UPSIDE_DOWN2   0x60
    equ OBJF_CHIKAKO1              0x61
    equ OBJF_CHIKAKO2              0x62
    equ OBJF_TATANGA               0x63
    equ OBJF_TATANGA_SHOT_START    0x64
    equ OBJF_STOMPING_FIST         0x65
    equ OBJF_BIOKINTON1            0x66
    equ OBJF_BIOKINTON2            0x67
    equ OBJF_LIFT                  0x68
