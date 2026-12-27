-- The modules of the game, in the order of the generated files.
module Game.All (sources) where

import SM83 (Source)
import qualified Game.Audio.Driver
import qualified Game.Audio.Sequencer
import qualified Game.Audio.SfxCommon
import qualified Game.Audio.SfxNoise
import qualified Game.Audio.SfxSquare
import qualified Game.Audio.Songs
import qualified Game.Audio.Tables
import qualified Game.Bonus.Game
import qualified Game.Bonus.Prize
import qualified Game.Bonus.Screen
import qualified Game.Ending.Credits
import qualified Game.Ending.Ending
import qualified Game.Ending.WorldEnd
import qualified Game.Hud.Coins
import qualified Game.Hud.Lives
import qualified Game.Hud.Popups
import qualified Game.Hud.Score
import qualified Game.Hud.StatusBar
import qualified Game.Level.ColumnDecoder
import qualified Game.Level.GameOver
import qualified Game.Level.InLevel
import qualified Game.Level.LevelEnd
import qualified Game.Level.Music
import qualified Game.Level.NextLevel
import qualified Game.Level.Restart
import qualified Game.Level.SideTables
import qualified Game.Level.StartDraw
import qualified Game.Level.Tables
import qualified Game.Level.TileAnimation
import qualified Game.Level.Timer
import qualified Game.Objects.Data.Behaviour
import qualified Game.Objects.Data.Scripts
import qualified Game.Objects.Data.SpriteTables
import qualified Game.Objects.Data.Sprites
import qualified Game.Objects.Draw
import qualified Game.Objects.Events
import qualified Game.Objects.Movement
import qualified Game.Objects.Overlap
import qualified Game.Objects.Placement
import qualified Game.Objects.ScriptVm
import qualified Game.Objects.Slots
import qualified Game.Objects.Spawn
import qualified Game.Objects.TileProbes
import qualified Game.Player.Animation
import qualified Game.Player.Blocks
import qualified Game.Player.BumpUnderObject
import qualified Game.Player.Buttons
import qualified Game.Player.Contact
import qualified Game.Player.Death
import qualified Game.Player.Floor
import qualified Game.Player.HeadBump
import qualified Game.Player.Jump
import qualified Game.Player.Momentum
import qualified Game.Player.Pipes
import qualified Game.Player.Platforms
import qualified Game.Player.Power
import qualified Game.Player.Superball
import qualified Game.Player.Vehicle
import qualified Game.Player.Walls
import qualified Game.Ram
import qualified Game.Sprites.Metasprites
import qualified Game.Sprites.Records
import qualified Game.Sprites.SpriteBuffer
import qualified Game.System.Header
import qualified Game.System.Init
import qualified Game.System.Interrupts
import qualified Game.System.Joypad
import qualified Game.System.MainLoop
import qualified Game.System.Memory
import qualified Game.System.OamDma
import qualified Game.System.Pause
import qualified Game.System.Vectors
import qualified Game.System.Vram
import qualified Game.Title.Demo
import qualified Game.Title.GameStart
import qualified Game.Title.TitleScreen
import qualified Game.UnusedBytes

sources :: [Source]
sources =
    [ Game.Audio.Driver.source
    , Game.Audio.Sequencer.source
    , Game.Audio.SfxCommon.source
    , Game.Audio.SfxNoise.source
    , Game.Audio.SfxSquare.source
    , Game.Audio.Songs.source
    , Game.Audio.Tables.source
    , Game.Bonus.Game.source
    , Game.Bonus.Prize.source
    , Game.Bonus.Screen.source
    , Game.Ending.Credits.source
    , Game.Ending.Ending.source
    , Game.Ending.WorldEnd.source
    , Game.Hud.Coins.source
    , Game.Hud.Lives.source
    , Game.Hud.Popups.source
    , Game.Hud.Score.source
    , Game.Hud.StatusBar.source
    , Game.Level.ColumnDecoder.source
    , Game.Level.GameOver.source
    , Game.Level.InLevel.source
    , Game.Level.LevelEnd.source
    , Game.Level.Music.source
    , Game.Level.NextLevel.source
    , Game.Level.Restart.source
    , Game.Level.SideTables.source
    , Game.Level.StartDraw.source
    , Game.Level.Tables.source
    , Game.Level.TileAnimation.source
    , Game.Level.Timer.source
    , Game.Objects.Data.Behaviour.source
    , Game.Objects.Data.Scripts.source
    , Game.Objects.Data.SpriteTables.source
    , Game.Objects.Data.Sprites.source
    , Game.Objects.Draw.source
    , Game.Objects.Events.source
    , Game.Objects.Movement.source
    , Game.Objects.Overlap.source
    , Game.Objects.Placement.source
    , Game.Objects.ScriptVm.source
    , Game.Objects.Slots.source
    , Game.Objects.Spawn.source
    , Game.Objects.TileProbes.source
    , Game.Player.Animation.source
    , Game.Player.Blocks.source
    , Game.Player.BumpUnderObject.source
    , Game.Player.Buttons.source
    , Game.Player.Contact.source
    , Game.Player.Death.source
    , Game.Player.Floor.source
    , Game.Player.HeadBump.source
    , Game.Player.Jump.source
    , Game.Player.Momentum.source
    , Game.Player.Pipes.source
    , Game.Player.Platforms.source
    , Game.Player.Power.source
    , Game.Player.Superball.source
    , Game.Player.Vehicle.source
    , Game.Player.Walls.source
    , Game.Ram.source
    , Game.Sprites.Metasprites.source
    , Game.Sprites.Records.source
    , Game.Sprites.SpriteBuffer.source
    , Game.System.Header.source
    , Game.System.Init.source
    , Game.System.Interrupts.source
    , Game.System.Joypad.source
    , Game.System.MainLoop.source
    , Game.System.Memory.source
    , Game.System.OamDma.source
    , Game.System.Pause.source
    , Game.System.Vectors.source
    , Game.System.Vram.source
    , Game.Title.Demo.source
    , Game.Title.GameStart.source
    , Game.Title.TitleScreen.source
    , Game.UnusedBytes.source
    ]
