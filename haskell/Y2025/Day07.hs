-- | AoC 2025, Day 7.
module Y2025.Day07 (solve) where

import AoC (Day, Expected (..), Grid, Solver, dayWith, parseGrid)
import Data.List (foldl')
import qualified Data.Maybe
import qualified Data.Set as Set
import qualified AoC.LazyMap as Map

type Pos = (Int, Int)

parseInput :: String -> (Pos, Grid)
parseInput input = (startPos, grid)
 where
  grid = parseGrid input
  startPos = fst $ head $ filter (\(_, c) -> c == 'S') $ Map.toList grid

trickledown :: Grid -> Set.Set Pos -> Set.Set Pos -> Integer
trickledown grid hits positions =
  if Set.null positions
    then toInteger $ Set.size hits
    else trickledown grid newHits newPositions
 where
  (newHits, newPositions) = foldl' acc (hits, Set.empty) positions
   where
    acc :: (Set.Set Pos, Set.Set Pos) -> Pos -> (Set.Set Pos, Set.Set Pos)
    acc (hits', positions') (y, x) = case Map.lookup (y + 1, x) grid of
      Just '^' -> (Set.insert (y + 1, x) hits', Set.insert (y + 1, x - 1) $ Set.insert (y + 1, x + 1) positions')
      Nothing -> (hits', positions')
      _ -> (hits', Set.insert (y + 1, x) positions')

-- Integer (arbitrary precision) by default so accumulations/products can't
-- silently overflow; switch to Int for speed once you know the range is small.
part1 :: Solver Integer
part1 input = trickledown grid Set.empty (Set.singleton startPos)
 where
  (startPos, grid) = parseInput input

part2 :: Solver Integer
part2 input = cache Map.! startPos
 where
  (startPos, grid) = parseInput input
  cache = Map.fromList $ [(pos, timelines pos) | pos <- Map.keys grid]
  timelines :: Pos -> Integer
  timelines pos@(y, x) = case grid Map.! pos of
    '^' -> cache Map.! (y, x - 1) + cache Map.! (y, x + 1)
    _ -> Data.Maybe.fromMaybe 1 (Map.lookup (y + 1, x) cache)

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2025
    7
    part1
    part2
    [ (1, Known 21) -- ref set 1: runs, expected TBD (orange)
    , (0, Known 1594) -- real input (dataset 0): runs, expected TBD
    ]
    [ (1, Known 40)
    , (0, Known 15650261281478)
    ]
