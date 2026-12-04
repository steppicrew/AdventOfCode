-- | AoC 2026, Day 4.
module Y2026.Day04 (solve) where

import AoC (Day, Expected (..), Solver, dayWith)
import Data.List (find, transpose)
import Data.Maybe (fromMaybe)

findPeriod :: String -> Int
findPeriod line = fromMaybe (error ("no period in " ++ line)) $ find (doesMatch . (`chunksOf` line)) [1 .. length line]
 where
  -- Gets the chunks of a list of a given size n (the last chunk may be shorter).
  chunksOf :: Int -> [a] -> [[a]]
  chunksOf n = takeWhile (not . null) . map (take n) . iterate (drop n)

  -- Checks if all characters in each column of the list of strings are the same, ignoring '?' characters.
  doesMatch :: [String] -> Bool
  doesMatch s = all (allSame . filter (/= '?')) $ transpose s

  -- Checks if all characters in a string are the same.
  allSame :: String -> Bool
  allSame [] = True
  allSame (c : cs) = all (== c) cs

part1 :: Solver Int
part1 input = sum $ map findPeriod $ lines input

part2 :: Solver Int
part2 input = findPeriod $ concat $ lines input

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2026
    4
    part1
    part2
    [ (1, Known 16)
    , (0, Known 7904)
    ]
    [ (2, Known 16)
    , (0, Known 1613)
    ]
