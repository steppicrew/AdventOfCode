-- | AoC 2026, Day 9.
module Y2026.Day09 (solve) where

import AoC (Day, Expected (..), Grid, Solver, dayWith, parseGrid)
import AoC.Map (Map)
import qualified AoC.Map as Map
import Data.Maybe (fromMaybe)

baseTimes :: Map Char Integer
baseTimes = Map.fromList [('|', 2), ('-', 3), ('F', 5), ('7', 7), ('L', 11), ('J', 13)]

printTime :: Grid -> Integer
printTime grid = sum $ map calcTime $ Map.toList $ grid
 where
  calcTime :: ((Int, Int), Char) -> Integer
  calcTime (_, '#') = 0
  calcTime (_, '.') = 0
  calcTime ((y, x), c) = (1 + (1000 * toInteger x) + toInteger y) * (baseTimes Map.! c)

fillMissingGrid :: Grid -> Grid
fillMissingGrid grid = case fillMissing grid (Map.keys (Map.filter (== '.') grid)) of
  (newGrid, True) -> fillMissingGrid newGrid
  _ -> grid
 where
  fillMissing :: Grid -> [(Int, Int)] -> (Grid, Bool)
  fillMissing grid' [] = (grid', False)
  fillMissing grid' (pos : rest) = case findMissing grid' pos of
    Just (p, c) -> (fst (fillMissing (Map.insert p c grid') rest), True)
    _ -> fillMissing grid' rest

  findMissing :: Grid -> (Int, Int) -> Maybe ((Int, Int), Char)
  findMissing grid' pos = case getConnectingNeighbors pos of
    [True, True, _, _] -> Just (pos, 'J')
    [True, _, True, _] -> Just (pos, '-')
    [True, _, _, True] -> Just (pos, '7')
    [_, True, True, _] -> Just (pos, 'L')
    [_, True, _, True] -> Just (pos, '|')
    [_, _, True, True] -> Just (pos, 'F')
    _ -> case getBlockingNeighbors pos of
      [True, True, False, False] -> Just (pos, 'F')
      [True, False, True, False] -> Just (pos, '|')
      [True, False, False, True] -> Just (pos, 'L')
      [False, True, True, False] -> Just (pos, '7')
      [False, True, False, True] -> Just (pos, '-')
      [False, False, True, True] -> Just (pos, 'J')
      _ -> Nothing
   where
    neighbors = [(0, -1), (-1, 0), (0, 1), (1, 0)]

    connecting :: Map (Int, Int) String
    connecting =
      Map.fromList
        [ ((0, -1), "-FL")
        , ((-1, 0), "|F7")
        , ((0, 1), "-7J")
        , ((1, 0), "|JL")
        ]

    blocking :: Map (Int, Int) String
    blocking =
      Map.fromList
        [ ((0, -1), "#|J7")
        , ((-1, 0), "#-LJ")
        , ((0, 1), "#|FL")
        , ((1, 0), "#-7F")
        ]

    getConnectingNeighbors :: (Int, Int) -> [Bool]
    getConnectingNeighbors (y, x) = [connects (dy, dx) (fromMaybe '#' (Map.lookup (y + dy, x + dx) grid')) | (dy, dx) <- neighbors]
     where
      connects :: (Int, Int) -> Char -> Bool
      connects p c = c `elem` (connecting Map.! p)

    getBlockingNeighbors :: (Int, Int) -> [Bool]
    getBlockingNeighbors (y, x) = [blocks (dy, dx) (fromMaybe '#' (Map.lookup (y + dy, x + dx) grid')) | (dy, dx) <- neighbors]
     where
      blocks :: (Int, Int) -> Char -> Bool
      blocks p c = c `elem` (blocking Map.! p)

part1 :: Solver Integer
part1 input = printTime newGrid
 where
  newGrid = fillMissingGrid $ parseGrid input

part2 :: Solver Integer
part2 _input = 0

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2026
    9
    part1
    part2
    [ (1, Known 290521)
    , (2, Known 50104)
    , (3, Known 1853455)
    , (0, Known 7942478303)
    ]
    [ (1, Unknown)
    , (0, Unknown)
    ]
