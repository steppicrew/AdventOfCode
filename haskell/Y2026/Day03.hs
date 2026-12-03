-- | AoC 2026, Day 3.
module Y2026.Day03 (solve) where

import AoC (Day, Expected (..), Solver, dayWith, pairup, parseGrid)
import qualified AoC.Map as Map
import qualified Data.Set as Set

countSquares :: ((Int, Int) -> Bool) -> Solver Int
countSquares sTest input = length (filter (uncurry isSquare) pairs)
 where
  grid = Map.keysSet $ Map.filter (== '#') $ parseGrid input
  pairs = pairup $ Set.toList grid
  isSquare :: (Int, Int) -> (Int, Int) -> Bool
  isSquare (x1, y1) (x2, y2) = sTest (s1, s2) && Set.member (x1 - s2, y1 + s1) grid && Set.member (x2 - s2, y2 + s1) grid
   where
    s1 = x2 - x1
    s2 = y2 - y1

part1 :: Solver Int
part1 = countSquares (\(s1, s2) -> s1 > 0 && s2 == 0)

part2 :: Solver Int
part2 = countSquares (\(s1, s2) -> s1 > 0 && s2 >= 0)

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2026
    3
    part1
    part2
    [ (1, Known 5)
    , (0, Known 405)
    ]
    [ (2, Known 196)
    , (0, Known 2433)
    ]
