-- | AoC 2025, Day 2.
module Y2025.Day02 (solve) where

import AoC (Day, Solver, Expected (..), dayWith)

part1 :: Solver Int
part1 _input = 0

part2 :: Solver Int
part2 _input = 0

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve = dayWith 2025 2 part1 part2
  [ (1, Unknown)     -- ref set 1: runs, expected TBD (orange)
  , (0, Unknown) ]   -- real input (dataset 0): runs, expected TBD
  [ (1, Unknown)
  , (0, Unknown) ]
