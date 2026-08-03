-- | AoC 2025, Day 6.
module Y2025.Day06 (solve) where

import AoC (Day, Expected (..), Solver, dayWith, transpose)
import Data.List (foldl')

import Text.Read (readMaybe)

calculate :: (Char, [Integer]) -> Integer
calculate (op, nums) = case op of
  '+' -> sum nums
  '*' -> product nums
  _ -> error $ "Unknown operator: " ++ [op]

-- Integer (arbitrary precision) by default so accumulations/products can't
-- silently overflow; switch to Int for speed once you know the range is small.
part1 :: Solver Integer
part1 input = fst $ foldl' acc (0, initialNumbers) _lines
 where
  _lines = map words $ lines input
  initialNumbers = map (const []) [0 :: Integer ..]
  acc :: (Integer, [[Integer]]) -> [String] -> (Integer, [[Integer]])
  acc (sum', nums) line = case line of
    [] -> (sum', nums)
    (first : _) ->
      case (readMaybe first :: Maybe Integer) of
        Just _ -> (sum', zipWith (:) (map read line) nums)
        Nothing -> (sum $ zipWith (curry calculate) (map head line) nums, [])


part2 :: Solver Integer
part2 input = total + calculate (lastOp, lastNumbers)
 where
  acc :: (Integer, Char, [Integer]) -> String -> (Integer, Char, [Integer])
  acc (accTotal, op, nums) line = case reverse line of
    (opChar : rest) | opChar `elem` "+*" -> (accTotal + calculate (op, nums), opChar, [read $ reverse rest])
    _ -> case readMaybe line of
      Just number -> (accTotal, op, number : nums)
      Nothing -> (accTotal, op, nums)

  (total, lastOp, lastNumbers) = foldl' acc (0, '+', []) $ transpose $ lines input

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2025
    6
    part1
    part2
    [ (1, Known 4277556) -- ref set 1: runs, expected TBD (orange)
    , (0, Known 5227286044585) -- real input (dataset 0): runs, expected TBD
    ]
    [ (1, Known 3263827)
    , (0, Known 10227753257799)
    ]
