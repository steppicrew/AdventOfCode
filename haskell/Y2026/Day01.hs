-- | AoC 2026, Day 1.
module Y2026.Day01 (solve) where

import AoC (Day, Expected (..), Solver, dayWith)
import Data.List (sortOn)
import qualified Data.Map.Strict as Map
import Data.Ord (Down (..))

count :: [Integer] -> [(Integer, Integer)]
count xs = Map.toList $ Map.fromListWith (+) [(x, 1) | x <- xs]

-- Integer (arbitrary precision) by default so accumulations/products can't
-- silently overflow; switch to Int for speed once you know the range is small.
part1 :: Solver Integer
part1 input = product $ map fst $ take 3 sortedCount
 where
  sortedCount = sortOn (Down . snd) $ count $ map read $ lines input

part2 :: Solver Integer
part2 input = product $ map fst $ take 3 sortedCount
 where
  sortedCount = sortOn snd $ count $ map read $ lines input

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2026
    1
    part1
    part2
    [ (1, Known 186276)
    , (0, Known 118738980)
    ]
    [ (1, Known 193050)
    , (0, Known 151461720)
    ]
