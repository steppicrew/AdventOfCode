-- | AoC 2025, Day 5.
module Y2025.Day05 (solve) where

import AoC (Day, Expected (..), Solver, dayWith, splitOn)
import Data.Foldable (foldl')
import Data.List (sortOn)

parseLines :: String -> ([(Integer, Integer)], [Integer])
parseLines input =
  foldl' acc ([], []) $ lines input
 where
  acc :: ([(Integer, Integer)], [Integer]) -> String -> ([(Integer, Integer)], [Integer])
  acc (ranges, ids) line = case splitOn "-" line of
    [startStr, endStr] -> ((read startStr, read endStr) : ranges, ids)
    [""] -> (ranges, ids)
    [idStr] -> (ranges, read idStr : ids)
    _ -> error $ "Invalid line: " ++ line

-- Integer (arbitrary precision) by default so accumulations/products can't
-- silently overflow; switch to Int for speed once you know the range is small.
part1 :: Solver Integer
part1 input = toInteger $ length validIds
  where
    (ranges, ids) = parseLines input
    isValidId :: Integer -> Bool
    isValidId _id = any (\(start, end) -> _id >= start && _id <= end) ranges
    validIds = filter isValidId ids

part2 :: Solver Integer
part2 input =
  fst $ foldl' acc (0,0) ranges
  where
    ranges = sortOn fst $ fst $ parseLines input
    acc :: (Integer, Integer) -> (Integer, Integer) -> (Integer, Integer)
    acc (count, lastEnd) (start, end)
      | start > lastEnd = (count + (end - start + 1), end)
      | end > lastEnd = (count + (end - lastEnd), end)
      | otherwise = (count, lastEnd)

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2025
    5
    part1
    part2
    [ (1, Known 3) -- ref set 1: runs, expected TBD (orange)
    , (0, Known 756) -- real input (dataset 0): runs, expected TBD
    ]
    [ (1, Known 14) -- ref set 1: runs, expected TBD (orange)
    , (0, Known 355555479253787)
    ]
