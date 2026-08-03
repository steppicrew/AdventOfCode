-- | AoC 2025, Day 4.
module Y2025.Day04 (solve) where

import AoC (Day, Expected (..), Grid, Solver, dayWith, parseGrid)
import qualified Data.Map.Strict as Map

neighbours :: (Int, Int) -> [(Int, Int)]
neighbours (x, y) =
  [ (x - 1, y - 1)
  , (x - 1, y)
  , (x - 1, y + 1)
  , (x, y - 1)
  , (x, y + 1)
  , (x + 1, y - 1)
  , (x + 1, y)
  , (x + 1, y + 1)
  ]

count :: (a -> Bool) -> [a] -> Int
count filterFn = length . filter filterFn

-- Integer (arbitrary precision) by default so accumulations/products can't
-- silently overflow; switch to Int for speed once you know the range is small.
part1 :: Solver Int
part1 input =
  count isValid $ Map.keys grid
 where
  grid = parseGrid input
  isPaper :: (Int, Int) -> Bool
  isPaper pos = case Map.lookup pos grid of
    Just '@' -> True
    _ -> False
  isValid :: (Int, Int) -> Bool
  isValid pos = isPaper pos && count isPaper (neighbours pos) < 4

part2 :: Solver Int
part2 = removePaper . parseGrid
 where
  removePaper :: Grid -> Int
  removePaper grid = case filtered of
    [] -> 0
    _ -> length filtered + removePaper (foldr Map.delete grid filtered)
   where
    isPaper :: (Int, Int) -> Bool
    isPaper pos = case Map.lookup pos grid of
      Just '@' -> True
      _ -> False
    isValid :: (Int, Int) -> Bool
    isValid pos = isPaper pos && count isPaper (neighbours pos) < 4
    filtered = filter isValid $ Map.keys grid

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2025
    4
    part1
    part2
    [ (1, Known 13) -- ref set 1: runs, expected TBD (orange)
    , (0, Known 1467) -- real input (dataset 0): runs, expected TBD
    ]
    [ (1, Known 43)
    , (0, Known 8484)
    ]
