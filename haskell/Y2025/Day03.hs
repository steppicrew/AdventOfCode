-- | AoC 2025, Day 3.
module Y2025.Day03 (solve) where

import AoC (Day, Expected (..), Solver, dayWith)
import Data.Char (digitToInt)
import Data.List (foldl')

-- import Debug.Trace (traceShow)

parseInput :: String -> [[Int]]
parseInput = map (map digitToInt) . lines

findLargestDigit :: [Int] -> (Int, Int)
findLargestDigit values =
  foldl' acc (0, 0) $ zip values [0 ..]
 where
  acc (maxValue, maxIdx) (value, idx) =
    if value > maxValue
      then (value, idx)
      else (maxValue, maxIdx)

joltage :: Int -> String -> Integer
joltage count input = sum $ map largestJoltage grid
 where
  grid = parseInput input
  acc :: ([Int], Integer) -> Int -> ([Int], Integer)
  acc (row, accValue) value = (drop (idx + 1) row, accValue * 10 + toInteger digit)
   where
    (digit, idx) = findLargestDigit $ take (length row - value) row
  largestJoltage :: [Int] -> Integer
  largestJoltage row = snd $ foldl' acc (row, 0) $ reverse [0 .. (count - 1)]

-- Integer (arbitrary precision) by default so accumulations/products can't
-- silently overflow; switch to Int for speed once you know the range is small.
part1 :: Solver Integer
part1 = joltage 2

part2 :: Solver Integer
part2 = joltage 12

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2025
    3
    part1
    part2
    [ (1, Known 357) -- ref set 1: runs, expected TBD (orange)
    , (0, Known 17332) -- real input (dataset 0): runs, expected TBD
    ]
    [ (1, Known 3121910778619)
    , (0, Known 172516781546707)
    ]
