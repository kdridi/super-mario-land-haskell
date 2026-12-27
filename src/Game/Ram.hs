{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

-- Variables in work RAM and high RAM. Every section has a fixed address, because the program relies on several of them:
-- tables aligned on 16 bytes, wBlockShadow = tile map + $3000, loops that clear whole pages, tests on the low byte of an
-- address. Bytes marked "free" have no known use.

module Game.Ram where

import SM83
import Game.Include

wOAMBuffer = Sym "wOAMBuffer"
wScore = Sym "wScore"
wLivesRequest = Sym "wLivesRequest"
wTimeHidden = Sym "wTimeHidden"
wBannerLYC = Sym "wBannerLYC"
wContinues = Sym "wContinues"
wContinueLevel = Sym "wContinueLevel"
wShotBudget = Sym "wShotBudget"
wColumnDecodeScroll = Sym "wColumnDecodeScroll"
wLevelBlock = Sym "wLevelBlock"
wDeathFallIndex = Sym "wDeathFallIndex"
wBannerDone = Sym "wBannerDone"
wAutoFireDelay = Sym "wAutoFireDelay"
wColumnBuffer = Sym "wColumnBuffer"
wTopScore = Sym "wTopScore"
wBlockContent = Sym "wBlockContent"
wMultiCoinTimer = Sym "wMultiCoinTimer"
wPastLevelEnd = Sym "wPastLevelEnd"
wStarTimer = Sym "wStarTimer"
wDemoDelay = Sym "wDemoDelay"
wDemoRunLeft = Sym "wDemoRunLeft"
wDemoOffset = Sym "wDemoOffset"
wDemoButtons = Sym "wDemoButtons"
wRealJoyHeld = Sym "wRealJoyHeld"
wDemoNumber = Sym "wDemoNumber"
wDeathY = Sym "wDeathY"
wEndingFlag = Sym "wEndingFlag"
wScrollYOffset = Sym "wScrollYOffset"
wCompletionsSaved = Sym "wCompletionsSaved"
wCoinDrawn = Sym "wCoinDrawn"
wPlayer = Sym "wPlayer"
wPlayerY = Sym "wPlayerY"
wPlayerX = Sym "wPlayerX"
wPlayerAnim = Sym "wPlayerAnim"
wPlayerPriority = Sym "wPlayerPriority"
wPlayerFlip = Sym "wPlayerFlip"
wPlayerJumpState = Sym "wPlayerJumpState"
wPlayerArcIndex = Sym "wPlayerArcIndex"
wPlayerArcResume = Sym "wPlayerArcResume"
wPlayerOnGround = Sym "wPlayerOnGround"
wPlayerMoveTimer = Sym "wPlayerMoveTimer"
wPlayerSpeed = Sym "wPlayerSpeed"
wPlayerMoveDir = Sym "wPlayerMoveDir"
wPlayerRunMode = Sym "wPlayerRunMode"
wPlayerStepToggle = Sym "wPlayerStepToggle"
wRecord1 = Sym "wRecord1"
wRecord2 = Sym "wRecord2"
wRecord3 = Sym "wRecord3"
wRecord4 = Sym "wRecord4"
wRecordBuffer = Sym "wRecordBuffer"
wAnimTileFrames = Sym "wAnimTileFrames"
wBlockShadow = Sym "wBlockShadow"
wStackTop = Sym "wStackTop"
wDrawAttr = Sym "wDrawAttr"
wScriptByte = Sym "wScriptByte"
wScriptOperand = Sym "wScriptOperand"
wLevelWon = Sym "wLevelWon"
wEnemyListPtr = Sym "wEnemyListPtr"
wObjSpriteCount = Sym "wObjSpriteCount"
wAnimTileOn = Sym "wAnimTileOn"
wObjSlots = Sym "wObjSlots"
wItemSlot = Sym "wItemSlot"
wTimeDivider = Sym "wTimeDivider"
wTime = Sym "wTime"
wPopupTimer = Sym "wPopupTimer"
wPopupTile = Sym "wPopupTile"
wPopupNext = Sym "wPopupNext"
wPopupMode = Sym "wPopupMode"
wPopupDivider = Sym "wPopupDivider"
wBonusAnimIndex = Sym "wBonusAnimIndex"
wLives = Sym "wLives"
wBonusWalkTimer = Sym "wBonusWalkTimer"
wBonusPrize = Sym "wBonusPrize"
wBonusMapAddr = Sym "wBonusMapAddr"
wBonusUnused1A = Sym "wBonusUnused1A"
wBonusEndWait = Sym "wBonusEndWait"
wBonusMusicOn = Sym "wBonusMusicOn"
wHurry = Sym "wHurry"
wBonusFlashBig = Sym "wBonusFlashBig"
wBonusFlashDivider = Sym "wBonusFlashDivider"
wBonusAwardCount = Sym "wBonusAwardCount"
wBonusAwardStep = Sym "wBonusAwardStep"
wBonusSelectDivider = Sym "wBonusSelectDivider"
wBonusLadderTiles = Sym "wBonusLadderTiles"
wBonusSelectStep = Sym "wBonusSelectStep"
wBonusLadderRows = Sym "wBonusLadderRows"
wBonusLadderPasses = Sym "wBonusLadderPasses"
wSongByte0 = Sym "wSongByte0"
wSongLengthTable = Sym "wSongLengthTable"
wSndCh1 = Sym "wSndCh1"
wSndCh2 = Sym "wSndCh2"
wSndCh3 = Sym "wSndCh3"
wSndCh4 = Sym "wSndCh4"
wSfxRequest = Sym "wSfxRequest"
wSfxPlaying = Sym "wSfxPlaying"
wSongRequest = Sym "wSongRequest"
wSongPlaying = Sym "wSongPlaying"
wWaveSfxRequest = Sym "wWaveSfxRequest"
wWaveSfxPlaying = Sym "wWaveSfxPlaying"
wWaveSfxTick = Sym "wWaveSfxTick"
wWaveSfxPitch = Sym "wWaveSfxPitch"
wNoiseSfxRequest = Sym "wNoiseSfxRequest"
wNoiseSfxPlaying = Sym "wNoiseSfxPlaying"
hJoyHeld = Sym "hJoyHeld"
hJoyPressed = Sym "hJoyPressed"
hVBlankDone = Sym "hVBlankDone"
hDrawRecord = Sym "hDrawRecord"
hDrawY = Sym "hDrawY"
hDrawX = Sym "hDrawX"
hDrawFrame = Sym "hDrawFrame"
hDrawPriority = Sym "hDrawPriority"
hDrawFlip = Sym "hDrawFlip"
hDrawAttrBase = Sym "hDrawAttrBase"
hOAMCursor = Sym "hOAMCursor"
hDrawCount = Sym "hDrawCount"
hBoxRight = Sym "hBoxRight"
hDrawOriginY = Sym "hDrawOriginY"
hDrawOriginX = Sym "hDrawOriginX"
hDrawOutX = Sym "hDrawOutX"
hDrawOutY = Sym "hDrawOutY"
hDrawAttr = Sym "hDrawAttr"
hDrawHidden = Sym "hDrawHidden"
hDrawRecordPtr = Sym "hDrawRecordPtr"
hPower = Sym "hPower"
hCompletions = Sym "hCompletions"
hContactClass = Sym "hContactClass"
hStompWindow = Sym "hStompWindow"
hStompChain = Sym "hStompChain"
hObjPoints = Sym "hObjPoints"
hAttract = Sym "hAttract"
hBoxTop = Sym "hBoxTop"
hBoxBottom = Sym "hBoxBottom"
hBoxLeft = Sym "hBoxLeft"
hScrollPhase = Sym "hScrollPhase"
hScrollX = Sym "hScrollX"
hTimer = Sym "hTimer"
hTimer2 = Sym "hTimer2"
hShotFlags = Sym "hShotFlags"
hFrameCounter = Sym "hFrameCounter"
hProbeY = Sym "hProbeY"
hProbeX = Sym "hProbeX"
hTileAddrLo = Sym "hTileAddrLo"
hTileAddrHi = Sym "hTileAddrHi"
hScoreDirty = Sym "hScoreDirty"
hPaused = Sym "hPaused"
hGameState = Sym "hGameState"
hLevel = Sym "hLevel"
hFirePower = Sym "hFirePower"
hDMARoutine = Sym "hDMARoutine"
hObj = Sym "hObj"
hObjMove = Sym "hObjMove"
hObjY = Sym "hObjY"
hObjX = Sym "hObjX"
hObjScriptPos = Sym "hObjScriptPos"
hObjDir = Sym "hObjDir"
hObjFrame = Sym "hObjFrame"
hObjEdge = Sym "hObjEdge"
hObjRepeat = Sym "hObjRepeat"
hObjSpeed = Sym "hObjSpeed"
hObjSize = Sym "hObjSize"
hObjCarry = Sym "hObjCarry"
hObjClass = Sym "hObjClass"
hSndChannel = Sym "hSndChannel"
hSndEffect = Sym "hSndEffect"
hExtraLifeLatch = Sym "hExtraLifeLatch"
hPanCounter = Sym "hPanCounter"
hPanPeriod = Sym "hPanPeriod"
hPanPhase = Sym "hPanPhase"
hPanMode = Sym "hPanMode"
hPanA = Sym "hPanA"
hPanB = Sym "hPanB"
hPauseJingle = Sym "hPauseJingle"
hPauseRequest = Sym "hPauseRequest"
hGateCellLo = Sym "hGateCellLo"
hSavedBank = Sym "hSavedBank"
hTextPosHi = Sym "hTextPosHi"
hTextPosLo = Sym "hTextPosLo"
hLevelIndex = Sym "hLevelIndex"
hLevelScreen = Sym "hLevelScreen"
hLevelColumn = Sym "hLevelColumn"
hLevelPtrHi = Sym "hLevelPtrHi"
hLevelPtrLo = Sym "hLevelPtrLo"
hColumnDest = Sym "hColumnDest"
hColumnState = Sym "hColumnState"
hPopupX = Sym "hPopupX"
hPopupY = Sym "hPopupY"
hPopupValue = Sym "hPopupValue"
hBlockRequest = Sym "hBlockRequest"
hBlockAddrHi = Sym "hBlockAddrHi"
hBlockAddrLo = Sym "hBlockAddrLo"
hBounceY = Sym "hBounceY"
hBounceX = Sym "hBounceX"
hRecordsScrollX = Sym "hRecordsScrollX"
hPipeRoomScreen = Sym "hPipeRoomScreen"
hPipeReturnScreen = Sym "hPipeReturnScreen"
hPipeReturnX = Sym "hPipeReturnX"
hPipeReturnY = Sym "hPipeReturnY"
hPipeTarget = Sym "hPipeTarget"
hInRoom = Sym "hInRoom"
hCoins = Sym "hCoins"
hContactType = Sym "hContactType"
hWork = Sym "hWork"
hContactSlotLo = Sym "hContactSlotLo"
hWork2 = Sym "hWork2"
hCurBank = Sym "hCurBank"
hCoinRequest = Sym "hCoinRequest"

source :: Source
source = sourceFile "ram"
    [ sectionAt "Sprite Buffer" WRAM0 0xC000
        [ spriteBuffer
        ]
    , sectionAt "Game Variables" WRAM0 0xC0A0
        [ gameVariables
        ]
    , sectionAt "Sprite Records" WRAM0 0xC200
        [ spriteRecords
        ]
    , sectionAt "Demo Recording" WRAM0 0xC300
        [ demoRecording
        ]
    , sectionAt "Animated Tile" WRAM0 0xC600
        [ animatedTile
        ]
    , sectionAt "Block Shadow Map" WRAM0 0xC800
        [ blockShadowMap
        ]
    , sectionAt "Stack" WRAM0 0xCFFF
        [ stack
        ]
    , sectionAt "Object Work" WRAMX 0xD000
        [ objectWork
        ]
    , sectionAt "Object Slots" WRAMX 0xD100
        [ objectSlots
        ]
    , sectionAt "Timer, Popups and Bonus State" WRAMX 0xDA00
        [ timerPopupsAndBonusState
        ]
    , sectionAt "Music State" WRAMX 0xDF00
        [ musicState
        ]
    , sectionAt "Sound Effect State" WRAMX 0xDFE0
        [ soundEffectState
        ]
    , sectionAt "High RAM" HRAM 0xFF80
        [ highRAM
        ]
    ]

-- SECTION "Sprite Buffer"

-- The 40 sprites (Y, X, tile, attributes), copied to OAM by DMA in every VBlank:
--   0-2    shots; on the title: continues digit, cursor, level select (2-4)
--   3-6    player; 7-10 the other sprite records
--   11     bouncing block
--   12-19  score popups, two sprites each
--   20-39  objects
spriteBuffer :: Asm ()
spriteBuffer = do
    label wOAMBuffer; ds 160

-- SECTION "Game Variables"

-- Score, lives, continues
gameVariables :: Asm ()
gameVariables = do
    label wScore; ds 3                  -- BCD, lowest pair first, max 999999
    label wLivesRequest; ds 1           -- LIVES_LOSE, or any other value but 0 to gain a life; served in VBlank
    label wTimeHidden; ds 1             -- not 0: the time is not drawn (no game in progress)
    label wBannerLYC; ds 1              -- not 0: the next STAT interrupt is the bottom of the game-over banner
    label wContinues; ds 1              -- 0-9, one per 100,000 points at game over
    ds 1                                -- free
    label wContinueLevel; ds 1          -- level where CONTINUE starts: world << 4 | level

    -- Level
    label wShotBudget; ds 1             -- frames left to the superball
    label wColumnDecodeScroll; ds 1     -- hScrollX when the last column was decoded
    label wLevelBlock; ds 1             -- how far the level is decoded, in 16-pixel blocks
    label wDeathFallIndex; ds 1         -- step of the fall of the death figure
    label wBannerDone; ds 1             -- $FF once the game-over banner was shown long enough
    label wAutoFireDelay; ds 1          -- vehicle levels: frames before a held A fires again
    ds 1                                -- free
    label wColumnBuffer; ds 16          -- tiles of the next level column, copied to the tile map in VBlank
    label wTopScore; ds 3               -- BCD, like wScore
    ds 10                               -- free
    label wBlockContent; ds 1           -- content of the special block being decoded, on its way to wBlockShadow
    label wMultiCoinTimer; ds 1         -- frames left to a block that gives several coins, from $FF
    ds 3                                -- free
    label wPastLevelEnd; ds 1           -- columns asked for after the end of the level; PAST_END_STOP stops the scroll
    label wStarTimer; ds 1              -- the player is invincible; one step every 4 frames
    ds 3                                -- free

    -- Title and demo
    label wDemoDelay; ds 1              -- frames before the demo starts; then its length, in units of 16 frames
    label wDemoRunLeft; ds 1            -- frames left for the current buttons
    label wDemoOffset; ds 1             -- position in the demo stream
    label wDemoButtons; ds 1            -- buttons held by the demo
    label wRealJoyHeld; ds 1            -- the real joypad while a demo replaces hJoyHeld
    label wDemoNumber; ds 1             -- next demo, 0-2

    label wDeathY; ds 1                 -- Y where the player died
    label wEndingFlag; ds 1             -- 1 = ending in progress, CREDITS_LAST = last credits page
    label wScrollYOffset; ds 1          -- ending: SCY below the status bar
    ds 1                                -- free
    label wCompletionsSaved; ds 1       -- copy of hCompletions that survives the demo
    label wCoinDrawn; ds 1              -- 1 = coins drawn in this VBlank, the score waits for the next one

-- SECTION "Sprite Records"

-- Figures drawn by DrawObjects, 16 bytes each: the player, then four others. Fields: REC_*.
spriteRecords :: Asm ()
spriteRecords = do
    label wPlayer; ds 1                 -- 0 = shown, REC_HIDDEN
    label wPlayerY; ds 1
    label wPlayerX; ds 1                -- on screen
    label wPlayerAnim; ds 1             -- frame: low nibble 0 stand, 1-3 walk, 4 jump, 5 skid; bit 4 = big
    label wPlayerPriority; ds 1         -- ORed into the sprite attributes: $80 = behind the pipe
    label wPlayerFlip; ds 1             -- facing: 0 = right, OAMF_XFLIP = left
    ds 1                                -- base sprite attributes, always 0 for the player
    label wPlayerJumpState; ds 1        -- JUMP_*
    label wPlayerArcIndex; ds 1         -- index in JumpArcTable
    label wPlayerArcResume; ds 1        -- index to go back to after a cut jump
    label wPlayerOnGround; ds 1
    label wPlayerMoveTimer; ds 1        -- movement counter: drives the walk animation, ends the skid
    label wPlayerSpeed; ds 1            -- momentum: SPEED_INDEX_MAX on the ground, JUMP_AIR_MOMENTUM at take-off
    label wPlayerMoveDir; ds 1          -- PAD_RIGHT, PAD_LEFT, MOVE_DIR_SKID, or 0 = still
    label wPlayerRunMode; ds 1          -- 0 or RUN_MODE_*: index in WalkStepTable
    label wPlayerStepToggle; ds 1       -- alternates the two steps of a pair of WalkStepTable
    label wRecord1; ds 16               -- pieces of a broken block, or actors of the world end and the ending
    label wRecord2; ds 16
    label wRecord3; ds 16
    label wRecord4; ds 16

-- SECTION "Demo Recording"

demoRecording :: Asm ()
demoRecording = do
    label wRecordBuffer; ds 256         -- written by the unused DemoRecorder

-- SECTION "Animated Tile"

animatedTile :: Asm ()
animatedTile = do
    label wAnimTileFrames; ds 8         -- one of the two pictures of the animated background tile

-- SECTION "Block Shadow Map"

-- Contents of the special blocks: tile map 0 at address + $3000. Written together with each level column.
blockShadowMap :: Asm ()
blockShadowMap = do
    label wBlockShadow; ds 1024

-- SECTION "Stack"

stack :: Asm ()
stack = do
    label wStackTop; ds 1               -- the stack grows down from here

-- SECTION "Object Work"

objectWork :: Asm ()
objectWork = do
    label wDrawAttr; ds 1               -- DrawObject: attributes of the next tiles
    ds 1                                -- free
    label wScriptByte; ds 1             -- script byte being decoded
    label wScriptOperand; ds 1          -- its operand; for SpawnChild, the type to create
    ds 3                                -- free
    label wLevelWon; ds 1               -- not 0: TATANGA is beaten, the player can no longer die
    ds 8                                -- free
    label wEnemyListPtr; dw []          -- next record of the enemy list of the level
    ds 1                                -- free
    label wObjSpriteCount; ds 1         -- sprites used by the objects in this frame, max OBJ_SPRITES_MAX
    label wAnimTileOn; ds 1             -- 1 = the level animates background tile $5D

-- SECTION "Object Slots"

objectSlots :: Asm ()
objectSlots = do
    label wObjSlots; ds 144             -- ten objects of 16 bytes: type or OBJT_FREE, then the fields OBJ_*
    label wItemSlot; ds 16              -- the tenth is kept for the item that comes out of a block

-- SECTION "Timer, Popups and Bonus State"

-- Time
timerPopupsAndBonusState :: Asm ()
timerPopupsAndBonusState = do
    label wTimeDivider; ds 1            -- frames left in the current unit of time
    label wTime; dw []                  -- BCD: tens and units, then hundreds

    -- Score popups
    label wPopupTimer; ds 4             -- steps left, one byte per popup
    label wPopupTile; ds 4              -- current tile of a spinning coin
    label wPopupNext; ds 1              -- next popup to use: low byte of its first sprite, $30-$48
    label wPopupMode; ds 4              -- POPUP_COIN, or 0 for points
    label wPopupDivider; ds 4           -- slows down the rise of the points

    -- Bonus game, with the lives and the hurry level in between
    label wBonusAnimIndex; ds 1         -- index in BonusWalkFrames
    label wLives; ds 1                  -- BCD, max LIVES_MAX
    label wBonusWalkTimer; ds 1         -- frames before the floor under the figure is tested again
    label wBonusPrize; ds 1             -- BONUS_PRIZE_*, 0 = not decided yet
    label wBonusMapAddr; dw []          -- where the ladder is drawn, high byte first
    label wBonusUnused1A; ds 1          -- cleared, never read
    label wBonusEndWait; ds 1           -- frames to wait before leaving
    label wBonusMusicOn; ds 1           -- 1 = the walk music was started
    label wHurry; ds 1                  -- HURRY_*, 0 = enough time
    label wBonusFlashBig; ds 1          -- flower prize: 1 while the big figure is shown
    label wBonusFlashDivider; ds 1      -- frames before the next step of the prize animation
    label wBonusAwardCount; ds 1        -- lives prize: steps done in this phase
    label wBonusAwardStep; ds 1         -- lives prize: 0 rising, 1 falling, 2 last step
    label wBonusSelectDivider; ds 1     -- the ladder moves every third frame
    label wBonusLadderTiles; ds 4       -- tiles of the ladder, top to bottom
    label wBonusSelectStep; ds 1        -- position of the ladder, 1-6; A counts on odd steps only
    label wBonusLadderRows; ds 1        -- ladder drawing: tiles left
    label wBonusLadderPasses; ds 1      -- ladder drawing: how many more times the same tiles are written

-- SECTION "Music State"

musicState :: Asm ()
musicState = do
    label wSongByte0; ds 1              -- first byte of the song header, always 0, never read
    label wSongLengthTable; dw []       -- note-length table of the song
    ds 13                               -- free
    label wSndCh1; ds 16                -- state of the four music channels: fields CH_*
    label wSndCh2; ds 16
    label wSndCh3; ds 16
    label wSndCh4; ds 16

-- SECTION "Sound Effect State"

-- Write a number into a request to play it; the sound driver reads the requests and clears them. The bytes after each
-- request are the state of that effect: fields FX_*.
soundEffectState :: Asm ()
soundEffectState = do
    label wSfxRequest; ds 1             -- square channel 1: SFX_*
    label wSfxPlaying; ds 1             -- 0 = none
    ds 6                                -- counter, limit and work bytes of the effect
    label wSongRequest; ds 1            -- SONG_*
    label wSongPlaying; ds 1            -- 0 = none
    ds 6                                -- free
    label wWaveSfxRequest; ds 1         -- WAVE_SFX_HIT
    label wWaveSfxPlaying; ds 1         -- 0 = none
    ds 2                                -- free
    label wWaveSfxTick; ds 1
    label wWaveSfxPitch; ds 1
    ds 2                                -- free
    label wNoiseSfxRequest; ds 1        -- NOISE_*
    label wNoiseSfxPlaying; ds 1        -- 0 = none; its counter, limit and work bytes follow, up to $DFFF

-- SECTION "High RAM"

-- Joypad
highRAM :: Asm ()
highRAM = do
    label hJoyHeld; ds 1                -- PAD_*, 1 = held
    label hJoyPressed; ds 1             -- PAD_*, 1 = pressed in this frame
    ds 3                                -- free

    label hVBlankDone; ds 1             -- set in VBlank, the main loop waits for it

    -- DrawObjects: copy of the sprite record (fields 0-6), then its work bytes
    label hDrawRecord; ds 1             -- 0 = shown, REC_HIDDEN
    label hDrawY; ds 1
    label hDrawX; ds 1
    label hDrawFrame; ds 1              -- frame, then the tile being written
    label hDrawPriority; ds 1
    label hDrawFlip; ds 1               -- bit 5 mirror X, bit 6 mirror Y
    label hDrawAttrBase; ds 1
    label hOAMCursor; dw []             -- next sprite to write in wOAMBuffer, high byte first
    label hDrawCount                    -- records left to draw
    label hBoxRight; ds 1               -- the same byte, used by Overlap: right edge of the box
    label hDrawOriginY; ds 1            -- origin of the frame
    label hDrawOriginX; ds 1
    label hDrawOutX; ds 1               -- position of the tile being written
    label hDrawOutY; ds 1
    label hDrawAttr; ds 1
    label hDrawHidden; ds 1             -- not 0: the sprites are written off the screen
    label hDrawRecordPtr; dw []         -- record being drawn, high byte first
    ds 1                                -- free

    -- Player and points
    label hPower; ds 1                  -- POWER_*
    label hCompletions; ds 1            -- games completed: 1 adds the hard-mode enemies, 2 opens the level select
    label hContactClass; ds 1           -- OBJ_CLASS of the object being touched
    label hStompWindow; ds 1            -- frames left to stomp another object for more points
    label hStompChain; ds 1             -- stomps in a row, each doubles the points
    label hObjPoints; ds 1              -- points for the object being touched, in hundreds (BCD)
    label hAttract; ds 1                -- not 0: a demo is playing
    label hBoxTop; ds 1                 -- box of the player or of a shot, with hBoxRight
    label hBoxBottom; ds 1
    label hBoxLeft; ds 1

    -- Scrolling, timers
    label hScrollPhase; ds 1            -- 0 or 8: value of bit 3 of hScrollX that triggers the next column
    label hScrollX; ds 1                -- scroll of the level, written to SCX below the status bar
    ds 1                                -- free
    label hTimer; ds 1                  -- counts down to 0, one per frame; most game states wait for it
    label hTimer2; ds 1                 -- the same, used by the ending
    ds 1                                -- free
    label hShotFlags; ds 3              -- SHOT_* of each shot, 0 = none; levels on foot use the first only
    label hFrameCounter; ds 1           -- +1 in every VBlank

    -- Tile probes
    label hProbeY; ds 1                 -- point to test
    label hProbeX; ds 1
    label hTileAddrLo; ds 1             -- its address in the tile map
    label hTileAddrHi; ds 1

    -- Game state
    label hScoreDirty; ds 1             -- not 0: the score must be redrawn
    label hPaused; ds 1
    label hGameState; ds 1              -- GS_*
    label hLevel; ds 1                  -- world << 4 | level, as shown
    label hFirePower; ds 1              -- not 0: the player can throw the superball
    label hDMARoutine; ds 10            -- code that starts the sprite DMA, copied here at reset

    -- Object being processed: copy of bytes 0-12 of its slot, see OBJ_*
    label hObj; ds 1                    -- type
    label hObjMove; ds 1
    label hObjY; ds 1
    label hObjX; ds 1
    label hObjScriptPos; ds 1
    label hObjDir; ds 1
    label hObjFrame; ds 1
    label hObjEdge; ds 1
    label hObjRepeat; ds 1
    label hObjSpeed; ds 1
    label hObjSize; ds 1
    label hObjCarry; ds 1
    label hObjClass; ds 1
    ds 3                                -- free

    -- Sound
    label hSndChannel; ds 1             -- music channel being processed, 1-4
    label hSndEffect; ds 1              -- number of the effect being started; also a work byte of the vibrato
    ds 1                                -- free
    label hExtraLifeLatch; ds 1         -- SFX_EXTRA_LIFE: play it at the next sound tick
    ds 1                                -- free
    label hPanCounter; ds 1             -- stereo effect: ticks since the last change of side
    label hPanPeriod; ds 1              -- ticks between two changes
    label hPanPhase; ds 1               -- bit 0 chooses hPanA or hPanB
    label hPanMode; ds 1                -- 1 = no stereo effect
    label hPanA; ds 1                   -- values for NR51
    label hPanB; ds 1
    ds 3                                -- free
    label hPauseJingle; ds 1            -- ticks left of the pause sound
    label hPauseRequest; ds 1           -- 1 = start the pause sound, 2 = stop it

    label hGateCellLo; ds 1             -- world end: low byte of the gate cell in the tile map
    label hSavedBank; ds 1              -- bank to return to after a far call (bank_enter)
    label hTextPosHi; ds 1              -- next character in the tile map; for the credits, next byte of the text
    label hTextPosLo; ds 1

    -- Level decoding
    label hLevelIndex; ds 1             -- 0-11 for 1-1 to 4-3
    label hLevelScreen; ds 1            -- screen being decoded
    label hLevelColumn; ds 1            -- column in it
    label hLevelPtrHi; ds 1             -- next byte of its data
    label hLevelPtrLo; ds 1
    label hColumnDest; ds 1             -- column in the tile map
    label hColumnState; ds 1            -- COLUMN_*

    -- Score popup to start
    label hPopupX; ds 1
    label hPopupY; ds 1
    label hPopupValue; ds 1             -- hundreds (BCD), POPUP_COIN, POPUP_LIFE; 0 = none

    -- Change of a block, done in VBlank
    label hBlockRequest; ds 1           -- BLOCK_REQ_*, 0 = none
    label hBlockAddrHi; ds 1            -- its address in the tile map. Trap: the high byte is stored here,
    label hBlockAddrLo; ds 1            -- and the low byte here
    label hBounceY; ds 1                -- Y of the bouncing block when it was hit; the bounce ends back there
    label hBounceX; ds 1                -- X of the bouncing block in the level
    label hRecordsScrollX; ds 1         -- hScrollX when the block pieces were last moved

    -- Pipes
    label hPipeRoomScreen; ds 1         -- screen of the room; not 0: the player can go down the pipe
    label hPipeReturnScreen; ds 1       -- where the player comes out
    label hPipeReturnX; ds 1
    label hPipeReturnY; ds 1
    label hPipeTarget; ds 1             -- X or Y that ends the movement through the pipe
    label hInRoom; ds 1                 -- not 0: the screen does not scroll (pipe room, end of a world)

    label hCoins; ds 1                  -- BCD
    label hContactType                  -- PlayerContact: type of the object being touched
    label hWork; ds 1                   -- free for the current game state
    label hContactSlotLo                -- PlayerContact: low byte of the slot of that object
    label hWork2; ds 1                  -- free for the current game state
    label hCurBank; ds 1                -- bank the interrupt handlers map back
    label hCoinRequest; ds 1            -- not 0: add a coin in VBlank
