-- | AoC 2026, Day 5.
module Y2026.Day05 (solve) where

import AoC (Day, Expected (..), Solver, dayWith)
import Data.List (foldl')
import qualified Data.Set as Set
import Numeric (showOct)

parseInput :: String -> [(Bool, Integer -> Integer)]
parseInput input = map convertOp $ words input

convertOp :: String -> (Bool, Integer -> Integer)
convertOp op = case drop 1 $ init op of
  ('*' : r) -> (False, (* k))
   where
    k = read r
  ('/' : r) -> (False, (`div` d))
   where
    d = read r
  "oct" -> (False, \x -> read $ showOct x "")
  "bksp" -> (False, (`div` 10))
  [n] -> (True, \x -> x * 10 + n')
   where
    n' = read [n]
  [from, '-', '>', to] -> (True, read . map (\c -> if c == from then to else c) . show)
  _ -> error ("unknown button " ++ op)

-- a starting button plus two more presses
combineOps :: [(Bool, Integer -> Integer)] -> [[Integer -> Integer]]
combineOps ops = [] : [op : rest | op <- firstOps, rest <- follow 2]
 where
  firstOps = map snd $ filter fst ops
  ops' = map snd ops
  follow :: Int -> [[Integer -> Integer]]
  follow 0 = [[]]
  follow n = [op : rest | op <- ops', rest <- follow (n - 1)]

apply :: Integer -> [Integer -> Integer] -> Integer
apply = foldl' (\acc op -> op acc)

part1 :: Solver Integer
part1 input = sum $ Set.fromList $ map (apply 0) $ combineOps $ parseInput input

part2 :: Solver Integer
part2 input = sum $ loop (Set.empty, Set.singleton 0)
 where
  ops = map snd $ parseInput input

  loop :: (Set.Set Integer, Set.Set Integer) -> Set.Set Integer
  loop (allResults, lastResults) =
    let newResults = applyOps (allResults, lastResults) in
    if Set.null newResults
      then allResults
      else loop (Set.union allResults newResults, newResults)

  applyOps :: (Set.Set Integer, Set.Set Integer) -> Set.Set Integer
  applyOps (allResults, lastResults) = Set.difference results allResults
   where
    results = Set.fromList [r | x <- Set.toList lastResults, op <- ops, let r = op x, r < 10000]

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
