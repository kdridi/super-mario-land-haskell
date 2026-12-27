-- | The named constants shared by every module, and by the data converted from the assets (note names, object
-- types, level commands).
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

-- | In order: a constant may use the ones before it.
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
