{-# LANGUAGE PatternSynonyms #-}

-- The names of the labels that one module defines and others use. A label used only inside its module is declared
-- at the top of that module. To add a routine: `label Name` where it starts, and its name here or there.
module Game.Labels where

import SM83

-- audio/driver
pattern SoundUpdateEntry = Sym "SoundUpdateEntry"
pattern SoundResetEntry = Sym "SoundResetEntry"

-- audio/sequencer
pattern SeqTick = Sym "SeqTick"

-- audio/sfx_common
pattern SfxStartTable = Sym "SfxStartTable"
pattern SfxContinueTable = Sym "SfxContinueTable"
pattern NoiseStartTable = Sym "NoiseStartTable"
pattern NoiseContinueTable = Sym "NoiseContinueTable"
pattern NoiseEnd = Sym "NoiseEnd"
pattern EffectStart = Sym "EffectStart"
pattern EffectStart_Ch1 = Sym "EffectStart_Ch1"
pattern EffectStart_Ch2 = Sym "EffectStart_Ch2"
pattern EffectStart_Ch3 = Sym "EffectStart_Ch3"
pattern EffectTableWord = Sym "EffectTableWord"
pattern TableWord = Sym "TableWord"
pattern EffectTick = Sym "EffectTick"
pattern LoadWaveRam = Sym "LoadWaveRam"

-- audio/sfx_noise
pattern NoiseExplode_Start = Sym "NoiseExplode_Start"
pattern NoiseRefused = Sym "NoiseRefused"
pattern NoiseBlink_Start = Sym "NoiseBlink_Start"
pattern NoiseBlink_Continue = Sym "NoiseBlink_Continue"
pattern NoiseEnemyFire_Start = Sym "NoiseEnemyFire_Start"
pattern NoiseBreak_Regs = Sym "NoiseBreak_Regs"

-- audio/sfx_square
pattern SfxTally_Start = Sym "SfxTally_Start"
pattern SfxLaunch_Start = Sym "SfxLaunch_Start"
pattern SfxJump_Start = Sym "SfxJump_Start"
pattern SfxJump_Continue = Sym "SfxJump_Continue"
pattern SfxFire_Start = Sym "SfxFire_Start"
pattern SfxOneShot_Continue = Sym "SfxOneShot_Continue"
pattern SfxCoin_Start = Sym "SfxCoin_Start"
pattern SfxCoin_Continue = Sym "SfxCoin_Continue"
pattern SfxStomp_Start = Sym "SfxStomp_Start"
pattern SfxStomp_Continue = Sym "SfxStomp_Continue"
pattern SfxItemOut_Start = Sym "SfxItemOut_Start"
pattern SfxPowerUp_Start = Sym "SfxPowerUp_Start"
pattern SfxRise_Continue = Sym "SfxRise_Continue"
pattern SfxBump_Start = Sym "SfxBump_Start"
pattern SfxPowerDown_Start = Sym "SfxPowerDown_Start"
pattern SfxPowerDown_Continue = Sym "SfxPowerDown_Continue"
pattern SfxExtraLife_Start = Sym "SfxExtraLife_Start"
pattern SfxExtraLife_Continue = Sym "SfxExtraLife_Continue"

-- audio/songs
pattern SoundReset = Sym "SoundReset"
pattern SilenceChannels = Sym "SilenceChannels"
pattern Channel1EffectDispatch = Sym "Channel1EffectDispatch"
pattern NoiseEffectDispatch = Sym "NoiseEffectDispatch"
pattern SongRequest = Sym "SongRequest"
pattern StereoStep = Sym "StereoStep"
pattern CopyWordAtPointer = Sym "CopyWordAtPointer"

-- audio/tables
pattern PitchModTable = Sym "PitchModTable"
pattern NoteFrequencyTable = Sym "NoteFrequencyTable"
pattern NoiseTable = Sym "NoiseTable"
pattern WaveTriangle = Sym "WaveTriangle"
pattern WaveRounded = Sym "WaveRounded"
pattern WaveSfx = Sym "WaveSfx"

-- bonus/game
pattern BonusSetupEntry = Sym "BonusSetupEntry"
pattern BonusSelectEntry = Sym "BonusSelectEntry"
pattern BonusWalkEntry = Sym "BonusWalkEntry"
pattern BonusLadderDownEntry = Sym "BonusLadderDownEntry"
pattern BonusLadderUpEntry = Sym "BonusLadderUpEntry"
pattern BonusPrizeEntry = Sym "BonusPrizeEntry"

-- bonus/prize
pattern BonusPrize = Sym "BonusPrize"

-- bonus/screen
pattern BonusClearScreen = Sym "BonusClearScreen"
pattern BonusDrawScreen = Sym "BonusDrawScreen"
pattern BonusDrawLadder = Sym "BonusDrawLadder"

-- ending/credits
pattern EndingCreditsPage = Sym "EndingCreditsPage"
pattern EndingCreditsIn = Sym "EndingCreditsIn"
pattern EndingCreditsHold = Sym "EndingCreditsHold"
pattern EndingCreditsOut = Sym "EndingCreditsOut"
pattern EndingRocketLeaves = Sym "EndingRocketLeaves"
pattern EndingLast = Sym "EndingLast"
pattern ReturnToTitle = Sym "ReturnToTitle"
pattern EndingCommon = Sym "EndingCommon"
pattern CreditsText = Sym "CreditsText"

-- ending/ending
pattern WorldEndWalkOff = Sym "WorldEndWalkOff"
pattern EndingDissolve = Sym "EndingDissolve"
pattern EndingSetup = Sym "EndingSetup"
pattern EndingText1 = Sym "EndingText1"
pattern EndingText2Walk = Sym "EndingText2Walk"
pattern EndingRise = Sym "EndingRise"
pattern EndingText3 = Sym "EndingText3"
pattern EndingRocketArrives = Sym "EndingRocketArrives"
pattern EndingBoardRocket = Sym "EndingBoardRocket"
pattern EndingLiftOff = Sym "EndingLiftOff"
pattern EndingFlight = Sym "EndingFlight"
pattern EndingAnimateRocket = Sym "EndingAnimateRocket"
pattern EndingScrollAway = Sym "EndingScrollAway"
pattern DriftClouds = Sym "DriftClouds"

-- ending/world_end
pattern WorldEndEntry = Sym "WorldEndEntry"
pattern NextLevelWorld1Tiles = Sym "NextLevelWorld1Tiles"
pattern BonusExit = Sym "BonusExit"
pattern WorldEndWait = Sym "WorldEndWait"
pattern WorldEndFindGate = Sym "WorldEndFindGate"
pattern WorldEndOpenGate = Sym "WorldEndOpenGate"
pattern WorldEndUnlock = Sym "WorldEndUnlock"
pattern WorldEndWalkIn = Sym "WorldEndWalkIn"
pattern WalkRight = Sym "WalkRight"
pattern WorldEndRoom = Sym "WorldEndRoom"
pattern PlaceRoomActors = Sym "PlaceRoomActors"
pattern WorldEndScroll = Sym "WorldEndScroll"
pattern WorldEndApproach = Sym "WorldEndApproach"
pattern WorldEndMessage = Sym "WorldEndMessage"
pattern TextPrinter = Sym "TextPrinter"
pattern WorldEndBlink = Sym "WorldEndBlink"

-- hud/coins
pattern AddCoin = Sym "AddCoin"
pattern DrawCoins = Sym "DrawCoins"

-- hud/lives
pattern UpdateLives = Sym "UpdateLives"
pattern DrawLives = Sym "DrawLives"

-- hud/popups
pattern ShowPoints = Sym "ShowPoints"

-- hud/score
pattern AddScore = Sym "AddScore"
pattern ShowScore = Sym "ShowScore"
pattern PrintBCD6 = Sym "PrintBCD6"

-- hud/status_bar
pattern StatusBarRows = Sym "StatusBarRows"
pattern WorldTilePatch = Sym "WorldTilePatch"

-- level/column_decoder
pattern DecodeNextColumn = Sym "DecodeNextColumn"
pattern DecodeColumn = Sym "DecodeColumn"
pattern CopyColumnToTileMap = Sym "CopyColumnToTileMap"

-- level/game_over
pattern GameOver = Sym "GameOver"
pattern GameOverWait = Sym "GameOverWait"

-- level/in_level
pattern InLevel = Sym "InLevel"
pattern UnusedState3D = Sym "UnusedState3D"

-- level/level_end
pattern LevelEndWait = Sym "LevelEndWait"
pattern TimeBonus = Sym "TimeBonus"
pattern LevelEndChoice = Sym "LevelEndChoice"
pattern LevelEndTouch = Sym "LevelEndTouch"

-- level/music
pattern LevelMusic = Sym "LevelMusic"

-- level/next_level
pattern NextLevel = Sym "NextLevel"
pattern MapWorldBank = Sym "MapWorldBank"
pattern NextLevelDone = Sym "NextLevelDone"

-- level/restart
pattern RestartWait = Sym "RestartWait"
pattern RestartLevel = Sym "RestartLevel"

-- level/side_tables
pattern PipeEntranceLookup = Sym "PipeEntranceLookup"
pattern PipeEntranceStore = Sym "PipeEntranceStore"
pattern BlockLookup = Sym "BlockLookup"

-- level/start_draw
pattern LevelStartDraw = Sym "LevelStartDraw"
pattern DrawLevelStart = Sym "DrawLevelStart"
pattern PlayerTemplate = Sym "PlayerTemplate"

-- level/tables
pattern LevelScreensTable_Bank2 = Sym "LevelScreensTable_Bank2"
pattern EnemyListTable_Bank2 = Sym "EnemyListTable_Bank2"
pattern PipeTable = Sym "PipeTable"
pattern BlockTable = Sym "BlockTable"

-- level/tile_animation
pattern AnimateTile = Sym "AnimateTile"
pattern AnimTileLevelFlags = Sym "AnimTileLevelFlags"

-- level/timer
pattern LevelTimerAndPopups = Sym "LevelTimerAndPopups"
pattern TimeUpMessage = Sym "TimeUpMessage"
pattern TimeUpWait = Sym "TimeUpWait"

-- objects/data/behaviour
pattern ObjEventTable = Sym "ObjEventTable"
pattern ObjTypeTable = Sym "ObjTypeTable"
pattern ObjScriptTable = Sym "ObjScriptTable"

-- objects/data/scripts
pattern ObjScript_Chibibo = Sym "ObjScript_Chibibo"
pattern ObjScript_ChibiboFlat = Sym "ObjScript_ChibiboFlat"
pattern ObjScript_Pakkun = Sym "ObjScript_Pakkun"
pattern ObjScript_GanchanSpawner = Sym "ObjScript_GanchanSpawner"
pattern ObjScript_Nokobon = Sym "ObjScript_Nokobon"
pattern ObjScript_NokobonBomb = Sym "ObjScript_NokobonBomb"
pattern ObjScript_StompingFist = Sym "ObjScript_StompingFist"
pattern ObjScript_LiftRiseIn = Sym "ObjScript_LiftRiseIn"
pattern ObjScript_KingTotomesu = Sym "ObjScript_KingTotomesu"
pattern ObjScript_PomponFlower = Sym "ObjScript_PomponFlower"
pattern ObjScript_Platform3Vertical = Sym "ObjScript_Platform3Vertical"
pattern ObjScript_Platform3Horizontal = Sym "ObjScript_Platform3Horizontal"
pattern ObjScript_TimedFaller2w = Sym "ObjScript_TimedFaller2w"
pattern ObjScript_KnockedOff = Sym "ObjScript_KnockedOff"
pattern ObjScript_Fly = Sym "ObjScript_Fly"
pattern ObjScript_FlyStomped = Sym "ObjScript_FlyStomped"
pattern ObjScript_Honen = Sym "ObjScript_Honen"
pattern ObjScript_ChibiboKnocked = Sym "ObjScript_ChibiboKnocked"
pattern ObjScript_NokobonKnocked = Sym "ObjScript_NokobonKnocked"
pattern ObjScript_LiftIdle = Sym "ObjScript_LiftIdle"
pattern ObjScript_LiftRising = Sym "ObjScript_LiftRising"
pattern ObjScript_FlyKnocked = Sym "ObjScript_FlyKnocked"
pattern ObjScript_Mekabon = Sym "ObjScript_Mekabon"
pattern ObjScript_MekabonHead = Sym "ObjScript_MekabonHead"
pattern ObjScript_MekabonHeadless = Sym "ObjScript_MekabonHeadless"
pattern ObjScript_MekabonKnocked = Sym "ObjScript_MekabonKnocked"
pattern ObjScript_Dragonzamasu = Sym "ObjScript_Dragonzamasu"
pattern ObjScript_TotomesuFireStart = Sym "ObjScript_TotomesuFireStart"
pattern ObjScript_MekabonStomped = Sym "ObjScript_MekabonStomped"
pattern ObjScript_Yurarin = Sym "ObjScript_Yurarin"
pattern ObjScript_TotomesuFire = Sym "ObjScript_TotomesuFire"
pattern ObjScript_ShotLeftStart = Sym "ObjScript_ShotLeftStart"
pattern ObjScript_Gunion = Sym "ObjScript_Gunion"
pattern ObjScript_GunionBurst = Sym "ObjScript_GunionBurst"
pattern ObjScript_GunionHalf = Sym "ObjScript_GunionHalf"
pattern ObjScript_AimedShot = Sym "ObjScript_AimedShot"
pattern ObjScript_YurarinBoo = Sym "ObjScript_YurarinBoo"
pattern ObjScript_Suu = Sym "ObjScript_Suu"
pattern ObjScript_Null = Sym "ObjScript_Null"
pattern ObjScript_Vanish = Sym "ObjScript_Vanish"
pattern ObjScript_MushroomOut = Sym "ObjScript_MushroomOut"
pattern ObjScript_Mushroom = Sym "ObjScript_Mushroom"
pattern ObjScript_HeartOut = Sym "ObjScript_HeartOut"
pattern ObjScript_Heart = Sym "ObjScript_Heart"
pattern ObjScript_StarOut = Sym "ObjScript_StarOut"
pattern ObjScript_FlowerOut = Sym "ObjScript_FlowerOut"
pattern ObjScript_Flower = Sym "ObjScript_Flower"
pattern ObjScript_TorionGroup = Sym "ObjScript_TorionGroup"
pattern ObjScript_Torion = Sym "ObjScript_Torion"
pattern ObjScript_Tokotoko = Sym "ObjScript_Tokotoko"
pattern ObjScript_Hiyoihoi = Sym "ObjScript_Hiyoihoi"
pattern ObjScript_GanchanThrown = Sym "ObjScript_GanchanThrown"
pattern ObjScript_Star = Sym "ObjScript_Star"
pattern ObjScript_DropHazard = Sym "ObjScript_DropHazard"
pattern ObjScript_FallPlatformIdle = Sym "ObjScript_FallPlatformIdle"
pattern ObjScript_FallPlatform = Sym "ObjScript_FallPlatform"
pattern ObjScript_Platform3DiagDown = Sym "ObjScript_Platform3DiagDown"
pattern ObjScript_Platform3DiagUp = Sym "ObjScript_Platform3DiagUp"
pattern ObjScript_Platform2Vertical = Sym "ObjScript_Platform2Vertical"
pattern ObjScript_Platform2Horizontal = Sym "ObjScript_Platform2Horizontal"
pattern ObjScript_Batadon = Sym "ObjScript_Batadon"
pattern ObjScript_BatadonStomped = Sym "ObjScript_BatadonStomped"
pattern ObjScript_BatadonKnocked = Sym "ObjScript_BatadonKnocked"
pattern ObjScript_Gao = Sym "ObjScript_Gao"
pattern ObjScript_GaoStomped = Sym "ObjScript_GaoStomped"
pattern ObjScript_GaoKnocked = Sym "ObjScript_GaoKnocked"
pattern ObjScript_Bunbun = Sym "ObjScript_Bunbun"
pattern ObjScript_BunbunStomped = Sym "ObjScript_BunbunStomped"
pattern ObjScript_BunbunKnocked = Sym "ObjScript_BunbunKnocked"
pattern ObjScript_BunbunArrow = Sym "ObjScript_BunbunArrow"
pattern ObjScript_Blast = Sym "ObjScript_Blast"
pattern ObjScript_Ganchan = Sym "ObjScript_Ganchan"
pattern ObjScript_Tamao = Sym "ObjScript_Tamao"
pattern ObjScript_GiraLauncher = Sym "ObjScript_GiraLauncher"
pattern ObjScript_GiraStart = Sym "ObjScript_GiraStart"
pattern ObjScript_Gira = Sym "ObjScript_Gira"
pattern ObjScript_RidePlatformIdle = Sym "ObjScript_RidePlatformIdle"
pattern ObjScript_RidePlatformUp = Sym "ObjScript_RidePlatformUp"
pattern ObjScript_RidePlatformRight = Sym "ObjScript_RidePlatformRight"
pattern ObjScript_Explosion = Sym "ObjScript_Explosion"
pattern ObjScript_RoketonShotStart = Sym "ObjScript_RoketonShotStart"
pattern ObjScript_PomponPollen = Sym "ObjScript_PomponPollen"
pattern ObjScript_Roketon = Sym "ObjScript_Roketon"
pattern ObjScript_Chicken = Sym "ObjScript_Chicken"
pattern ObjScript_OrbitingFire = Sym "ObjScript_OrbitingFire"
pattern ObjScript_PakkunUpsideDown = Sym "ObjScript_PakkunUpsideDown"
pattern ObjScript_Pionpi = Sym "ObjScript_Pionpi"
pattern ObjScript_PionpiStunned = Sym "ObjScript_PionpiStunned"
pattern ObjScript_ShotLeft = Sym "ObjScript_ShotLeft"
pattern ObjScript_Chikako = Sym "ObjScript_Chikako"
pattern ObjScript_DiagShot = Sym "ObjScript_DiagShot"
pattern ObjScript_TatangaArrival = Sym "ObjScript_TatangaArrival"
pattern ObjScript_TatangaShotStart = Sym "ObjScript_TatangaShotStart"
pattern ObjScript_TatangaShotUp = Sym "ObjScript_TatangaShotUp"
pattern ObjScript_TatangaShotLevel = Sym "ObjScript_TatangaShotLevel"
pattern ObjScript_TatangaShotDown = Sym "ObjScript_TatangaShotDown"
pattern ObjScript_Tatanga = Sym "ObjScript_Tatanga"
pattern ObjScript_Biokinton = Sym "ObjScript_Biokinton"
pattern ObjScript_BiokintonBreak = Sym "ObjScript_BiokintonBreak"

-- objects/data/sprite_tables
pattern ObjSpriteTable = Sym "ObjSpriteTable"
pattern ObjSpriteTableLeft = Sym "ObjSpriteTableLeft"

-- objects/data/sprites
pattern ObjSprite_Chibibo1 = Sym "ObjSprite_Chibibo1"
pattern ObjSprite_Chibibo2 = Sym "ObjSprite_Chibibo2"
pattern ObjSprite_ChibiboFlat = Sym "ObjSprite_ChibiboFlat"
pattern ObjSprite_ChibiboKnocked = Sym "ObjSprite_ChibiboKnocked"
pattern ObjSprite_Pakkun1 = Sym "ObjSprite_Pakkun1"
pattern ObjSprite_Pakkun2 = Sym "ObjSprite_Pakkun2"
pattern ObjSprite_Nokobon1_Left = Sym "ObjSprite_Nokobon1_Left"
pattern ObjSprite_Nokobon2_Left = Sym "ObjSprite_Nokobon2_Left"
pattern ObjSprite_Nokobon1 = Sym "ObjSprite_Nokobon1"
pattern ObjSprite_Nokobon2 = Sym "ObjSprite_Nokobon2"
pattern ObjSprite_NokobonBomb1 = Sym "ObjSprite_NokobonBomb1"
pattern ObjSprite_NokobonKnocked = Sym "ObjSprite_NokobonKnocked"
pattern ObjSprite_Unused0A = Sym "ObjSprite_Unused0A"
pattern ObjSprite_Unused0B = Sym "ObjSprite_Unused0B"
pattern ObjSprite_Unused0A_Left = Sym "ObjSprite_Unused0A_Left"
pattern ObjSprite_Unused0B_Left = Sym "ObjSprite_Unused0B_Left"
pattern ObjSprite_Unused0C = Sym "ObjSprite_Unused0C"
pattern ObjSprite_Unused0C_Left = Sym "ObjSprite_Unused0C_Left"
pattern ObjSprite_Unused0D = Sym "ObjSprite_Unused0D"
pattern ObjSprite_NokobonBomb2 = Sym "ObjSprite_NokobonBomb2"
pattern ObjSprite_Blast1 = Sym "ObjSprite_Blast1"
pattern ObjSprite_Blast2 = Sym "ObjSprite_Blast2"
pattern ObjSprite_Platform3 = Sym "ObjSprite_Platform3"
pattern ObjSprite_TimedFaller2w = Sym "ObjSprite_TimedFaller2w"
pattern ObjSprite_Puff1 = Sym "ObjSprite_Puff1"
pattern ObjSprite_Puff2 = Sym "ObjSprite_Puff2"
pattern ObjSprite_Mushroom = Sym "ObjSprite_Mushroom"
pattern ObjSprite_Heart = Sym "ObjSprite_Heart"
pattern ObjSprite_Unused18 = Sym "ObjSprite_Unused18"
pattern ObjSprite_Star = Sym "ObjSprite_Star"
pattern ObjSprite_Flower1 = Sym "ObjSprite_Flower1"
pattern ObjSprite_Flower2 = Sym "ObjSprite_Flower2"
pattern ObjSprite_Unused1C = Sym "ObjSprite_Unused1C"
pattern ObjSprite_Unused1D = Sym "ObjSprite_Unused1D"
pattern ObjSprite_Unused1E = Sym "ObjSprite_Unused1E"
pattern ObjSprite_Invisible = Sym "ObjSprite_Invisible"
pattern ObjSprite_DropHazard = Sym "ObjSprite_DropHazard"
pattern ObjSprite_FallPlatform = Sym "ObjSprite_FallPlatform"
pattern ObjSprite_Platform2 = Sym "ObjSprite_Platform2"
pattern ObjSprite_WorldHopper1_Left = Sym "ObjSprite_WorldHopper1_Left"
pattern ObjSprite_WorldHopper1 = Sym "ObjSprite_WorldHopper1"
pattern ObjSprite_Ganchan = Sym "ObjSprite_Ganchan"
pattern ObjSprite_WorldHopper2_Left = Sym "ObjSprite_WorldHopper2_Left"
pattern ObjSprite_WorldHopper2 = Sym "ObjSprite_WorldHopper2"
pattern ObjSprite_WorldShooter1_Left = Sym "ObjSprite_WorldShooter1_Left"
pattern ObjSprite_WorldShooter1 = Sym "ObjSprite_WorldShooter1"
pattern ObjSprite_WorldShooter2_Left = Sym "ObjSprite_WorldShooter2_Left"
pattern ObjSprite_WorldShooter2 = Sym "ObjSprite_WorldShooter2"
pattern ObjSprite_WorldHopperStomped_Left = Sym "ObjSprite_WorldHopperStomped_Left"
pattern ObjSprite_WorldHopperStomped = Sym "ObjSprite_WorldHopperStomped"
pattern ObjSprite_FlyKnocked = Sym "ObjSprite_FlyKnocked"
pattern ObjSprite_WorldShooterStomped_Left = Sym "ObjSprite_WorldShooterStomped_Left"
pattern ObjSprite_WorldShooterStomped = Sym "ObjSprite_WorldShooterStomped"
pattern ObjSprite_GaoKnocked = Sym "ObjSprite_GaoKnocked"
pattern ObjSprite_Bunbun_Left = Sym "ObjSprite_Bunbun_Left"
pattern ObjSprite_Bunbun = Sym "ObjSprite_Bunbun"
pattern ObjSprite_WorldFlyer_Left = Sym "ObjSprite_WorldFlyer_Left"
pattern ObjSprite_WorldFlyer = Sym "ObjSprite_WorldFlyer"
pattern ObjSprite_WorldDropper1_Left = Sym "ObjSprite_WorldDropper1_Left"
pattern ObjSprite_WorldDropper1 = Sym "ObjSprite_WorldDropper1"
pattern ObjSprite_WorldDropper2_Left = Sym "ObjSprite_WorldDropper2_Left"
pattern ObjSprite_WorldDropper2 = Sym "ObjSprite_WorldDropper2"
pattern ObjSprite_BunbunStomped_Left = Sym "ObjSprite_BunbunStomped_Left"
pattern ObjSprite_BunbunStomped = Sym "ObjSprite_BunbunStomped"
pattern ObjSprite_BunbunKnocked = Sym "ObjSprite_BunbunKnocked"
pattern ObjSprite_MekabonStomped_Left = Sym "ObjSprite_MekabonStomped_Left"
pattern ObjSprite_MekabonStomped = Sym "ObjSprite_MekabonStomped"
pattern ObjSprite_MekabonKnocked = Sym "ObjSprite_MekabonKnocked"
pattern ObjSprite_Unused38 = Sym "ObjSprite_Unused38"
pattern ObjSprite_Unused39 = Sym "ObjSprite_Unused39"
pattern ObjSprite_Unused3A = Sym "ObjSprite_Unused3A"
pattern ObjSprite_Unused3B_Left = Sym "ObjSprite_Unused3B_Left"
pattern ObjSprite_Unused3B = Sym "ObjSprite_Unused3B"
pattern ObjSprite_Unused3C = Sym "ObjSprite_Unused3C"
pattern ObjSprite_Unused3D = Sym "ObjSprite_Unused3D"
pattern ObjSprite_MekabonHead = Sym "ObjSprite_MekabonHead"
pattern ObjSprite_Unused3F = Sym "ObjSprite_Unused3F"
pattern ObjSprite_MekabonHeadless = Sym "ObjSprite_MekabonHeadless"
pattern ObjSprite_Unused41 = Sym "ObjSprite_Unused41"
pattern ObjSprite_Honen1 = Sym "ObjSprite_Honen1"
pattern ObjSprite_Honen2 = Sym "ObjSprite_Honen2"
pattern ObjSprite_BunbunArrow = Sym "ObjSprite_BunbunArrow"
pattern ObjSprite_Shot = Sym "ObjSprite_Shot"
pattern ObjSprite_ShotTurned = Sym "ObjSprite_ShotTurned"
pattern ObjSprite_TotomesuFire1 = Sym "ObjSprite_TotomesuFire1"
pattern ObjSprite_TotomesuFire2 = Sym "ObjSprite_TotomesuFire2"
pattern ObjSprite_Unused50 = Sym "ObjSprite_Unused50"
pattern ObjSprite_Unused5A = Sym "ObjSprite_Unused5A"
pattern ObjSprite_Unused5C = Sym "ObjSprite_Unused5C"
pattern ObjSprite_Chikako1 = Sym "ObjSprite_Chikako1"
pattern ObjSprite_Chikako2 = Sym "ObjSprite_Chikako2"
pattern ObjSprite_TatangaShotStart = Sym "ObjSprite_TatangaShotStart"
pattern ObjSprite_Lift = Sym "ObjSprite_Lift"
pattern ObjSprite_Batadon1 = Sym "ObjSprite_Batadon1"
pattern ObjSprite_Batadon2 = Sym "ObjSprite_Batadon2"
pattern ObjSprite_Batadon3 = Sym "ObjSprite_Batadon3"
pattern ObjSprite_BatadonStomped = Sym "ObjSprite_BatadonStomped"
pattern ObjSprite_BatadonKnocked = Sym "ObjSprite_BatadonKnocked"
pattern ObjSprite_KingTotomesu1 = Sym "ObjSprite_KingTotomesu1"
pattern ObjSprite_KingTotomesu2 = Sym "ObjSprite_KingTotomesu2"
pattern ObjSprite_Tamao1 = Sym "ObjSprite_Tamao1"
pattern ObjSprite_Tamao2 = Sym "ObjSprite_Tamao2"
pattern ObjSprite_Dragonzamasu1 = Sym "ObjSprite_Dragonzamasu1"
pattern ObjSprite_Dragonzamasu2 = Sym "ObjSprite_Dragonzamasu2"
pattern ObjSprite_GiraLauncher = Sym "ObjSprite_GiraLauncher"
pattern ObjSprite_Gira1_Left = Sym "ObjSprite_Gira1_Left"
pattern ObjSprite_Gira2_Left = Sym "ObjSprite_Gira2_Left"
pattern ObjSprite_Gira1 = Sym "ObjSprite_Gira1"
pattern ObjSprite_Gira2 = Sym "ObjSprite_Gira2"
pattern ObjSprite_Hiyoihoi1 = Sym "ObjSprite_Hiyoihoi1"
pattern ObjSprite_Hiyoihoi2 = Sym "ObjSprite_Hiyoihoi2"
pattern ObjSprite_PomponFlower1 = Sym "ObjSprite_PomponFlower1"
pattern ObjSprite_PomponFlower2 = Sym "ObjSprite_PomponFlower2"
pattern ObjSprite_Unused5D = Sym "ObjSprite_Unused5D"
pattern ObjSprite_Unused5E = Sym "ObjSprite_Unused5E"
pattern ObjSprite_PakkunUpsideDown1 = Sym "ObjSprite_PakkunUpsideDown1"
pattern ObjSprite_PakkunUpsideDown2 = Sym "ObjSprite_PakkunUpsideDown2"
pattern ObjSprite_Tatanga = Sym "ObjSprite_Tatanga"
pattern ObjSprite_StompingFist = Sym "ObjSprite_StompingFist"
pattern ObjSprite_Biokinton1 = Sym "ObjSprite_Biokinton1"
pattern ObjSprite_Biokinton2 = Sym "ObjSprite_Biokinton2"

-- objects/draw
pattern DrawSlots = Sym "DrawSlots"

-- objects/events
pattern ObjectStomped = Sym "ObjectStomped"
pattern ObjectBumped = Sym "ObjectBumped"
pattern ObjectTouched = Sym "ObjectTouched"
pattern ObjectHitBySuperball = Sym "ObjectHitBySuperball"
pattern ObjectHitByVehicleShot = Sym "ObjectHitByVehicleShot"
pattern ObjectHitByStar = Sym "ObjectHitByStar"
pattern AllObjectsVanish = Sym "AllObjectsVanish"

-- objects/movement
pattern MoveObject = Sym "MoveObject"

-- objects/overlap
pattern Overlap = Sym "Overlap"

-- objects/placement
pattern LevelObjectsReset = Sym "LevelObjectsReset"
pattern EnemyListInit = Sym "EnemyListInit"
pattern ObjectsFrame = Sym "ObjectsFrame"

-- objects/script_vm
pattern RunObjects = Sym "RunObjects"

-- objects/slots
pattern ScrollObjects = Sym "ScrollObjects"
pattern InitObject = Sym "InitObject"
pattern LoadSlot = Sym "LoadSlot"
pattern LoadSlot_fromHL = Sym "LoadSlot_fromHL"
pattern SaveSlot = Sym "SaveSlot"
pattern SaveSlot_toHL = Sym "SaveSlot_toHL"

-- objects/spawn
pattern SpawnChild = Sym "SpawnChild"
pattern SpawnFromList = Sym "SpawnFromList"
pattern SpawnItem = Sym "SpawnItem"

-- objects/tile_probes
pattern ObjProbeLeft = Sym "ObjProbeLeft"
pattern ObjProbeRight = Sym "ObjProbeRight"
pattern ObjProbeBelow = Sym "ObjProbeBelow"
pattern ObjProbeBelowLeft = Sym "ObjProbeBelowLeft"
pattern ObjProbeBelowRight = Sym "ObjProbeBelowRight"
pattern ObjProbeAbove = Sym "ObjProbeAbove"

-- player/animation
pattern MovePlayer = Sym "MovePlayer"
pattern DrawPlayerRecords = Sym "DrawPlayerRecords"
pattern LandOnLevelEndTile = Sym "LandOnLevelEndTile"

-- player/blocks
pattern BumpHiddenBlock = Sym "BumpHiddenBlock"
pattern BumpDisguisedBlock = Sym "BumpDisguisedBlock"
pattern BumpMarkedBlock = Sym "BumpMarkedBlock"
pattern BumpPlainBlock = Sym "BumpPlainBlock"
pattern TakeCoinTile = Sym "TakeCoinTile"
pattern ApplyBlockRequest = Sym "ApplyBlockRequest"

-- player/bump_under_object
pattern BumpUnderObjects = Sym "BumpUnderObjects"

-- player/buttons
pattern PlayerButtons = Sym "PlayerButtons"

-- player/contact
pattern PlayerContact = Sym "PlayerContact"
pattern LosePower = Sym "LosePower"
pattern PlayerDies = Sym "PlayerDies"
pattern PointsForObject = Sym "PointsForObject"

-- player/death
pattern DeathFigure = Sym "DeathFigure"
pattern DeathFall = Sym "DeathFall"

-- player/floor
pattern FloorProbe = Sym "FloorProbe"
pattern FloorSolid = Sym "FloorSolid"

-- player/head_bump
pattern HeadBump = Sym "HeadBump"
pattern PassThroughTile = Sym "PassThroughTile"

-- player/jump
pattern JumpArcTable = Sym "JumpArcTable"
pattern ResumeCutArc = Sym "ResumeCutArc"
pattern ApplyArc = Sym "ApplyArc"

-- player/momentum
pattern PlayerMomentum = Sym "PlayerMomentum"

-- player/pipes
pattern PipeGoDown = Sym "PipeGoDown"
pattern PipeEnterRoom = Sym "PipeEnterRoom"
pattern ClearBlockShadow = Sym "ClearBlockShadow"
pattern PipeWalkOut = Sym "PipeWalkOut"
pattern PipeRiseOut = Sym "PipeRiseOut"

-- player/platforms
pattern StandOnObjects = Sym "StandOnObjects"

-- player/power
pattern PowerGrow = Sym "PowerGrow"
pattern PowerShrink = Sym "PowerShrink"

-- player/superball
pattern MoveShot = Sym "MoveShot"
pattern ShotProbe = Sym "ShotProbe"
pattern ShotHitsObjects = Sym "ShotHitsObjects"
pattern RestoreRealPad = Sym "RestoreRealPad"

-- player/vehicle
pattern StoreBlockContent = Sym "StoreBlockContent"
pattern VehicleFrame = Sym "VehicleFrame"

-- player/walls
pattern WallProbe = Sym "WallProbe"

-- sprites/metasprites
pattern DrawObjects = Sym "DrawObjects"

-- sprites/records
pattern MoveDebris = Sym "MoveDebris"
pattern MoveBouncingBlock = Sym "MoveBouncingBlock"
pattern PitDeath = Sym "PitDeath"

-- sprites/sprite_buffer
pattern ShiftSprites = Sym "ShiftSprites"
pattern ClearSprites = Sym "ClearSprites"
pattern StarTimerTick = Sym "StarTimerTick"

-- system/init
pattern Init = Sym "Init"

-- system/interrupts
pattern VBlankHandler = Sym "VBlankHandler"
pattern StatHandler = Sym "StatHandler"

-- system/joypad
pattern ReadJoypad = Sym "ReadJoypad"

-- system/main_loop
pattern MainLoop = Sym "MainLoop"

-- system/memory
pattern ClearTileMaps = Sym "ClearTileMaps"
pattern FillBlank = Sym "FillBlank"
pattern CopyBytes = Sym "CopyBytes"

-- system/oam_dma
pattern DMARoutineSource = Sym "DMARoutineSource"

-- system/pause
pattern CheckPauseAndReset = Sym "CheckPauseAndReset"

-- system/vram
pattern ReadTileAtProbe = Sym "ReadTileAtProbe"
pattern LoadCommonTiles = Sym "LoadCommonTiles"
pattern DrawStatusBarRows = Sym "DrawStatusBarRows"
pattern TileAddrToProbe = Sym "TileAddrToProbe"

-- title/demo
pattern DemoPlayback = Sym "DemoPlayback"

-- title/game_start
pattern Fill20 = Sym "Fill20"
pattern GameStart = Sym "GameStart"
pattern UnusedState10 = Sym "UnusedState10"
pattern DrawTime = Sym "DrawTime"

-- title/title_screen
pattern TitleSetup = Sym "TitleSetup"
pattern TitleMenu = Sym "TitleMenu"
