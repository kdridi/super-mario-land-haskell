{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Objects.Events where

import Game.Common

-- Names used only in this module
pattern HITS_MASK = Sym "HITS_MASK"

source :: Source
source = sourceFileWith "objects/events" constants
    [ section "Object Stomped" ROM0
        [ objectStomped
        , objectBumped
        , objectTouched
        , objectHitBySuperball
        , objectHitByVehicleShot
        , objectHitByStar
        , allObjectsVanish
        ]
    ]

constants :: Asm ()
constants = do
    equ HITS_MASK 0x3F                  -- OBJ_CLASS: shots the object still absorbs

-- SECTION "Object Stomped"

-- What happens to an object when it is stomped, bumped, touched or shot. The answer is in ObjEventTable: one row for each
-- type, one column for each event, with the type that replaces the object. The rules common to these routines:
-- In:    HL = object slot
-- Out:   A = 0 nothing happened, $FF the object was replaced
-- Trap:  HL is only kept where the header says so; DE is lost.

-- The player jumped on the object, or stands on it if it is a platform.
-- Keeps: HL
objectStomped :: Asm ()
objectStomped = do
    label ObjectStomped
    push hl
    ld a [hl]
    ld e a
    ld d 0x00
    ld l a
    ld h 0x00
    sla e                               -- HL = 5 * type
    rl d
    sla e
    rl d
    add hl de
    ld de ObjEventTable
    add hl de
    ld a [hl]                           -- column 1
    pop hl
    and a a
    ret z
    push hl
    ld [hl] a
    call InitObject
    ld a 0xFF
    pop hl
    ret

-- The block under the object was bumped.
objectBumped :: Asm ()
objectBumped = do
    label ObjectBumped
    push hl
    ld a [hl]
    ld e a
    ld d 0x00
    ld l a
    ld h 0x00
    sla e                               -- HL = 5 * type
    rl d
    sla e
    rl d
    add hl de
    ld de ObjEventTable
    add hl de
    inc hl
    ld a [hl]                           -- column 2
    pop hl
    and a a
    ret z
    ld [hl] a
    call InitObject
    ld a 0xFF
    ret

-- The player touched the object.
-- Out:   A = EV_HURTS when that hurts the player, else 0
objectTouched :: Asm ()
objectTouched = do
    label ObjectTouched
    push hl
    ld a [hl]
    ld e a
    ld d 0x00
    ld l a
    ld h 0x00
    sla e                               -- HL = 5 * type
    rl d
    sla e
    rl d
    add hl de
    ld de ObjEventTable
    add hl de
    inc hl
    inc hl
    ld a [hl]                           -- column 3
    pop hl
    cp a EV_HURTS
    ret z
    and a a
    ret z
    ld [hl] a                           -- a type here would replace the object; the table has none
    call InitObject
    xor a a
    ret

-- The superball hit the object (levels on foot).
-- Out:   also A = $FE: the object absorbed the shot
objectHitBySuperball :: Asm ()
objectHitBySuperball = do
    label ObjectHitBySuperball
    push hl
    ld a l
    add a OBJ_CLASS
    ld l a
    ld a [hl]
    and a HITS_MASK
    jr z ".replace"
    ld a [hl]
    dec a                               -- one shot less to absorb
    ld [hl] a
    pop hl
    ld a [hl]
    cp a OBJT_HIYOIHOI
    jr z ".bossHit"
    cp a OBJT_KING_TOTOMESU
    jr z ".bossHit"
    jr ".absorbed"
    label ".bossHit"
    ld a WAVE_SFX_HIT
    ld [wWaveSfxRequest] a
    label ".absorbed"
    ld a 0xFE                           -- absorbed
    ret
    label ".replace"
    pop hl
    push hl
    ld a [hl]
    ld e a
    ld d 0x00
    ld l a
    ld h 0x00
    sla e                               -- HL = 5 * type
    rl d
    sla e
    rl d
    add hl de
    ld de ObjEventTable
    add hl de
    inc hl
    inc hl
    inc hl
    ld a [hl]                           -- column 4
    pop hl
    and a a
    ret z
    ld [hl] a
    call InitObject
    ld a 0xFF
    ret

-- A shot hit the object in a vehicle level. When TATANGA is destroyed the game is won.
-- Out:   also A = $FE: the object absorbed the shot
objectHitByVehicleShot :: Asm ()
objectHitByVehicleShot = do
    label ObjectHitByVehicleShot
    push hl
    ld a l
    add a OBJ_CLASS
    ld l a
    ld a [hl]
    and a HITS_MASK
    jr z ".replace"
    ld a [hl]
    dec a                               -- one shot less to absorb
    ld [hl] a
    pop hl
    ld a [hl]
    cp a OBJT_DRAGONZAMASU
    jr z ".bossHit"
    cp a OBJT_BIOKINTON
    jr z ".bossHit"
    cp a OBJT_TATANGA
    jr z ".tatangaHit"
    jr ".absorbed"
    label ".tatangaHit"
    ld a NOISE_EXPLODE
    ld [wNoiseSfxRequest] a
    jr ".absorbed"
    label ".bossHit"
    ld a WAVE_SFX_HIT
    ld [wWaveSfxRequest] a
    label ".absorbed"
    ld a 0xFE                           -- absorbed
    ret
    label ".replace"
    pop hl
    push hl
    ld a [hl]
    cp a OBJT_TATANGA
    jr nz ".lookup"
    ld [wLevelWon] a                    -- any value but 0
    label ".lookup"
    ld a [hl]
    ld e a
    ld d 0x00
    ld l a
    ld h 0x00
    sla e                               -- HL = 5 * type
    rl d
    sla e
    rl d
    add hl de
    ld de ObjEventTable
    add hl de
    inc hl
    inc hl
    inc hl
    inc hl
    ld a [hl]                           -- column 5
    pop hl
    and a a
    ret z
    ld [hl] a
    call InitObject
    ld a 0xFF
    ret

-- The invincible player touched the object: same effect as a shot in a vehicle level, but nothing is absorbed.
-- Trap:  TATANGA destroyed this way does not set wLevelWon.
objectHitByStar :: Asm ()
objectHitByStar = do
    label ObjectHitByStar
    push hl
    ld a [hl]
    ld e a
    ld d 0x00
    ld l a
    ld h 0x00
    sla e                               -- HL = 5 * type
    rl d
    sla e
    rl d
    add hl de
    ld de ObjEventTable
    add hl de
    inc hl
    inc hl
    inc hl
    inc hl
    ld a [hl]                           -- column 5
    pop hl
    and a a
    ret z
    ld [hl] a
    call InitObject
    ld a 0xFF
    ret

-- Turns every object on the screen into a puff of smoke, where it is, with a noise. Used at the end of the boss levels and
-- by the script command SCR_ALL_VANISH: this is why hObj, the object whose script is running, is changed as well.
allObjectsVanish :: Asm ()
allObjectsVanish = do
    label AllObjectsVanish
    ld hl wObjSlots
    label ".nextSlot"
    ld a [hl]
    cp a OBJT_FREE
    jr z ".slotDone"
    push hl
    ld [hl] OBJT_VANISH
    inc hl
    inc hl
    inc hl
    inc hl
    ld [hl] 0x00                        -- OBJ_SCRIPT_POS
    inc hl
    inc hl
    inc hl
    inc hl
    inc hl
    ld [hl] 0x00                        -- OBJ_SPEED
    inc hl
    inc hl
    ld [hl] 0x00                        -- OBJ_CARRY
    pop hl
    label ".slotDone"
    ld a l
    add a OBJ_SLOT_SIZE
    ld l a
    cp a (OBJ_SLOTS * OBJ_SLOT_SIZE)
    jr c ".nextSlot"
    ld a OBJT_VANISH
    ldh [hObj] a
    xor a a
    ldh [hObjScriptPos] a
    ldh [hObjEdge] a
    inc a                               -- NOISE_EXPLODE
    ld [wNoiseSfxRequest] a
    ret
