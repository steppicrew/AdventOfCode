{-# LANGUAGE TupleSections #-}

-- | AoC 2026, Day 1.
module Y2026.Day01 (solve) where

import AoC (Day, Expected (..), Solver, dayWith, ints)
import Data.List (sortOn)
import qualified Data.Map.Strict as Map
import Data.Ord (Down (..))

freqs :: [Integer] -> [(Integer, Integer)]
freqs = Map.toList . Map.fromListWith (+) . map (,1)

-- Integer (arbitrary precision) by default so accumulations/products can't
-- silently overflow; switch to Int for speed once you know the range is small.
part1 :: Solver Integer
part1 = product . map fst . take 3 . sortOn (Down . snd) . freqs . ints

part2 :: Solver Integer
part2 = product . map fst . take 3 . sortOn snd . freqs . ints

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
