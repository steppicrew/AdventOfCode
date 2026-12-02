-- | AoC 2026, Day 2.
module Y2026.Day02 (solve) where

import AoC (Day, Expected (..), Solver, dayWith)
import Data.Foldable (Foldable (foldl'))
import Data.List (sortOn)
import qualified Data.Map.Strict as Map
import Data.Ord (Down (Down))

charToInt :: Char -> Integer
charToInt 'r' = 0
charToInt 'o' = 1
charToInt 'y' = 2
charToInt 'g' = 3
charToInt 'b' = 4
charToInt 'v' = 5
charToInt _ = error "invalid color"

charToInt2 :: Char -> Integer
charToInt2 'r' = 6
charToInt2 'o' = 1
charToInt2 'y' = 2
charToInt2 'g' = 3
charToInt2 'b' = 4
charToInt2 'v' = 5
charToInt2 _ = error "invalid color"

getNext :: (Integer, Integer) -> Char -> (Integer, Integer)
getNext (pos, count) char = (nextPos, count + realDiff)
 where
  nextPos = charToInt char
  diff = nextPos - pos
  realDiff = diff + if diff <= 0 then 6 else 0

-- Integer (arbitrary precision) by default so accumulations/products can't
-- silently overflow; switch to Int for speed once you know the range is small.
part1 :: Solver Integer
part1 input = snd $ foldl' getNext (0, 0) input

part2 :: Solver Integer
part2 input = snd $ foldl' steps (6, 0) counts
 where
  counts = sortOn (Down . fst) $ Map.toList $ Map.fromListWith (+) $ map (\x -> (charToInt2 x, 1)) input
  steps :: (Integer, Integer) -> (Integer, Integer) -> (Integer, Integer)
  steps (lastPos, acc) (pos, count) = (pos, acc + pos - lastPos + 6 + 6 * (count - 1))

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2026
    2
    part1
    part2
    [ (1, Known 16)
    , (2, Known 11)
    , (3, Known 30)
    , (4, Known 35)
    , (0, Known 3690)
    ]
    [ (5, Known 32)
    , (6, Known 33)
    , (7, Known 55)
    , (8, Known 103)
    , (0, Known 6115)
    ]
