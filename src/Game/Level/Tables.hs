{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}

module Game.Level.Tables where

import Game.Common

-- Names used only in this module
pattern LevelScreensTable_Bank1 = Sym "LevelScreensTable_Bank1"
pattern EnemyListTable_Bank1 = Sym "EnemyListTable_Bank1"
pattern LevelScreensTable_Bank3 = Sym "LevelScreensTable_Bank3"
pattern EnemyListTable_Bank3 = Sym "EnemyListTable_Bank3"

source :: Source
source = sourceFile "level/tables"
    [ section "Level Screens Table Bank1" ROMX
        [ levelScreensTable_Bank1
        , enemyListTable_Bank1
        ]
    , section "Level Screens Table Bank2" ROMX
        [ levelScreensTable_Bank2
        , enemyListTable_Bank2
        ]
    , section "Level Screens Table Bank3" ROMX
        [ levelScreensTable_Bank3
        , enemyListTable_Bank3
        ]
    , section "Pipe Table" ROMX
        [ pipeTable
        , blockTable
        ]
    ]

-- SECTION "Level Screens Table Bank1"

-- Where to find the data of each level. Banks 1-3 all begin with the same two tables, at the same addresses: the
-- screen lists, indexed by hLevelIndex, then the enemy lists. The code always uses the labels of bank 2, with the bank
-- of the level mapped. Entries for levels of another bank are fillers that repeat the lists of the bank.

levelScreensTable_Bank1 :: Asm ()
levelScreensTable_Bank1 = do
    label LevelScreensTable_Bank1
    dw [Level_2_1_Screens]              -- 1-1, not in this bank
    dw [Level_2_2_Screens]              -- 1-2, not in this bank
    dw [Level_2_3_Screens]              -- 1-3, not in this bank
    dw [Level_2_1_Screens]              -- 2-1
    dw [Level_2_2_Screens]              -- 2-2
    dw [Level_2_3_Screens]              -- 2-3
    dw [Level_2_1_Screens]              -- 3-1, not in this bank
    dw [Level_2_2_Screens]              -- 3-2, not in this bank
    dw [Level_2_3_Screens]              -- 3-3, not in this bank
    dw [Level_4_1_Screens]              -- 4-1
    dw [Level_4_2_Screens]              -- 4-2
    dw [Level_4_3_Screens]              -- 4-3
    dw [Level_2_1_Screens]              -- unused

enemyListTable_Bank1 :: Asm ()
enemyListTable_Bank1 = do
    label EnemyListTable_Bank1
    dw [Enemies_4_1]                    -- 1-1, not in this bank
    dw [Enemies_4_2]                    -- 1-2, not in this bank
    dw [Enemies_4_3]                    -- 1-3, not in this bank
    dw [Enemies_2_1]                    -- 2-1
    dw [Enemies_2_2]                    -- 2-2
    dw [Enemies_2_3]                    -- 2-3
    dw [Enemies_4_1]                    -- 3-1, not in this bank
    dw [Enemies_4_2]                    -- 3-2, not in this bank
    dw [Enemies_4_3]                    -- 3-3, not in this bank
    dw [Enemies_4_1]                    -- 4-1
    dw [Enemies_4_2]                    -- 4-2
    dw [Enemies_4_3]                    -- 4-3

-- SECTION "Level Screens Table Bank2"

levelScreensTable_Bank2 :: Asm ()
levelScreensTable_Bank2 = do
    label LevelScreensTable_Bank2
    dw [Level_1_1_Screens]              -- 1-1
    dw [Level_1_2_Screens]              -- 1-2
    dw [Level_1_3_Screens]              -- 1-3
    dw [Level_1_1_Screens]              -- 2-1, not in this bank
    dw [Level_1_2_Screens]              -- 2-2, not in this bank
    dw [Level_1_3_Screens]              -- 2-3, not in this bank
    dw [Level_1_1_Screens]              -- 3-1, not in this bank
    dw [Level_1_2_Screens]              -- 3-2, not in this bank
    dw [Level_1_3_Screens]              -- 3-3, not in this bank
    dw [Level_1_1_Screens]              -- 4-1, not in this bank
    dw [Level_1_2_Screens]              -- 4-2, not in this bank
    dw [Level_1_3_Screens]              -- 4-3, not in this bank
    dw [Title_Screens]                  -- LEVEL_INDEX_TITLE

