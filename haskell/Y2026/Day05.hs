-- | AoC 2026, Day 5.
module Y2026.Day05 (solve) where

import AoC (Day, Expected (..), Solver, dayWith)
import qualified Data.Set as Set
import Numeric (showOct)

parseInput :: String -> [Integer -> Integer]
parseInput input = map convertOp $ words input

convertOp :: String -> Integer -> Integer
convertOp op = case drop 1 $ init op of
  ('*' : r) -> (* k)
   where
    k = read r
  ('/' : r) -> (`div` d)
   where
    d = read r
  "oct" -> \x -> read $ showOct x ""
  "bksp" -> (`div` 10)
  [n] -> \x -> x * 10 + n'
   where
    n' = read [n]
  [from, '-', '>', to] -> read . map (\c -> if c == from then to else c) . show
  _ -> error ("unknown button " ++ op)

reachable :: [Integer -> Integer] -> Set.Set Integer -> Set.Set Integer -> [Set.Set Integer]
reachable ops allResults lastResults =
  if Set.null newResults
    then []
    else allResults' : reachable ops allResults' newResults
 where
  newResults = Set.difference (applyOps lastResults) allResults
  applyOps :: Set.Set Integer -> Set.Set Integer
  applyOps values = Set.fromList [r | x <- Set.toList values, op <- ops, let r = op x, r < 10000]
  allResults' = Set.union allResults newResults

part1 :: Solver Integer
-- element 0 is the state after the first press, so !! 2 is after three presses
part1 input = sum $ reachable (parseInput input) Set.empty (Set.singleton 0) !! 2

part2 :: Solver Integer
part2 input = sum $ last $ reachable (parseInput input) Set.empty (Set.singleton 0)

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2026
    5
    part1
    part2
    [ (1, Known 4268)
    , (0, Known 17893)
    ]
    [ (1, Known 35332647)
    , (0, Known 45651060)
    ]
