{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Blocks where

import Game.Common

-- Names used only in this module
pattern UseBlockContent = Sym "UseBlockContent"
pattern StartMultiCoin = Sym "StartMultiCoin"
pattern MultiCoinBump = Sym "MultiCoinBump"
pattern BounceAndUseUp = Sym "BounceAndUseUp"
pattern BumpItemBlock = Sym "BumpItemBlock"
pattern BounceAndKeep = Sym "BounceAndKeep"
pattern StartBlockBounce = Sym "StartBlockBounce"
pattern BreakBlock = Sym "BreakBlock"

source :: Source
source = sourceFile "player/blocks"
    [ section "Bump Hidden Block" ROM0
        [ bumpHiddenBlock
        , bumpDisguisedBlock
        , useBlockContent
        , startMultiCoin
        , multiCoinBump
        , bounceAndUseUp
        , bumpItemBlock
        , bounceAndKeep
        , startBlockBounce
        , bumpMarkedBlock
        ]
    , section "Bump Plain Block" ROM0
        [ bumpPlainBlock
        , breakBlock
        , takeCoinTile
        ]
    , section "Apply Block Request" ROM0
        [ applyBlockRequest
        ]
    ]

-- SECTION "Bump Hidden Block"

-- Blocks hit from below. HeadBump jumps to one of the Bump* routines with HL = tile-map address of the block; they
-- post a request in hBlockRequest, which ApplyBlockRequest carries out in VBlank. The content of a block is a byte in
-- wBlockShadow (address of its cell + SHADOW_PAGES * 256): an item type or CONTENT_*.
-- There is a single request: while it is pending, further bumps are dropped. The entries jump into each other, so each
-- of them tests it.
-- While a block bounces it is drawn by sprite entry 11, and the tile of that sprite says what the block is afterwards:
-- TILE_PLAIN_BLOCK stays, TILE_MARKED_BLOCK pays one coin and is used up, TILE_DISGUISED_BLOCK is used up.
-- The Bump* routines clobber everything.

-- Invisible block: nothing happens when it is empty, otherwise it is a disguised block.
bumpHiddenBlock :: Asm ()
bumpHiddenBlock = do
    label BumpHiddenBlock
    ldh a [hBlockRequest]               -- a request is pending
    and a a
    ret nz
    push hl
    ld a h
    add a SHADOW_PAGES
    ld h a
    ld a [hl]
    pop hl
    and a a
    ret z                               -- hidden and empty: nothing

-- Block that looks plain but may have a content. Without one it behaves as a plain block.
bumpDisguisedBlock :: Asm ()
bumpDisguisedBlock = do
    label BumpDisguisedBlock
    ldh a [hBlockRequest]
    and a a
    ret nz
    push hl
    ld a h
    add a SHADOW_PAGES
    ld h a
    ld a [hl]
    pop hl
    and a a
    jp z BumpPlainBlock
    cp a CONTENT_NONE
    jr z BounceAndUseUp

-- In: A = content byte (not 0), HL = block.
useBlockContent :: Asm ()
useBlockContent = do
    label UseBlockContent
    cp a CONTENT_MULTI_COIN
    jr nz BumpItemBlock

-- First bump of a multi-coin block: its timer starts.
startMultiCoin :: Asm ()
startMultiCoin = do
    label StartMultiCoin
    ld a 0xFF                           -- 255 frames
    ld [wMultiCoinTimer] a

-- One coin from a multi-coin block. The block goes on paying while wMultiCoinTimer runs; the first bump after that
-- pays the last coin and uses it up.
multiCoinBump :: Asm ()
multiCoinBump = do
    label MultiCoinBump
    ldh a [hBlockRequest]
    and a a
    ret nz
    ld a SFX_COIN
    ld [wSfxRequest] a
    ld a [wPlayerY]                     -- the coin appears 16 px above the player
    sub a 0x10
    ldh [hPopupY] a
    ld a POPUP_COIN                     -- coin popup, and any non-zero value asks for a coin
    ldh [hPopupValue] a
    ldh [hCoinRequest] a
    ld a [wMultiCoinTimer]              -- timer still running: the block keeps paying
    and a a
    jr nz BounceAndKeep

-- The block bounces and is used up.
bounceAndUseUp :: Asm ()
bounceAndUseUp = do
    label BounceAndUseUp
    ld a TILE_DISGUISED_BLOCK
    ld [wOAMBuffer + 4 * 11 + 2] a
    jr StartBlockBounce

-- The block bounces and is used up, and its item comes out (CONTENT_NONE: no item).
-- In: A = content byte, HL = block.
bumpItemBlock :: Asm ()
bumpItemBlock = do
    label BumpItemBlock
    ldh [hBoxTop] a                     -- hBoxTop keeps the content byte
    ld a TILE_DISGUISED_BLOCK
    ld [wOAMBuffer + 4 * 11 + 2] a
    ld a SFX_BUMP
    ld [wSfxRequest] a
    push hl
    pop de
    ld hl hBlockRequest
    ld a [hl]
    and a a
    ret nz                              -- (the bump sound has already been asked for)
    ld [hl] BLOCK_REQ_BOUNCE
    inc l
    ld [hl] d
    inc l
    ld [hl] e
    ld a d                              -- for TileAddrToProbe
    ldh [hTileAddrHi] a
    ld a e
    ldh [hTileAddrLo] a
    ld a d
    add a SHADOW_PAGES
    ld d a
    ld a [de]
    ldh [hBoxTop] a
    call TileAddrToProbe                -- hProbeX := world X of the block
    ld hl (wOAMBuffer + 4 * 11)
    ld a [wPlayerY]                     -- the bounce sprite sits 11 px above the player's Y
    sub a 0x0B
    ld [hli] a
    ldh [hObjY] a                       -- the item starts where the bounce sprite is
    ldh [hBounceY] a
    ldh a [hScrollX]
    ld b a
    ldh a [hProbeX]
    ldh [hBounceX] a
    sub a b                             -- world X to screen X
    ld [hli] a
    ldh [hObjX] a
    inc l                               -- the tile is already set
    ld [hl] 0x00

    label ".chooseItem"
    ldh a [hBoxTop]
    cp a CONTENT_NONE
    ret z
    cp a OBJT_MUSHROOM_OUT
    jr nz ".spawn"
    ldh a [hPower]
    cp a POWER_BIG
    ld a OBJT_MUSHROOM_OUT
    jr nz ".spawn"
    ld a OBJT_FLOWER_OUT                -- the big player gets a flower instead
    label ".spawn"
    call SpawnItem
    ret

-- The block bounces and a plain block remains. A multi-coin block becomes one too, but keeps its content byte.
bounceAndKeep :: Asm ()
bounceAndKeep = do
    label BounceAndKeep
    ldh a [hBlockRequest]               -- a request is pending
    and a a
    ret nz
    ld a TILE_PLAIN_BLOCK
    ld [wOAMBuffer + 4 * 11 + 2] a
    ld a [wSfxRequest]                  -- do not replace the coin sound
    and a a
    jr nz StartBlockBounce
    ld a SFX_BUMP
    ld [wSfxRequest] a

-- Posts the bounce request and places the bounce sprite; the tile of the sprite is already set.
-- In: HL = block.
startBlockBounce :: Asm ()
startBlockBounce = do
    label StartBlockBounce
    push hl
    pop de
    ld hl hBlockRequest
    ld [hl] BLOCK_REQ_BOUNCE
    inc l
    ld [hl] d
    inc l
    ld [hl] e
    ld a d
    ldh [hTileAddrHi] a
    ld a e
    ldh [hTileAddrLo] a
    call TileAddrToProbe
    ld hl (wOAMBuffer + 4 * 11)
    ld a [wPlayerY]
    sub a 0x0B
    ld [hli] a
    ldh [hBounceY] a
    ldh a [hScrollX]
    ld b a
    ldh a [hProbeX]
    ld c a
    ldh [hBounceX] a
    sub a b
    ld [hli] a
    inc l
    ld [hl] 0x00
    ldh [hPopupX] a                     -- screen X of the block, for the coin popup
    ret

-- Block with its own picture. Content 0 is one coin, counted when the bounce ends.
bumpMarkedBlock :: Asm ()
bumpMarkedBlock = do
    label BumpMarkedBlock
    ldh a [hBlockRequest]
    and a a
    ret nz
    push hl
    ld a h
    add a SHADOW_PAGES
    ld h a
    ld a [hl]
    pop hl
    and a a
    jp nz UseBlockContent
    ld a SFX_COIN
    ld [wSfxRequest] a
    ld a TILE_MARKED_BLOCK
    ld [wOAMBuffer + 4 * 11 + 2] a
    ld a [wPlayerY]
    sub a 0x10                          -- the coin appears 16 px above the player
    ldh [hPopupY] a
    ld a POPUP_COIN                     -- popup only: the coin is counted when the bounce ends
    ldh [hPopupValue] a
    jr StartBlockBounce

-- SECTION "Bump Plain Block"

-- Block without content: the big player breaks it, otherwise it only bounces. A multi-coin block that was bumped
-- before also arrives here.
bumpPlainBlock :: Asm ()
bumpPlainBlock = do
    label BumpPlainBlock
    push hl
    ld a h
    add a SHADOW_PAGES
    ld h a
    ld a [hl]
    pop hl
    cp a CONTENT_MULTI_COIN
    jp z MultiCoinBump
    ldh a [hPower]
    cp a POWER_BIG
    jp nz BounceAndKeep

-- Breaks the block: erase request, four flying pieces (wRecord1-4), 50 points, and the player's rise ends. Nothing
-- happens while a request is pending.
-- Trap: there is one set of pieces; a second break while they fly restarts all four.
breakBlock :: Asm ()
breakBlock = do
    label BreakBlock
    push hl
    pop de
    ld hl hBlockRequest
    ld a [hl]                           -- a request is pending
    and a a
    ret nz
    ld [hl] BLOCK_REQ_ERASE
    inc l                               -- the address is stored high byte first
    ld [hl] d
    inc l
    ld [hl] e
    ld hl wRecord1
    ld de 16                            -- next record
    ld b 0x04
    label ".piece"
    push hl
    ld [hl] 0x00                        -- shown
    inc l
    ld a [wPlayerY]                     -- 13 px above the player's Y
    add a (-13)
    ld [hl] a
    inc l
    ld a [wPlayerX]
    add a 0x02
    ld [hl] a
    inc l                               -- on to REC_JUMP_STATE
    inc l
    inc l
    inc l
    inc l
    ld [hl] JUMP_RISING
    inc l                               -- on to REC_ARC_INDEX
    ld [hl] 0x07
    pop hl
    add hl de
    dec b
    jr nz ".piece"
    ld hl (wRecord2 + REC_X)            -- pieces 2 and 4 fly to the left and start 4 px further left
    ld a [hl]
    sub a 0x04
    ld [hl] a
    ld hl (wRecord4 + REC_X)
    ld a [hl]
    sub a 0x04
    ld [hl] a
    ld hl (wRecord3 + REC_ARC_INDEX)    -- pieces 3 and 4 enter the arc nearer its top and fall sooner
    ld [hl] 0x0B
    ld hl (wRecord4 + REC_ARC_INDEX)
    ld [hl] 0x0B
    ldh a [hScrollX]                    -- MoveDebris compensates the scroll from here on
    ldh [hRecordsScrollX] a
    ld a NOISE_BREAK
    ld [wNoiseSfxRequest] a
    ld de 0x0050                        -- 50 points (BCD)
    call AddScore
    ld a JUMP_FALLING
    ld [wPlayerJumpState] a
    ret

-- Coin tile touched by the head: asks VBlank to remove it and count the coin. While a request is pending the coin
-- stays.
-- In: HL = map address of the coin. The same code is written out in the floor, wall, shot and vehicle probes.
takeCoinTile :: Asm ()
takeCoinTile = do
    label TakeCoinTile
    push hl
    pop de
    ld hl hBlockRequest
    ld a [hl]
    and a a
    ret nz                              -- a request is pending
    ld [hl] BLOCK_REQ_COIN
    inc l
    ld [hl] d
    inc l
    ld [hl] e
    ld a SFX_COIN
    ld [wSfxRequest] a
    ret

-- SECTION "Apply Block Request"

-- Carries out the pending coin and block request in the tile map. For the VBlank handler only: it writes video RAM
-- without waiting.
-- Trap: BLOCK_REQ_BOUNCE reaches .eraseCell with B not loaded. If B held BLOCK_REQ_COIN, a coin would be counted by
-- mistake.
applyBlockRequest :: Asm ()
applyBlockRequest = do
    label ApplyBlockRequest
    xor a a
    ld [wCoinDrawn] a
    ldh a [hCoinRequest]
    and a a
    call nz AddCoin
    label ".request"
    ld hl hBlockRequest
    ld a [hl]
    cp a BLOCK_REQ_ERASE
    jr z ".erase"
    cp a BLOCK_REQ_BOUNCE
    jp z ".bounceStart"
    cp a BLOCK_REQ_COIN
    jr z ".erase"
    cp a BLOCK_REQ_BOUNCE_END           -- nothing to do, or a bounce in progress (BLOCK_REQ_BOUNCING)
    ret nz
    ld [hl] 0x00
    inc l
    ld d [hl]                           -- DE = map address of the block
    inc l
    ld e [hl]
    ld a [wOAMBuffer + 4 * 11 + 2]      -- what the block becomes
    cp a TILE_PLAIN_BLOCK
    jr z ".put"
    cp a TILE_MARKED_BLOCK
    call z AddCoin                      -- the marked block pays its coin now
    ld a TILE_USED_BLOCK
    label ".put"
    ld [de] a
    ret
    label ".erase"
    ld b [hl]                           -- tested after the cell is erased
    ld [hl] 0x00
    label ".eraseCell"
    inc l
    ld d [hl]
    inc l
    ld e [hl]
    ld a TILE_BLANK
    ld [de] a
    ld a b
    cp a BLOCK_REQ_COIN
    jr z ".coin"
    ld hl (-32)                         -- the cell above the block
    add hl de
    ld a [hl]
    cp a TILE_COIN                      -- a coin on top of the block is taken too
    ret nz
    ld [hl] TILE_BLANK
    ld a SFX_COIN
    ld [wSfxRequest] a
    ld a h                              -- popup at the coin's place
    ldh [hTileAddrHi] a
    ld a l
    ldh [hTileAddrLo] a
    call TileAddrToProbe
    ldh a [hScrollX]
    ld b a
    ldh a [hProbeX]
    sub a b
    ldh [hPopupX] a
    ldh a [hProbeY]
    add a 0x14                          -- TileAddrToProbe returns Y 24 px too high: this is 4 px above the coin
    ldh [hPopupY] a
    ld a POPUP_COIN
    ldh [hPopupValue] a
    call AddCoin
    ret
    label ".bounceStart"
    ld [hl] BLOCK_REQ_BOUNCING
    jr ".eraseCell"                     -- blank the cell while the sprite shows the block
    label ".coin"
    call AddCoin
    ret
