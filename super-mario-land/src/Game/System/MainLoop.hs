{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.System.MainLoop where

import Game.Common

-- Names used only in this module
pattern DispatchGameState = Sym "DispatchGameState"
pattern GameStateTable = Sym "GameStateTable"

source :: Source
source = sourceFile "system/main_loop"
    [ section "Main Loop" ROM0
        [ mainLoop
        , dispatchGameState
        , gameStateTable
        ]
    ]

-- SECTION "Main Loop"

-- One iteration per frame: read the pad, handle pause and reset, count the two timers down, run the handler of the
-- current game state, then sleep until VBlank is done. During a demo, Start or the end of wDemoDelay goes back to
-- the title.
mainLoop :: Asm ()
mainLoop = do
    label MainLoop
    ld a [wHurry]                       -- set by LevelTimer: take the life here
    cp a HURRY_TIME_UP
    jr nz ".input"
    ld a HURRY_LIFE_TAKEN
    ld [wHurry] a
    call PlayerDies
    call DrawPlayerRecords
    label ".input"
    bank_enter (bank ReadJoypad)
    call ReadJoypad
    bank_leave
    ldh a [hAttract]
    and a a
    jr nz ".timers"
    call CheckPauseAndReset
    ldh a [hPaused]
    and a a
    jr nz ".waitVBlank"
    label ".timers"
    ld hl hTimer                        -- hTimer, then hTimer2
    ld b 0x02
    label ".timerLoop"
    ld a [hl]
    and a a
    jr z ".timerNext"
    dec [hl]
    label ".timerNext"
    inc l
    dec b
    jr nz ".timerLoop"
    ldh a [hAttract]
    and a a
    jr z ".dispatch"
    ldh a [hJoyHeld]
    bit JOY_START a
    jr nz ".demoEnd"
    ldh a [hFrameCounter]               -- every 16th frame
    and a 0x0F
    jr nz ".dispatch"
    ld hl wDemoDelay
    ld a [hl]
    and a a
    jr z ".demoEnd"
    dec [hl]
    jr ".dispatch"
    label ".demoEnd"
    ldh a [hGameState]                  -- only from GS_IN_LEVEL
    and a a
    jr nz ".dispatch"
    ld a (bank LevelTimerAndPopups)
    ld [rROMB] a
    ldh [hCurBank] a
    ld a GS_TITLE_SETUP
    ldh [hGameState] a
    label ".dispatch"
    call DispatchGameState
    label ".waitVBlank"
    halt
    ldh a [hVBlankDone]
    and a a
    jr z ".waitVBlank"
    xor a a
    ldh [hVBlankDone] a
    jr MainLoop
    label ".unreachable"
    jr ".unreachable"                   -- never reached

dispatchGameState :: Asm ()
dispatchGameState = do
    label DispatchGameState
    ldh a [hGameState]
    rst 0x28                            -- JumpTable, with the table that follows

-- Handlers indexed by hGameState, in the order of the GS_* constants. $10 and $3D are never entered.
gameStateTable :: Asm ()
gameStateTable = do
    label GameStateTable
    dw [InLevel]                        -- $00
    dw [RestartWait]                    -- $01
    dw [RestartLevel]                   -- $02
    dw [DeathFigure]                    -- $03
    dw [DeathFall]                      -- $04
    dw [TimeBonus]                      -- $05
    dw [LevelEndChoice]                 -- $06
    dw [LevelEndWait]                   -- $07
    dw [NextLevel]                      -- $08
    dw [PipeGoDown]                     -- $09
    dw [PipeEnterRoom]                  -- $0A
    dw [PipeWalkOut]                    -- $0B
    dw [PipeRiseOut]                    -- $0C
    dw [VehicleFrame]                   -- $0D
    dw [TitleSetup]                     -- $0E
    dw [TitleMenu]                      -- $0F
    dw [UnusedState10]                  -- $10
    dw [GameStart]                      -- $11
    dw [BonusClearScreen]               -- $12
    dw [BonusDrawScreen]                -- $13
    dw [BonusSetupEntry]                -- $14
    dw [BonusSelectEntry]               -- $15
    dw [BonusDrawLadder]                -- $16
    dw [BonusWalkEntry]                 -- $17
    dw [BonusLadderDownEntry]           -- $18
    dw [BonusLadderUpEntry]             -- $19
    dw [BonusPrizeEntry]                -- $1A
    dw [BonusExit]                      -- $1B
    dw [WorldEndWait]                   -- $1C
    dw [WorldEndFindGate]               -- $1D
    dw [WorldEndOpenGate]               -- $1E
    dw [WorldEndUnlock]                 -- $1F
    dw [WorldEndWalkIn]                 -- $20
    dw [WorldEndRoom]                   -- $21
    dw [WorldEndScroll]                 -- $22
    dw [WorldEndApproach]               -- $23
    dw [WorldEndMessage]                -- $24
    dw [WorldEndBlink]                  -- $25
    dw [WorldEndWalkOff]                -- $26
    dw [EndingDissolve]                 -- $27
    dw [WorldEndWalkIn]                 -- $28
    dw [EndingSetup]                    -- $29
    dw [EndingText1]                    -- $2A
    dw [EndingText2Walk]                -- $2B
    dw [EndingRise]                     -- $2C
    dw [EndingText3]                    -- $2D
    dw [EndingRocketArrives]            -- $2E
    dw [EndingBoardRocket]              -- $2F
    dw [EndingLiftOff]                  -- $30
    dw [EndingFlight]                   -- $31
    dw [EndingScrollAway]               -- $32
    dw [EndingCreditsPage]              -- $33
    dw [EndingCreditsIn]                -- $34
    dw [EndingCreditsHold]              -- $35
    dw [EndingCreditsOut]               -- $36
    dw [EndingRocketLeaves]             -- $37
    dw [EndingLast]                     -- $38
    dw [GameOver]                       -- $39
    dw [GameOverWait]                   -- $3A
    dw [TimeUpMessage]                  -- $3B
    dw [TimeUpWait]                     -- $3C
    dw [UnusedState3D]                  -- $3D