enemyListTable_Bank2 :: Asm ()
enemyListTable_Bank2 = do
    label EnemyListTable_Bank2
    dw [Enemies_1_1]                    -- 1-1
    dw [Enemies_1_2]                    -- 1-2
    dw [Enemies_1_3]                    -- 1-3
    dw [Enemies_1_1]                    -- 2-1, not in this bank
    dw [Enemies_1_2]                    -- 2-2, not in this bank
    dw [Enemies_1_3]                    -- 2-3, not in this bank
    dw [Enemies_1_1]                    -- 3-1, not in this bank
    dw [Enemies_1_2]                    -- 3-2, not in this bank
    dw [Enemies_1_3]                    -- 3-3, not in this bank
    dw [Enemies_1_1]                    -- 4-1, not in this bank
    dw [Enemies_1_2]                    -- 4-2, not in this bank
    dw [Enemies_1_3]                    -- 4-3, not in this bank

-- SECTION "Level Screens Table Bank3"

levelScreensTable_Bank3 :: Asm ()
levelScreensTable_Bank3 = do
    label LevelScreensTable_Bank3
    dw [Level_3_1_Screens]              -- 1-1, not in this bank
    dw [Level_3_2_Screens]              -- 1-2, not in this bank
    dw [Level_3_3_Screens]              -- 1-3, not in this bank
    dw [Level_3_1_Screens]              -- 2-1, not in this bank
    dw [Level_3_2_Screens]              -- 2-2, not in this bank
    dw [Level_3_3_Screens]              -- 2-3, not in this bank
    dw [Level_3_1_Screens]              -- 3-1
    dw [Level_3_2_Screens]              -- 3-2
    dw [Level_3_3_Screens]              -- 3-3
    dw [Level_3_1_Screens]              -- 4-1, not in this bank
    dw [Level_3_2_Screens]              -- 4-2, not in this bank
    dw [Level_3_3_Screens]              -- 4-3, not in this bank
    dw [WorldEndRoom_Screens]           -- world-end room

enemyListTable_Bank3 :: Asm ()
enemyListTable_Bank3 = do
    label EnemyListTable_Bank3
    dw [Enemies_3_1]                    -- 1-1, not in this bank
    dw [Enemies_3_2]                    -- 1-2, not in this bank
    dw [Enemies_3_3]                    -- 1-3, not in this bank
    dw [Enemies_3_1]                    -- 2-1, not in this bank
    dw [Enemies_3_2]                    -- 2-2, not in this bank
    dw [Enemies_3_3]                    -- 2-3, not in this bank
    dw [Enemies_3_1]                    -- 3-1
    dw [Enemies_3_2]                    -- 3-2
    dw [Enemies_3_3]                    -- 3-3
    dw [Enemies_3_1]                    -- 4-1, not in this bank
    dw [Enemies_3_2]                    -- 4-2, not in this bank
    dw [Enemies_3_3]                    -- 4-3, not in this bank

-- SECTION "Pipe Table"

-- Pipe entrances and block contents of every level, searched by Game/Level/SideTables.hs. All in bank 3.

pipeTable :: Asm ()
pipeTable = do
    label PipeTable
    dw [Pipes_1_1]                      -- 1-1
    dw [Pipes_1_2]                      -- 1-2
    dw [Pipes_1_3]                      -- 1-3
    dw [Pipes_2_1]                      -- 2-1
    dw [Pipes_2_2]                      -- 2-2
    dw [Pipes_2_3]                      -- 2-3
    dw [Pipes_3_1]                      -- 3-1
    dw [Pipes_3_2]                      -- 3-2
    dw [Pipes_3_3]                      -- 3-3
    dw [Pipes_4_1]                      -- 4-1
    dw [Pipes_4_2]                      -- 4-2
    dw [Pipes_4_3]                      -- 4-3
    dw [Pipes_4_3]                      -- title and world-end room

blockTable :: Asm ()
blockTable = do
    label BlockTable
    dw [Blocks_1_1]                     -- 1-1
    dw [Blocks_1_2]                     -- 1-2
    dw [Blocks_1_3]                     -- 1-3
    dw [Blocks_2_1]                     -- 2-1
    dw [Blocks_2_2]                     -- 2-2
    dw [Blocks_2_3]                     -- 2-3
    dw [Blocks_3_1]                     -- 3-1
    dw [Blocks_3_2]                     -- 3-2
    dw [Blocks_3_3]                     -- 3-3
    dw [Blocks_4_1]                     -- 4-1
    dw [Blocks_4_2]                     -- 4-2
    dw [Blocks_4_3]                     -- 4-3
    dw [Blocks_Title]                   -- title and world-end room
