-- | The named constants shared by every module. They are also written out as include files, because the files that
-- the asset converters generate use them (note names, object types, level commands).
module Game.Include
    ( module Game.Include.Hardware
    , module Game.Include.States
    , module Game.Include.Audio
    , module Game.Include.Objects
    , module Game.Include.ObjectFrames
    , module Game.Include.Level
    , module Game.Include.Player
    , module Game.Include.Screens
    , includes
    ) where

import Game.Include.Audio
import Game.Include.Charmap
import Game.Include.Hardware
import Game.Include.Level
import Game.Include.ObjectFrames
import Game.Include.Objects
import Game.Include.Player
import Game.Include.Screens
import Game.Include.States
import SM83 (Include)

-- | In the order in which "game.inc" includes them.
includes :: [Include]
includes =
    [ hardwareInc
    , statesInc
    , audioInc
    , objectsInc
    , objectFramesInc
    , levelInc
    , playerInc
    , screensInc
    , charmapInc
    ]
