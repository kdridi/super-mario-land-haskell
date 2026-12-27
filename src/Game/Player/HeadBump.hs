{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.HeadBump where

import Game.Common

-- Names used only in this module
pattern PASS_LIST_END = Sym "PASS_LIST_END"
pattern PassThroughLists = Sym "PassThroughLists"
pattern PassThroughTilesWorld1 = Sym "PassThroughTilesWorld1"
pattern PassThroughTilesWorld2 = Sym "PassThroughTilesWorld2"
pattern PassThroughTilesWorld3 = Sym "PassThroughTilesWorld3"
pattern PassThroughTilesWorld4 = Sym "PassThroughTilesWorld4"
pattern PassThroughTilesExtra = Sym "PassThroughTilesExtra"

source :: Source
source = sourceFileWith "player/head_bump" constants
    [ section "Head Bump" ROM0
        [ headBump
        ]
    , section "Pass Through Tile" ROM0
        [ passThroughTile
        , passThroughLists
        , passThroughTilesWorld1
        , passThroughTilesWorld2
        , passThroughTilesWorld3
        , passThroughTilesWorld4
        , passThroughTilesExtra
        ]
    ]

constants :: Asm ()
constants = do
    equ PASS_LIST_END 0xFD              -- end of a list of pass-through tiles

-- SECTION "Head Bump"

-- The player's head against blocks and ceilings.

-- Tests the tile above the head of a rising player and jumps to the routine of the block he hits (Game/Player/Blocks.hs); any
-- other solid tile ends the rise.
-- The two probes, X + 2 then X - 2, are narrower than the player: he slips past the corner of a block. Clobbers
-- everything.
headBump :: Asm ()
headBump = do
    label HeadBump
    ld a [wPlayerJumpState]
    cp a JUMP_RISING
    ret nz
    ld hl wPlayerY
    ld a [hli]
    add a (-3)                          -- 3 px above the player's Y
    ldh [hProbeY] a
    ldh a [hScrollX]
    ld b [hl]
    add a b
    add a 0x02                          -- right probe
    ldh [hProbeX] a
    call ReadTileAtProbe
    cp a TILE_HIDDEN_BLOCK
    jp z BumpHiddenBlock
    cp a TILE_SOLID_MIN
    jr nc ".solid"
    ldh a [hProbeX]
    add a (-4)                          -- left probe
    ldh [hProbeX] a
    call ReadTileAtProbe
    cp a TILE_HIDDEN_BLOCK
    jp z BumpHiddenBlock
    cp a TILE_SOLID_MIN
    ret c
    label ".solid"
    call PassThroughTile
    and a a
    ret z
    cp a TILE_PLAIN_BLOCK
    jr z BumpPlainBlock
    cp a TILE_COIN
    jp z TakeCoinTile
    cp a TILE_MARKED_BLOCK
    jr z BumpMarkedBlock
    cp a TILE_DISGUISED_BLOCK
    jp z BumpDisguisedBlock
    label ".stopRise"
    ld a JUMP_FALLING
    ld [wPlayerJumpState] a
    ld a SFX_BUMP
    ld [wSfxRequest] a
    ret

-- SECTION "Pass Through Tile"

-- Tiles that look solid by their number but let the player through, a list per world. Used by the head and wall probes
-- only: the player can stand on them.
-- In: A = tile id. Out: A = 0 if it is in the list, otherwise unchanged. Keeps HL.
passThroughTile :: Asm ()
passThroughTile = do
    label PassThroughTile
    push hl
    push af
    ld b a
    ldh a [hLevel]                      -- world number
    and a 0xF0
    swap a
    dec a
    sla a
    ld e a
    ld d 0x00
    ld hl PassThroughLists
    add hl de
    ld e [hl]
    inc hl
    ld d [hl]
    label ".scan"
    ld a [de]
    cp a PASS_LIST_END
    jr z ".notListed"
    cp a b
    jr z ".listed"
    inc de
    jr ".scan"
    label ".notListed"
    pop af
    pop hl
    ret
    label ".listed"
    pop af
    pop hl
    xor a a
    ret

-- The lists by world. The fifth has no world.
passThroughLists :: Asm ()
passThroughLists = do
    label PassThroughLists
    dw [PassThroughTilesWorld1]
    dw [PassThroughTilesWorld2]
    dw [PassThroughTilesWorld3]
    dw [PassThroughTilesWorld4]
    dw [PassThroughTilesExtra]

passThroughTilesWorld1 :: Asm ()
passThroughTilesWorld1 = do
    label PassThroughTilesWorld1
    db [0x68, 0x69, 0x6A, 0x7C, PASS_LIST_END]

passThroughTilesWorld2 :: Asm ()
passThroughTilesWorld2 = do
    label PassThroughTilesWorld2
    db [0x60, 0x61, 0x63, 0x7C, PASS_LIST_END]

passThroughTilesWorld3 :: Asm ()
passThroughTilesWorld3 = do
    label PassThroughTilesWorld3
    db [0x7C, PASS_LIST_END]

passThroughTilesWorld4 :: Asm ()
passThroughTilesWorld4 = do
    label PassThroughTilesWorld4
    db [0x7C, PASS_LIST_END]

passThroughTilesExtra :: Asm ()
passThroughTilesExtra = do
    label PassThroughTilesExtra
    db [0x7C, PASS_LIST_END]
