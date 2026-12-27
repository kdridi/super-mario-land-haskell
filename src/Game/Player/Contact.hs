{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Player.Contact where

import Game.Common

-- Names used only in this module
pattern ContactDone = Sym "ContactDone"
pattern ItemContact = Sym "ItemContact"
pattern ItemPowerSound = Sym "ItemPowerSound"
pattern ItemScore = Sym "ItemScore"
pattern ItemScoreAt = Sym "ItemScoreAt"
pattern ItemMushroom = Sym "ItemMushroom"
pattern ItemGrow = Sym "ItemGrow"
pattern ItemStar = Sym "ItemStar"
pattern ItemHeart = Sym "ItemHeart"
pattern PointsByClass = Sym "PointsByClass"

source :: Source
source = sourceFile "player/contact"
    [ section "Player Contact" ROM0
        [ playerContact
        , contactDone
        , itemContact
        , itemPowerSound
        , itemScore
        , itemScoreAt
        , itemMushroom
        , itemGrow
        , itemStar
        , itemHeart
        , losePower
        , playerDies
        , pointsForObject
        , pointsByClass
        ]
    ]

-- SECTION "Player Contact"

-- The player against the objects: stomping, being hurt, taking items, losing the power or a life.

-- Tests the player against the ten object slots, the item slot first, and handles at most one contact per frame: an
-- item is taken, an object met from above is stomped, under the star any object is knocked out, and any other contact
-- may hurt.
-- Clobbers everything, hWork and hWork2 included (their second names hContactType and hContactSlotLo): never call it
-- from a sequence that uses them.
-- Trap: the code after `call Overlap` relies on what Overlap leaves: HL on the object's X, B = its right edge + 1.
playerContact :: Asm ()
playerContact = do
    label PlayerContact
    ldh a [hStompWindow]                -- frames left to continue a stomp chain
    and a a
    jr z ".scan"
    dec a
    ldh [hStompWindow] a
    label ".scan"
    ld de (-OBJ_SLOT_SIZE)              -- the scan goes down
    ld b OBJ_SLOTS
    ld hl wItemSlot
    label ".slot"
    ld a [hl]
    cp a OBJT_FREE
    jr nz ".test"
    label ".next"
    add hl de
    dec b
    jr nz ".slot"
    ret
    label ".test"
    ldh [hContactType] a
    ld a l
    ldh [hContactSlotLo] a
    push bc
    push hl
    ld bc OBJ_SIZE                      -- C = size byte, for Overlap
    add hl bc
    ld c [hl]
    inc l
    inc l                               -- OBJ_CLASS
    ld a [hl]
    ldh [hContactClass] a
    ld a [wPlayerY]
    ld b a
    ldh a [hPower]
    cp a POWER_BIG
    jr nz ".box"
    ld a [wPlayerAnim]
    cp a ANIM_CROUCH
    jr z ".box"
    ld a (-2)                           -- the big player's box is 2 px higher
    add a b
    ld b a
    label ".box"
    ld a b
    ldh [hBoxTop] a
    ld a [wPlayerY]
    add a 0x06
    ldh [hBoxBottom] a
    ld a [wPlayerX]
    ld b a
    sub a 0x03                          -- 3 px to the left ...
    ldh [hBoxLeft] a
    ld a 0x02                           -- ... 2 px to the right
    add a b
    ldh [hBoxRight] a
    pop hl
    push hl
    call Overlap
    and a a
    jp z "ContactDone.noOverlap"
    ldh a [hContactSlotLo]
    cp a (low wItemSlot)
    jp z ItemContact
    ldh a [hContactType]                -- (result not used)
    ldh a [hGameState]
    cp a GS_VEHICLE
    jr z ".noStomp"
    ld a [wStarTimer]
    and a a
    jr z ".stompZone"
    label ".noStomp"
    dec l                               -- a vehicle or the star cannot stomp
    jp ".side"
    label ".stompZone"
    ld a [wPlayerX]                     -- too far left?
    add a 0x06
    ld c [hl]                           -- HL is on OBJ_X
    dec l                               -- OBJ_Y
    sub a c
    jr c ".side"
    ld a [wPlayerX]                     -- too far right?
    sub a 0x06
    sub a b                             -- B = right edge + 1, from Overlap
    jr nc ".side"
    ld b [hl]                           -- the player must be more than 3 px higher than the object
    dec b
    dec b
    dec b
    ld a [wPlayerY]
    sub a b
    jr nc ".side"
    dec l                               -- back to the slot start
    dec l
    push hl
    ld bc OBJ_SIZE
    add hl bc
    bit 7 [hl]
    pop hl
    jr nz ContactDone                   -- a platform: see StandOnObjects
    label ".stomp"
    call PointsForObject
    call ObjectStomped
    and a a
    jr z ContactDone                    -- this type cannot be stomped
    ld hl wPlayerOnGround
    ld [hl] 0x00
    dec l
    dec l
    ld [hl] STOMP_BOUNCE_ARC
    dec l
    ld [hl] JUMP_RISING                 -- short bounce
    ld hl wPlayerAnim
    ld a [hl]
    and a 0xF0
    or a 0x04                           -- jump pose
    ld [hl] a
    label ".points"
    ld a SFX_STOMP
    ld [wSfxRequest] a
    ld a [wPlayerX]                     -- points above the player
    add a (-4)
    ldh [hPopupX] a
    ld a [wPlayerY]
    sub a 0x10
    ldh [hPopupY] a
    ldh a [hObjPoints]
    ldh [hPopupValue] a
    label ".chain"
    ldh a [hStompWindow]
    and a a
    jr z ".chainReset"                  -- chain over: start again
    ldh a [hStompChain]
    cp a 0x03
    jr z ".double"                      -- points are doubled three times at most
    inc a
    ldh [hStompChain] a
    label ".double"
    ld b a
    ldh a [hPopupValue]
    cp a 0x50                           -- 5,000 points are never doubled
    jr z ".chainReset"
    label ".doubleLoop"
    sla a                               -- not a BCD doubling: 8 (800 points) becomes $10 (1,000)
    dec b
    jr nz ".doubleLoop"
    ldh [hPopupValue] a
    label ".chainWindow"
    ld a 0x32
    ldh [hStompWindow] a                -- 50 frames for the next stomp
    jr ContactDone
    label ".chainReset"
    xor a a
    ldh [hStompChain] a
    jr ".chainWindow"
    label ".side"
    dec l
    dec l
    ld a [wStarTimer]
    and a a
    jr nz "ContactDone.starHit"
    ldh a [hPower]
    cp a POWER_HIT
    jr nc ContactDone                   -- just hit: cannot be hurt again
    call ObjectTouched
    and a a
    jr z ContactDone                    -- harmless type
    ldh a [hPower]
    and a a
    jr nz "ContactDone.losePower"
    call PlayerDies

-- End of PlayerContact after a contact. The slot (HL) and the slot counter (BC) are still on the stack.
contactDone :: Asm ()
contactDone = do
    label ContactDone
    pop hl
    pop bc
    ret
    label ".noOverlap"
    pop hl
    pop bc
    jp "PlayerContact.next"
    label ".losePower"
    call LosePower
    jr ContactDone
    label ".starHit"
    call ObjectHitByStar                -- under the star: knock the object out
    and a a
    jr z ContactDone                    -- nothing can remove this type
    jr "PlayerContact.points"

-- The player touches the item slot. An item that is still coming out of its block has no effect yet.
-- In: HL = wItemSlot + OBJ_X, stack as for ContactDone, where every path ends.
itemContact :: Asm ()
itemContact = do
    label ItemContact
    ldh a [hContactType]
    cp a OBJT_MUSHROOM
    jr z ItemMushroom
    cp a OBJT_STAR
    jr z ItemStar
    cp a OBJT_HEART
    jr z ItemHeart
    cp a OBJT_FLOWER
    jr nz ContactDone
    label ".flower"
    ldh a [hPower]
    cp a POWER_BIG
    jr nz ItemGrow                      -- for the small player the flower is a mushroom
    ldh [hFirePower] a                  -- A = POWER_BIG = 2: the player can shoot

-- Item taken: power-up sound and 1,000 points.
itemPowerSound :: Asm ()
itemPowerSound = do
    label ItemPowerSound
    ld a SFX_POWER_UP
    ld [wSfxRequest] a

-- Item taken: 1,000 points.
itemScore :: Asm ()
itemScore = do
    label ItemScore
    ld a 0x10                           -- 1,000 points (BCD hundreds)
    ldh [hPopupValue] a

-- Shows hPopupValue above the player and frees the item slot.
itemScoreAt :: Asm ()
itemScoreAt = do
    label ItemScoreAt
    ld a [wPlayerX]
    add a (-4)
    ldh [hPopupX] a
    ld a [wPlayerY]
    sub a 0x10
    ldh [hPopupY] a
    dec l                               -- back to the slot start
    dec l
    dec l
    ld [hl] OBJT_FREE
    jr ContactDone

-- Mushroom: the player grows, or only scores when he is already big.
itemMushroom :: Asm ()
itemMushroom = do
    label ItemMushroom
    ldh a [hPower]
    cp a POWER_BIG
    jr z ItemScore

-- Starts the growing flicker, which PowerGrow finishes.
itemGrow :: Asm ()
itemGrow = do
    label ItemGrow
    ld a POWER_GROWING
    ldh [hPower] a
    ld a POWER_FLICKER_FRAMES
    ldh [hTimer] a
    jr ItemPowerSound

-- Star: invincibility. It ends with the song; STAR_STEPS is only the upper limit.
itemStar :: Asm ()
itemStar = do
    label ItemStar
    ld a STAR_STEPS
    ld [wStarTimer] a
    ld a SONG_STAR
    ld [wSongRequest] a
    jr ItemScore

-- Heart: one more life.
itemHeart :: Asm ()
itemHeart = do
    label ItemHeart
    ld a POPUP_LIFE
    ldh [hPopupValue] a
    ld a SFX_EXTRA_LIFE
    ld [wSfxRequest] a
    ld a 0x01                           -- any value but LIVES_LOSE
    ld [wLivesRequest] a
    jr ItemScoreAt

-- The big player is hit: he starts to shrink (PowerShrink finishes it) and loses the fire power.
-- Clobbers A only.
losePower :: Asm ()
losePower = do
    label LosePower
    ld a POWER_HIT
    ldh [hPower] a
    xor a a
    ldh [hFirePower] a
    ld a POWER_FLICKER_FRAMES
    ldh [hTimer] a
    ld a SFX_POWER_DOWN
    ld [wSfxRequest] a
    ret

-- Starts the death sequence with the player hidden. Does nothing once the last boss is beaten (wLevelWon).
-- Clobbers A only.
playerDies :: Asm ()
playerDies = do
    label PlayerDies
    ld a [wLevelWon]
    and a a
    ret nz
    ld a GS_DEATH_FIGURE
    ldh [hGameState] a
    xor a a
    ldh [hFirePower] a
    ldh [rTMA] a                        -- normal music speed
    ld a SONG_DEATH
    ld [wSongRequest] a
    ld a REC_HIDDEN
    ld [wPlayer] a
    ld a [wPlayerY]                     -- DeathFigure starts from here
    ld [wDeathY] a
    ret

-- Looks up the points an object is worth; the caller shows them if the object is defeated.
-- In: hContactClass = its OBJ_CLASS byte. Out: hObjPoints. Keeps BC, DE, HL.
pointsForObject :: Asm ()
pointsForObject = do
    label PointsForObject
    push hl
    push de
    ldh a [hContactClass]
    and a 0xC0                          -- class in bits 6-7
    swap a                              -- shifted down to 0-3
    srl a
    srl a
    ld e a
    ld d 0x00
    ld hl PointsByClass
    add hl de
    ld a [hl]
    ldh [hObjPoints] a
    pop de
    pop hl
    ret

-- Points per class (bits 6-7 of OBJ_CLASS), in hundreds, BCD: 100, 400, 800, 5,000.
pointsByClass :: Asm ()
pointsByClass = do
    label PointsByClass
    db [0x01, 0x04, 0x08, 0x50]
