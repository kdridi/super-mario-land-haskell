{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Objects.Draw where

import Game.Common

-- Names used only in this module
pattern HideUnusedSprites = Sym "HideUnusedSprites"
pattern DrawObject = Sym "DrawObject"

source :: Source
source = sourceFile "objects/draw"
    [ section "Draw Slots" ROM0
        [ drawSlots
        , hideUnusedSprites
        , drawObject
        ]
    ]

-- SECTION "Draw Slots"

-- Last step of the work on the objects in a frame: free the slots of the objects that left the screen and write the others
-- into the sprite buffer. The objects share sprites 20-39. When these are used up the remaining objects are not drawn:
-- their order never changes, so the objects in the last slots are the ones that disappear.

-- Draws every object, frees those that have left the screen, and hides the sprites that are left over.
-- Trap: when all the object sprites are used, the routine returns at once; the slots that follow are not checked for
-- leaving the screen in this frame.
drawSlots :: Asm ()
drawSlots = do
    label DrawSlots
    xor a a
    ld [wObjSpriteCount] a
    ld c 0x00                           -- C = slot number
    label ".nextSlot"
    ld a [wObjSpriteCount]
    cp a OBJ_SPRITES_MAX
    ret nc
    push bc
    ld a c
    swap a                              -- * OBJ_SLOT_SIZE
    ld hl wObjSlots
    ld l a
    ld a [hl]
    inc a                               -- OBJT_FREE + 1 = 0
    jr z ".slotDone"
    ld a c
    call LoadSlot
    ldh a [hObjX]
    cp a OBJ_GONE_X
    jr c ".checkY"
    label ".free"
    ld a OBJT_FREE
    ldh [hObj] a
    ld a c
    call SaveSlot
    jr ".slotDone"
    label ".checkY"
    ldh a [hObjY]
    cp a OBJ_GONE_Y
    jr nc ".free"
    call DrawObject
    label ".slotDone"
    pop bc
    inc c
    ld a c
    cp a OBJ_SLOTS
    jr nz ".nextSlot"
    -- falls through

-- Moves the object sprites that were not used in this frame below the screen.
hideUnusedSprites :: Asm ()
hideUnusedSprites = do
    label HideUnusedSprites
    ld hl (wOAMBuffer + 4 * 20)
    ld a [wObjSpriteCount]
    rlca                                -- 4 bytes per sprite
    rlca
    ld d 0x00
    ld e a
    add hl de
    label ".nextSprite"
    ld a l
    cp a (low (wOAMBuffer + 4 * 40))
    jp nc ".done"
    ld a SPRITE_Y_HIDDEN
    ld [hl] a
    inc hl
    inc hl
    inc hl
    inc hl
    jr ".nextSprite"
    label ".done"
    ret

-- Adds the picture of the object in hObj to the sprite buffer. The format of the sprite lists is described in
-- Game/Objects/Data/Sprites.hs.
-- In:   hObjY, hObjX, hObjDir, hObjFrame, wObjSpriteCount
-- Out:  wObjSpriteCount advanced; an object that does not fit is cut
-- Trap: hObjY and hObjX serve as the drawing cursor, so hObj must not be saved into its slot afterwards.
drawObject :: Asm ()
drawObject = do
    label DrawObject
    xor a a
    ld [wDrawAttr] a
    ld hl (wOAMBuffer + 4 * 20)
    ld a [wObjSpriteCount]
    rlca                                -- 4 bytes per sprite
    rlca
    ld d 0x00
    ld e a
    add hl de
    ld b h                              -- BC = next free sprite
    ld c l
    ld hl ObjSpriteTable
    ldh a [hObjDir]
    and a DIR_RIGHT
    jr nz ".findList"
    ld hl ObjSpriteTableLeft
    label ".findList"
    ldh a [hObjFrame]
    rlca                                -- word index
    ld d 0x00
    ld e a
    add hl de
    ld a [hli]
    ld e a
    ld a [hl]
    ld d a
    ld h d                              -- HL = sprite list
    ld l e
    label ".nextTile"
    ld a [wObjSpriteCount]
    cp a OBJ_SPRITES_MAX
    ret nc
    label ".nextByte"
    ld a [hl]
    cp a SPR_END
    ret z
    bit 7 a
    jr nz ".tile"
    -- Cursor byte. Doubled, SPR_XFLIP, SPR_YFLIP and SPR_BEHIND are the attribute bits of the hardware; SPR_UP would land on
    -- the palette bit, which is cleared.
    rlca
    res 4 a
    ld [wDrawAttr] a
    ld a [hl]
    bit 3 a                             -- SPR_UP
    jr z ".down"
    ldh a [hObjY]
    sub a 0x08
    ldh [hObjY] a
    ld a [hl]
    label ".down"
    bit 2 a                             -- SPR_DOWN
    jr z ".left"
    ldh a [hObjY]
    add a 0x08
    ldh [hObjY] a
    ld a [hl]
    label ".left"
    bit 1 a                             -- SPR_LEFT
    jr z ".right"
    ldh a [hObjX]
    sub a 0x08
    ldh [hObjX] a
    ld a [hl]
    label ".right"
    bit 0 a                             -- SPR_RIGHT
    jr z ".cursorDone"
    ldh a [hObjX]
    add a 0x08
    ldh [hObjX] a
    label ".cursorDone"
    inc hl
    jr ".nextByte"
    label ".tile"
    ldh a [hObjY]
    ld [bc] a
    inc bc
    ldh a [hObjX]
    ld [bc] a
    inc bc
    ld a [hl]
    ld [bc] a
    inc bc
    ld a [wDrawAttr]
    ld [bc] a
    inc bc
    inc hl
    ld a [wObjSpriteCount]
    inc a
    ld [wObjSpriteCount] a
    jr ".nextTile"
