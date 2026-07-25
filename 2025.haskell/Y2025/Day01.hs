-- | AoC 2025, Day 1 — template. Replace 'part1' / 'part2' with the real solutions.
module Y2025.Day01 (solve) where

import AoC (Day, Solver, Expected (..), dayWith)
import Data.Foldable (Foldable(foldl'))

parseLine :: String -> (Char, Int)
parseLine (dir:rest) = (dir, read rest)
parseLine _ = error "Invalid input line"

rotate :: Int -> Char -> Int -> (Int, Int)
rotate pos 'L' steps = 
    let newPosition = pos - steps
        newPos = newPosition `mod` 100
    in (
        newPos,
        (steps `div` 100) + if pos > 0 && newPos > pos || newPos == 0 then 1 else 0
    )
rotate pos 'R' steps = 
    let newPosition = pos + steps
    in (newPosition `mod` 100, newPosition `div` 100)
rotate _ _ _ = error "Invalid direction"

processPart1 :: (Int, Int) -> (Char, Int) -> (Int, Int)
processPart1 (pos, count) (dir, value) =
    let (newPosition, _) = rotate pos dir value
        result = (newPosition, count + if newPosition == 0 then 1 else 0)
    in result
    

part1 :: Solver Int
part1 input = 
    let (_, count) = foldl' processPart1 (50, 0) (map parseLine (lines input))  -- Placeholder implementation
    in count

processPart2 :: (Int, Int) -> (Char, Int) -> (Int, Int)
processPart2 (pos, count) (dir, value) =
    let (newPosition, zeroCount) = rotate pos dir value
        result =(newPosition, count + zeroCount)
    in result

part2 :: Solver Int
part2 input = 
    let (_, count) = foldl' processPart2 (50, 0) (map parseLine (lines input))  -- Placeholder implementation
    in count

solve :: Day
solve = dayWith 2025 1 part1 part2
  [ (1, Unknown)     -- ref set 1: runs, expected TBD (orange)
  , (0, Unknown) ]   -- real input (dataset 0): runs, expected TBD
  [ (1, Unknown)
  , (0, Unknown) ]

