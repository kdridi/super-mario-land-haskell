{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Ending.WorldEnd where

import Game.Common

-- Names used only in this module
pattern LEVEL_INDEX_ROOM = Sym "LEVEL_INDEX_ROOM"
pattern FRAME_DAISY = Sym "FRAME_DAISY"
pattern WorldEndText = Sym "WorldEndText"
pattern CopyPuffSprites = Sym "CopyPuffSprites"
pattern PuffSpritesSmall = Sym "PuffSpritesSmall"
pattern PuffSpritesLarge = Sym "PuffSpritesLarge"

source :: Source
source = sourceFileWith "ending/world_end" constants
    [ section "World End Entry" ROM0
        [ worldEndEntry
        , nextLevelWorld1Tiles
        ]
    , section "Bonus Exit" ROM0
        [ bonusExit
        , worldEndWait
        , worldEndFindGate
        , worldEndOpenGate
        , worldEndUnlock
        , worldEndWalkIn
        , walkRight
        , worldEndRoom
        , placeRoomActors
        , worldEndScroll
        , worldEndApproach
        , worldEndMessage
        , textPrinter
        , worldEndText
        , worldEndBlink
        , copyPuffSprites
        , puffSpritesSmall
        , puffSpritesLarge
        ]
    ]

constants :: Asm ()
constants = do
    equ LEVEL_INDEX_ROOM 0x0C           -- hLevelIndex of the world-end room, with bank 3 mapped
    equ FRAME_DAISY 0x22                -- frame number in FrameTable

-- SECTION "World End Entry"

-- End of a world: the gate behind the boss opens, Mario walks into a small room where Daisy waits, a message is
-- printed, and she turns into a fly that hops away. In world 4 the ending takes over at once instead.

-- Enter the sequence after the third level of a world. The room is entry 12 of the level tables of bank 3; the real
-- level index waits in hWork until WorldEndScroll puts it back.
-- In: A = GS_WORLD_END_WAIT. Clobbers A, HL.
worldEndEntry :: Asm ()
worldEndEntry = do
    label WorldEndEntry
    ldh [hGameState] a
    ld a (bank SoundResetEntry)
    ld [rROMB] a
    ldh [hCurBank] a
    ld hl hLevelIndex
    ld a [hl]
    ldh [hWork] a
    ld [hl] LEVEL_INDEX_ROOM
    inc l                               -- hLevelScreen, then hLevelColumn
    xor a a
    ld [hli] a
    ld [hli] a
    ldh [hScrollPhase] a
    inc l                               -- hColumnDest
    inc l
    ld a [hl]
    ldh [hGateCellLo] a                 -- the gate is found from it
    ld a 0x06
    ldh [hTimer] a
    ldh a [hLevel]
    and a 0xF0
    cp a 0x40                           -- world 4: the ending
    ret nz
    xor a a
    ldh [hWork] a                       -- shake toggle
    ld a 0x01
    ld [wEndingFlag] a
    ld a 0xBF                           -- first dissolve mask
    ldh [hWork2] a
    ld a 0xFF                           -- 255 frames
    ldh [hTimer] a
    ld a GS_ENDING_DISSOLVE
    ldh [hGameState] a
    call SoundResetEntry                -- silence
    ret

-- Branch of NextLevel for world 1, placed here by the original: turn the display off and load the common tiles.
-- In: C = bank of the level.
nextLevelWorld1Tiles :: Asm ()
nextLevelWorld1Tiles = do
    label NextLevelWorld1Tiles
    di
    ld a c
    ld [rROMB] a
    ldh [hCurBank] a
    xor a a
    ldh [rLCDC] a
    call LoadCommonTiles
    jp NextLevelDone

-- SECTION "Bonus Exit"

-- GS_BONUS_EXIT: leave the bonus game: redraw the status bar with the display off, then the next level. Interrupts
-- are masked while the display is off.
bonusExit :: Asm ()
bonusExit = do
    label BonusExit
    di
    xor a a
    ldh [rLCDC] a
    call DrawStatusBarRows
    call DrawCoins
    call DrawLives
    xor a a
    ldh [rIF] a                         -- drop the interrupts that became pending meanwhile
    ld a LCDC_GAME
    ldh [rLCDC] a
    ei
    ld a GS_NEXT_LEVEL
    ldh [hGameState] a
    ldh [hScoreDirty] a                 -- any non-zero value: the score is redrawn too
    ret

-- The states of the world end, in order: WorldEndWait, FindGate, OpenGate, Unlock, WalkIn, Room, Scroll, Approach,
-- Message, Blink, WalkOff. They are called once per frame, take no input and clobber everything; hTimer is the delay
-- set by the previous state.

-- GS_WORLD_END_WAIT: keep the objects and the player alive while hTimer runs, then arm 64 frames.
worldEndWait :: Asm ()
worldEndWait = do
    label WorldEndWait
    ldh a [hTimer]
    and a a
    jr z ".done"
    call DecodeColumn
    xor a a
    ld [wLevelBlock] a                  -- no new objects
    call ObjectsFrame
    call DrawPlayerRecords
    ret
    label ".done"
    ld a 0x40                           -- 64 frames
    ldh [hTimer] a
    ld hl hGameState
    inc [hl]
    ret

-- GS_WORLD_END_FIND_GATE: compute the lowest cell of the gate: map row 11, two columns to the left of the column
-- where the level ended (hGateCellLo = low byte of its address in map row 2).
worldEndFindGate :: Asm ()
worldEndFindGate = do
    label WorldEndFindGate
    xor a a
    ld [wLevelBlock] a
    call ObjectsFrame
    ldh a [hTimer]
    and a a
    ret nz
    ldh a [hGateCellLo]
    sub a 0x02
    cp a 0x40                           -- left of column 0: back to the end of row 2
    jr nc ".row"
    add a 0x20
    label ".row"
    ld l a
    ld h (high vBGMap0)
    -- nine rows further down; only the low byte is kept, the page is $99 there
    ld de (32 * 9)
    add hl de
    ld a l
    ldh [hGateCellLo] a
    ld a 0x05                           -- four cells: WorldEndOpenGate decrements first
    ldh [hWork2] a
    ld a 0x08
    ldh [hTimer] a
    ld hl hGameState
    inc [hl]
    ret

-- GS_WORLD_END_OPEN_GATE: blank the four cells of the gate from the bottom up, one every 8 frames with a sound, then
-- silence the music.
worldEndOpenGate :: Asm ()
worldEndOpenGate = do
    label WorldEndOpenGate
    ldh a [hTimer]
    and a a
    ret nz
    ldh a [hWork2]
    dec a
    jr z ".done"
    ldh [hWork2] a
    ldh a [hGateCellLo]
    ld l a
    ld h 0x99
    sub a 0x20                          -- one row up
    ldh [hGateCellLo] a
    label ".wait"
    ldh a [rSTAT]                       -- wait for HBlank
    and a STAT_MODE_MASK
    jr nz ".wait"
    ld [hl] TILE_BLANK
    ld a 0x08
    ldh [hTimer] a
    ld a SFX_ITEM_OUT
    ld [wSfxRequest] a
    ret
    label ".done"
    ld a 0x10
    ldh [hTimer] a
    ld a (bank SoundResetEntry)
    ldh [hCurBank] a
    ld [rROMB] a
    call SoundResetEntry
    ld hl hGameState
    inc [hl]
    ret

-- GS_WORLD_END_UNLOCK: let the camera scroll again, put the player on the ground, and stop the scroll from following
-- him (hInRoom).
worldEndUnlock :: Asm ()
worldEndUnlock = do
    label WorldEndUnlock
    ldh a [hTimer]
    and a a
    ret nz
    xor a a
    ld [wPastLevelEnd] a
    ld [wPlayerJumpState] a             -- JUMP_NONE
    inc a
    ldh [hInRoom] a
    ld hl hGameState
    inc [hl]
    ret

-- GS_WORLD_END_WALK_IN, GS_ENDING_WALK_IN: the player walks out through the gate, to X $C0.
worldEndWalkIn :: Asm ()
worldEndWalkIn = do
    label WorldEndWalkIn
    call WalkRight
    ld a [wPlayerX]
    cp a 0xC0
    ret c
    ld a 0x20                           -- 32 frames
    ldh [hTimer] a
    ld hl hGameState
    inc [hl]
    ret

-- One frame of walking to the right, as if Right were held.
walkRight :: Asm ()
walkRight = do
    label WalkRight
    ld a PAD_RIGHT
    ldh [hJoyHeld] a
    ld a [wPlayerAnim]
    and a 0x0F                          -- pose
    cp a 0x0A                           -- poses $0A and up: in a vehicle, no floor
    call c FloorProbe
    call MovePlayer
    ret

-- GS_WORLD_END_ROOM: place the two actors and start the music; the room scrolls in next.
worldEndRoom :: Asm ()
worldEndRoom = do
    label WorldEndRoom
    ldh a [hTimer]
    and a a
    ret nz
    call PlaceRoomActors
    xor a a
    ldh [hColumnState] a                -- COLUMN_IDLE
    ldh [hScrollPhase] a
    ld a 0xA1                           -- 161 frames of scroll
    ldh [hTimer] a
    ld a SONG_WORLD_END
    ld [wSongRequest] a
    ld hl hGameState
    inc [hl]
    ret

-- Put the player at X $B0, standing, and Daisy (wRecord1) at X 0, facing left. WorldEndScroll then moves both 161 px
-- to the left: he ends at the left of the screen and she, wrapped around, in the middle, facing him.
-- Clobbers A, B, DE, HL.
placeRoomActors :: Asm ()
placeRoomActors = do
    label PlaceRoomActors
    ld hl wPlayerY
    ld [hl] 0x7E
    inc l
    ld [hl] 0xB0
    inc l
    ld a [hl]
    and a 0xF0                          -- keep the size, pose 0: standing
    ld [hl] a
    ld hl wRecord1
    ld de PlayerTemplate
    ld b 0x10                           -- one sprite record
    label ".copy"
    ld a [de]
    ld [hli] a
    inc de
    dec b
    jr nz ".copy"
    ld hl (wRecord1 + REC_Y)
    ld [hl] 0x7E
    inc l
    ld [hl] 0x00
    inc l
    ld [hl] FRAME_DAISY
    inc l                               -- REC_FLIP
    inc l
    ld [hl] OAMF_XFLIP
    ret

-- GS_WORLD_END_SCROLL: scroll the room in, 1 px per frame while hTimer runs. Both actors move 1 px left to stay in
-- place on the background.
worldEndScroll :: Asm ()
worldEndScroll = do
    label WorldEndScroll
    ldh a [hTimer]
    and a a
    jr z ".done"
    ld hl hScrollX
    inc [hl]
    call DecodeNextColumn
    ld hl wPlayerX
    dec [hl]
    ld hl (wRecord1 + REC_X)
    dec [hl]
    label ".draw"
    call DrawPlayerRecords
    ret
    label ".done"
    ldh a [hWork]                       -- the real level index, kept by WorldEndEntry
    ldh [hLevelIndex] a
    ld hl hGameState
    inc [hl]
    ret

-- GS_WORLD_END_APPROACH: the player walks up to X $4C; the position of the message is computed from that of the
-- gate.
worldEndApproach :: Asm ()
worldEndApproach = do
    label WorldEndApproach
    ld a PAD_RIGHT
    ldh [hJoyHeld] a
    call FloorProbe
    call MovePlayer
    ld a [wPlayerX]
    cp a 0x4C
    ret c
    ld a [wPlayerAnim]
    and a 0xF0                          -- standing
    ld [wPlayerAnim] a
    ldh a [hGateCellLo]                 -- from row 7 to row 5, four columns right
    sub a 0x40
    add a 0x04
    ld b a
    and a 0xF0                          -- past the last column, in row 6?
    cp a 0xC0
    ld a b
    jr nz ".pos"
    sub a 0x20                          -- then back to row 5
    label ".pos"
    ldh [hTextPosLo] a
    ld a (high vBGMap0)
    ldh [hTextPosHi] a
    xor a a
    ldh [hWork] a                       -- first character
    ld hl hGameState
    inc [hl]
    jr "WorldEndScroll.draw"

-- GS_WORLD_END_MESSAGE: print the message, then hide Daisy and start her transformation.
worldEndMessage :: Asm ()
worldEndMessage = do
    label WorldEndMessage
    ld hl WorldEndText
    call TextPrinter
    cp a TEXT_END
    ret nz
    ld hl hGameState
    inc [hl]
    ld a REC_HIDDEN
    ld [wRecord1] a                     -- Daisy
    ld a 0x08
    ldh [hTimer] a
    ld a 0x08                           -- WorldEndBlink: seven steps
    ldh [hWork] a
    ld a SONG_MESSAGE
    ld [wSongRequest] a
    ret

-- Typewriter: print at most one character per call, then set hTimer to 12 frames. Returns at once while hTimer runs.
-- In: HL = text, hWork = index of the next byte (cleared by the caller before the first call), hTextPosHi /
-- hTextPosLo = tile-map address of the next character. Out: A = TEXT_END when the text is finished; any other value
-- means not yet. Clobbers everything.
-- A text is a list of tile ids. TEXT_SKIP is followed by an offset (0-255) added to the position, then by a
-- character: this is how a new line starts. The position wraps inside its 32-cell row. Limit: the high byte of the
-- address is saved before the wrap, so the last cell of map rows 7, 15, 23 and 31 must not be written.
textPrinter :: Asm ()
textPrinter = do
    label TextPrinter
    ldh a [hTimer]
    and a a
    ret nz                              -- frames left, never TEXT_END
    ldh a [hWork]
    ld e a
    ld d 0x00
    add hl de
    ld a [hl]
    ld b a
    cp a TEXT_SKIP
    jr z ".skip"
    cp a TEXT_END
    ret z
    ldh a [hTextPosHi]
    ld h a
    ldh a [hTextPosLo]
    ld l a
    label ".put"
    ldh a [rSTAT]                       -- wait for HBlank
    and a STAT_MODE_MASK
    jr nz ".put"
    label ".waitWrite"
    -- second wait, so that the write starts near the beginning of a blanking period and not at its end
    ldh a [rSTAT]
    and a STAT_MODE_MASK
    jr nz ".waitWrite"
    ld [hl] b
    inc hl
    ld a h                              -- before the wrap: see the limit above
    ldh [hTextPosHi] a
    ld a l                              -- low five bits 0: past the end of the row
    and a 0x0F
    jr nz ".sameRow"
    bit 4 l
    jr nz ".sameRow"
    ld a l
    sub a 0x20                          -- back to its first cell
    label ".next"
    ldh [hTextPosLo] a
    inc e
    ld a e
    ldh [hWork] a
    ld a 0x0C
    ldh [hTimer] a
    ret
    label ".sameRow"
    ld a l
    jr ".next"
    label ".skip"
    inc hl
    ld a [hli]
    ld c a
    ld b 0x00
    ld a [hl]                           -- the character ...
    push af
    ldh a [hTextPosHi]
    ld h a
    ldh a [hTextPosLo]
    ld l a
    add hl bc
    pop bc                              -- ... now in B
    inc de
    inc de
    jr ".put"

worldEndText :: Asm ()
worldEndText = do
    label WorldEndText
    db [str "THANK YOU MARIO.", TEXT_SKIP]
    db [0x73, str "OH! DAISY", TEXT_END]

-- GS_WORLD_END_BLINK: Daisy turns into the fly behind a puff that alternates between two sizes: seven steps of 8
-- frames, with a noise on the even ones.
worldEndBlink :: Asm ()
worldEndBlink = do
    label WorldEndBlink
    ldh a [hTimer]
    and a a
    ret nz
    ldh a [hWork]                       -- steps left
    dec a
    jr z ".done"
    ldh [hWork] a
    and a 0x01
    ld hl PuffSpritesSmall
    jr nz ".copy"
    ld hl PuffSpritesLarge
    ld a NOISE_BLINK
    ld [wNoiseSfxRequest] a
    label ".copy"
    call CopyPuffSprites
    ld a 0x08
    ldh [hTimer] a
    ret
    label ".done"
    ld hl wRecord1
    ld [hl] 0x00                        -- shown again, now as the fly
    ld hl hGameState
    inc [hl]
    ret

-- Copy four sprites over those of wRecord1 (OAM entries 7-10).
-- In: HL = source. Clobbers A, B, DE, HL.
copyPuffSprites :: Asm ()
copyPuffSprites = do
    label CopyPuffSprites
    ld de (wOAMBuffer + 4 * 7)
    ld b 0x10
    label ".loop"
    ld a [hli]
    ld [de] a
    inc e
    dec b
    jr nz ".loop"
    ret

-- Y, X, tile, flags. One quarter of the puff, mirrored for the other three.
puffSpritesSmall :: Asm ()
puffSpritesSmall = do
    label PuffSpritesSmall
    db [0x78, 0x58, 0x06, 0x00]
    db [0x78, 0x60, 0x06, 0x20]
    db [0x80, 0x58, 0x06, 0x40]
    db [0x80, 0x60, 0x06, 0x60]

puffSpritesLarge :: Asm ()
puffSpritesLarge = do
    label PuffSpritesLarge
    db [0x78, 0x58, 0x07, 0x00]
    db [0x78, 0x60, 0x07, 0x20]
    db [0x80, 0x58, 0x07, 0x40]
    db [0x80, 0x60, 0x07, 0x60]
