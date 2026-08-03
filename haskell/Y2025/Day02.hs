-- | AoC 2025, Day 2.
module Y2025.Day02 (solve) where

import AoC (Day, Expected (..), Solver, dayWith, splitOn)

parseRange :: [String] -> [Integer]
parseRange [a, b] = [read a .. read b]
parseRange [a] = parseRange [a, a]
parseRange _ = error "Invalid range"

parseInput :: String -> [[Integer]]
parseInput line = map (parseRange . splitOn "-") $ splitOn "," line

testRepeat :: Int -> Integer -> Bool
testRepeat count n = len == l * count && all checkPart [1 .. count - 1]
 where
  s = show n
  len = length s
  l = len `div` count
  part0 = take l s
  chunkAt :: Int -> String
  chunkAt i = take l $ drop (i * l) s
  checkPart :: Int -> Bool
  checkPart i = chunkAt i == part0

sumMatching :: (Integer -> Bool) -> [Integer] -> Integer
sumMatching predicate = sum . filter predicate

sumValidIds1 :: [Integer] -> Integer
sumValidIds1 = sumMatching $ testRepeat 2

part1 :: Solver Integer
part1 = sum . map sumValidIds1 . parseInput

sumValidIds2 :: [Integer] -> Integer
sumValidIds2 = sumMatching $ \i -> any (`testRepeat` i) [2 .. (length $ show i)]

part2 :: Solver Integer
part2 = sum . map sumValidIds2 . parseInput

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2025
    2
    part1
    part2
    [ (1, Known 1227775554) -- ref set 1: runs, expected TBD (orange)
    , (0, Known 31000881061) -- real input (dataset 0): runs, expected TBD
    ]
    [ (1, Known 4174379265)
    , (0, Known 46769308485)
    ]
