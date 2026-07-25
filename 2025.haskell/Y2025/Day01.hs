-- | AoC 2025, Day 1 — template. Replace 'part1' / 'part2' with the real solutions.
module Y2025.Day01 (solve) where

import AoC (Day, Expected (..), Solver, dayWith)
import Data.Foldable (Foldable (foldl'))

parseLine :: String -> (Char, Int)
parseLine (dir : rest) = (dir, read rest)
parseLine _ = error "Invalid input line"

rotate :: Int -> Char -> Int -> (Int, Integer)
rotate pos 'L' steps =
    let newPosition = pos - steps
        newPos = newPosition `mod` 100
     in ( newPos
        , (toInteger steps `div` 100) + if pos > 0 && newPos > pos || newPos == 0 then 1 else 0
        )
rotate pos 'R' steps =
    let newPosition = pos + steps
     in (newPosition `mod` 100, toInteger newPosition `div` 100)
rotate _ _ _ = error "Invalid direction"

processPart1 :: (Int, Int) -> (Char, Int) -> (Int, Int)
processPart1 (pos, count) (dir, value) =
    let (newPosition, _) = rotate pos dir value
        result = (newPosition, count + if newPosition == 0 then 1 else 0)
     in result

part1 :: Solver Int
part1 input =
    let (_, count) = foldl' processPart1 (50, 0) (map parseLine (lines input)) -- Placeholder implementation
     in count

processPart2 :: (Int, Integer) -> (Char, Int) -> (Int, Integer)
processPart2 (pos, count) (dir, value) =
    let (newPosition, zeroCount) = rotate pos dir value
        result = (newPosition, count + zeroCount)
     in result

part2 :: Solver Integer
part2 input =
    let (_, count) = foldl' processPart2 (50, 0) (map parseLine (lines input)) -- Placeholder implementation
     in count

solve :: Day
solve =
    dayWith
        2025
        1
        part1
        part2
        [ (1, Known 3) -- ref set 1
        , (0, Known 1066) -- real input (dataset 0)
        ]
        [ (1, Known 6)
        , (0, Known 6223)
        ]
