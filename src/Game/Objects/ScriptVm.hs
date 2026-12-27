{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Objects.ScriptVm where

import Game.Common

-- Names used only in this module
pattern RunScript = Sym "RunScript"

source :: Source
source = sourceFile "objects/script_vm"
    [ section "Run Objects" ROM0
        [ runObjects
        , runScript
        ]
    ]

-- SECTION "Run Objects"

-- The interpreter of the object scripts. The scripts are in Game/Objects/Data/Scripts.hs, their commands in Game/Include/Objects.hs.

-- Runs the script of every object for one frame.
runObjects :: Asm ()
runObjects = do
    label RunObjects
    ld hl wObjSlots
    label ".slot"
    ld a [hl]
    inc a                               -- OBJT_FREE + 1 = 0
    jr z ".next"
    push hl
    call LoadSlot_fromHL
    ld hl ObjScriptTable
    ldh a [hObj]
    rlca                                -- word index
    ld d 0x00
    ld e a
    add hl de
    ld a [hli]
    ld e a
    ld a [hl]
    ld d a
    ld h d
    ld l e
    call RunScript
    pop hl
    push hl
    call SaveSlot_toHL
    pop hl
    label ".next"
    ld a l
    add a OBJ_SLOT_SIZE
    ld l a
    cp a (OBJ_SLOTS * OBJ_SLOT_SIZE)
    jp nz ".slot"
    ret

-- One frame of the object in hObj. While a move is being repeated: gravity, then the move, slowed down by hObjSpeed. When no
-- move is left: reads the script up to the next move. Most commands take no time, so a script can chain several of them;
-- the sound commands, SCR_ALL_VANISH, a wait and the end of the object also end the frame.
-- In:    HL = script of the type
runScript :: Asm ()
runScript = do
    label RunScript
    ldh a [hObjRepeat]
    and a a
    jr z ".fetch"
    ldh a [hObjEdge]
    bit 1 a                             -- EDGE_GRAVITY
    jr z ".divider"
    call ObjProbeBelow
    jr nc ".onGround"
    ldh a [hObjY]
    inc a                               -- fall 1 pixel; the script waits
    ldh [hObjY] a
    ret
    label ".onGround"
    ldh a [hObjY]
    and a 0xF8                          -- back to the row of tiles
    ldh [hObjY] a
    label ".divider"
    ldh a [hObjSpeed]                   -- high nibble: frames counted; low nibble: frames to skip
    and a 0xF0
    swap a
    ld b a
    ldh a [hObjSpeed]
    and a 0x0F
    cp a b
    jr z ".step"
    inc b
    swap b
    or a b
    ldh [hObjSpeed] a
    ret
    label ".step"
    ldh a [hObjSpeed]
    and a 0x0F                          -- counter = 0
    ldh [hObjSpeed] a
    ldh a [hObjRepeat]
    dec a
    ldh [hObjRepeat] a
    jp MoveObject
    label ".fetch"
    push hl                             -- start of the script, every exit pops it
    ld d 0x00
    ldh a [hObjScriptPos]
    ld e a
    add hl de
    ld a [hl]
    ld [wScriptByte] a
    cp a SCR_RESTART
    jr nz ".decode"
    xor a a
    ldh [hObjScriptPos] a
    pop hl
    jr ".fetch"
    label ".decode"
    ldh a [hObjScriptPos]
    inc a
    ldh [hObjScriptPos] a
    ld a [wScriptByte]
    and a 0xF0
    cp a 0xF0
    jr z ".command"
    ld a [wScriptByte]
    and a 0xE0
    cp a SCR_REPEAT
    jr nz ".moveByte"
    ld a [wScriptByte]
    and a 0x0F
    ldh [hObjRepeat] a
    pop hl
    jr RunScript                        -- the first one in this frame
    label ".moveByte"
    ld a [wScriptByte]
    ldh [hObjMove] a
    ld a 0x01
    ldh [hObjRepeat] a
    pop hl
    jp RunScript
    label ".command"
    ldh a [hObjScriptPos]
    inc a
    ldh [hObjScriptPos] a
    inc hl                              -- every command has an operand byte
    ld a [hl]
    ld [wScriptOperand] a
    ld a [wScriptByte]
    cp a SCR_FRAME
    jr nz ".direction"
    ld a [wScriptOperand]
    ldh [hObjFrame] a
    pop hl
    jr ".fetch"
    label ".direction"
    cp a SCR_DIR
    jr nz ".spawn"
    ld a [wScriptOperand]
    and a (DIR_FACE_PLAYER_X .|. DIR_FACE_PLAYER_Y)
    jr z ".flip"
    bit 7 a                             -- DIR_FACE_PLAYER_Y
    jr z ".faceX"
    ldh a [hObjDir]
    and a (0xFF .^. DIR_DOWN)
    ld b a
    ld a [wPlayerY]                     -- down if the player is lower
    ld c a
    ldh a [hObjY]
    sub a c
    rla                                 -- carry of the subtraction to bit 1
    rlca
    and a 0x02
    or a b
    ldh [hObjDir] a
    label ".faceX"
    ld a [wScriptOperand]
    bit 6 a                             -- DIR_FACE_PLAYER_X
    jr z ".flip"
    ld a [wPlayerX]
    ld c a
    ldh a [hObjX]
    ld b a
    ldh a [hObjSize]                    -- middle of the object = X + width * 4
    and a 0x70
    rrca
    rrca
    add a b
    sub a c                             -- right if the player is to the right
    rla
    and a 0x01
    ld b a
    ldh a [hObjDir]
    and a (0xFF .^. DIR_RIGHT)
    or a b
    ldh [hObjDir] a
    label ".flip"
    ld a [wScriptOperand]
    and a (DIR_FLIP_DOWN .|. DIR_FLIP_RIGHT)
    jr z ".setDown"
    rra                                 -- to the place of DIR_DOWN and DIR_RIGHT
    rra
    ld b a
    ldh a [hObjDir]
    xor a b
    ldh [hObjDir] a
    label ".setDown"
    ld a [wScriptOperand]
    bit 5 a                             -- DIR_SET_DOWN
    jr z ".setRight"
    and a 0x02
    or a (0xFF .^. DIR_DOWN)            -- keeps the other bits
    ld b a
    ldh a [hObjDir]
    set 1 a
    and a b
    ldh [hObjDir] a
    label ".setRight"
    ld a [wScriptOperand]
    bit 4 a                             -- DIR_SET_RIGHT
    jr z ".directionDone"
    and a 0x01
    or a (0xFF .^. DIR_RIGHT)           -- keeps the other bits
    ld b a
    ldh a [hObjDir]
    set 0 a
    and a b
    ldh [hObjDir] a
    label ".directionDone"
    pop hl
    jp ".fetch"
    label ".spawn"
    cp a SCR_SPAWN
    jr nz ".edge"
    -- The parent waits in the 16 bytes behind the slots while hObj is used to build the child.
    ld a OBJ_SLOTS
    call SaveSlot
    call SpawnChild
    ld a OBJ_SLOTS
    call LoadSlot
    pop hl
    jp ".fetch"
    label ".edge"
    cp a SCR_EDGE
    jr nz ".become"
    ld a [wScriptOperand]
    ldh [hObjEdge] a
    pop hl
    jp ".fetch"
    label ".become"
    cp a SCR_BECOME
    jr nz ".speed"
    ld a [wScriptOperand]
    ldh [hObj] a
    cp a OBJT_FREE
    jp z ".endFrame"                    -- RunObjects saves the type and so frees the slot
    ld hl hObj
    call InitObject
    pop hl
    ld hl ObjScriptTable
    ldh a [hObj]
    rlca
    ld d 0x00
    ld e a
    add hl de
    ld a [hli]
    ld e a
    ld a [hl]
    ld d a
    ld h d
    ld l e
    jp ".fetch"                         -- the new script starts in this frame
    label ".speed"
    cp a SCR_SPEED
    jr nz ".spawnRandom"
    ld a [wScriptOperand]
    ldh [hObjSpeed] a
    pop hl
    jp ".fetch"
    label ".spawnRandom"
    cp a SCR_SPAWN_RANDOM
    jr nz ".waitPlayer"
    ldh a [rDIV]
    and a 0x03
    ld a SCR_SPAWN                      -- for the comparison at .spawn
    jr z ".spawn"
    pop hl
    jp ".fetch"
    label ".waitPlayer"
    cp a SCR_WAIT_PLAYER
    jr nz ".allVanish"
    ld a [wPlayerX]
    ld b a
    ldh a [hObjX]
    sub a b
    add a 0x14                          -- object X - player X from -20 to 11
    -- carry = the player is near
    cp a 0x20
    ld a [wScriptOperand]
    dec a
    jr z ".waitTest"                    -- WAIT_PLAYER_NEAR
    ccf
    label ".waitTest"
    jr c ".waitOver"
    ldh a [hObjScriptPos]               -- not yet: the same command again in the next frame
    dec a
    dec a
    ldh [hObjScriptPos] a
    pop hl
    ret
    label ".waitOver"
    pop hl
    jp ".fetch"
    label ".allVanish"
    cp a SCR_ALL_VANISH
    jr nz ".noise"
    call AllObjectsVanish
    pop hl
    ret
    label ".noise"
    cp a SCR_NOISE
    jr nz ".sfx"
    ld a [wScriptOperand]
    ld [wNoiseSfxRequest] a
    pop hl
    ret
    label ".sfx"
    cp a SCR_SFX
    jr nz ".restartIfFar"
    ld a [wScriptOperand]
    ld [wSfxRequest] a
    pop hl
    ret
    label ".restartIfFar"
    cp a SCR_RESTART_IF_FAR
    jr nz ".place"
    ld a [wScriptOperand]
    ld c a
    ld a [wPlayerX]
    ld b a
    ldh a [hObjX]
    sub a b
    cp a c                              -- less than the operand to the right of the player
    jr c ".notFar"
    xor a a
    ldh [hObjScriptPos] a
    pop hl
    jp ".fetch"
    label ".notFar"
    pop hl
    jp ".fetch"
    label ".place"
    cp a SCR_PLACE
    jr nz ".song"
    ld a [wScriptOperand]
    ldh [hObjY] a
    ld a 0x70
    ldh [hObjX] a
    pop hl
    jp ".fetch"
    label ".song"
    cp a SCR_SONG
    jr nz ".unknown"
    ld a [wScriptOperand]
    ld [wSongRequest] a
    pop hl
    ret
    label ".unknown"
    pop hl                              -- not a command: its two bytes are skipped
    jp ".fetch"
    label ".endFrame"
    pop hl
    ret
