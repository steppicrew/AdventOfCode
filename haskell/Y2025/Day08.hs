-- | AoC 2025, Day 8.
module Y2025.Day08 (solve) where

import AoC (Day, Expected (..), Solver, dayWith, splitOn)
import Control.Monad (foldM)
import Data.List (foldl', sortBy, sortOn, tails)
import Data.Ord (Down (..), comparing)
import Data.Set (Set)
import qualified Data.Set as Set

type Pos = (Int, Int, Int)

parsePositions :: [String] -> [Pos]
parsePositions = map parsePos
 where
  parsePos :: String -> Pos
  parsePos s = case map read $ splitOn "," s of
    [x, y, z] -> (x, y, z)
    _ -> error $ "Invalid position: " ++ s

sqDistance :: (Pos, Pos) -> Int
sqDistance ((x1, y1, z1), (x2, y2, z2)) = abs (x1 - x2) * abs (x1 - x2) + abs (y1 - y2) * abs (y1 - y2) + abs (z1 - z2) * abs (z1 - z2)

getDistances :: [Pos] -> [(Pos, Pos)]
getDistances positions = sortOn sqDistance [(pos1, pos2) | (pos1 : rest) <- tails positions, pos2 <- rest]

mergeCircuits :: [Set Pos] -> Set Pos -> Set Pos -> [Set Pos]
mergeCircuits circuits circuit1 circuit2
  | circuit1 == circuit2 = circuits
  | otherwise =
      [ if c == circuit1
        then Set.union circuit1 circuit2
        else c
      | c <- circuits
      , c /= circuit2
      ]

-- Integer (arbitrary precision) by default so accumulations/products can't
-- silently overflow; switch to Int for speed once you know the range is small.
part1 :: Solver Int
part1 input = case circuits of
  (c1 : c2 : c3 : _) -> c1 * c2 * c3
  _ -> error $ "Unexpected number of circuits: " ++ show (length circuits)
 where
  maxCount = if length positions > 50 then 1000 else 10
  positions = parsePositions (lines input)
  circuits = sortBy (comparing Data.Ord.Down) (map length result)
  result = foldl' acc (map Set.singleton positions) $ take maxCount $ getDistances positions
  acc :: [Set Pos] -> (Pos, Pos) -> [Set Pos]
  acc circuits' (pos1, pos2) = mergeCircuits circuits' circuit1 circuit2
   where
    circuit1 = findCircuit pos1
    circuit2 = findCircuit pos2
    findCircuit pos =
      head [circuit | circuit <- circuits', Set.member pos circuit]

part2 :: Solver Int
part2 input = case result of
  Left value -> value
  _ -> error $ "Unexpected result: " ++ show result
 where
  positions = parsePositions (lines input)
  result = foldM acc (map Set.singleton positions) $ getDistances positions
  acc :: [Set Pos] -> (Pos, Pos) -> Either Int [Set Pos]
  acc circuits' (pos1@(x1, _, _), pos2@(x2, _, _)) =
    if length newCircuits == 1
      then Left (x1 * x2)
      else Right newCircuits
   where
    circuit1 = findCircuit pos1
    circuit2 = findCircuit pos2
    findCircuit pos =
      head [circuit | circuit <- circuits', Set.member pos circuit]
    newCircuits = mergeCircuits circuits' circuit1 circuit2

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2025
    8
    part1
    part2
    [ (1, Known 40) -- ref set 1: runs, expected TBD (orange)
    , (0, Known 175500) -- real input (dataset 0): runs, expected TBD
    ]
    [ (1, Known 25272)
    , (0, Known 6934702555)
    ]
