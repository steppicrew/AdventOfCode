-- | AoC 2026, Day 9.
module Y2026.Day09 (solve) where

import AoC (Day, Expected (..), Grid, Solver, dayWith, parseGrid)
import AoC.Map (Map)
import qualified AoC.Map as Map
import Data.List (find, foldl')
import Data.Maybe (fromMaybe)
import Data.Set (Set)
import qualified Data.Set as Set

data Dir = DirLeft | DirRight | DirTop | DirBottom
  deriving (Show, Eq, Ord, Enum, Bounded)

data Ring = NoRing | SmallRing | FullLoop
  deriving (Show, Eq, Ord, Enum, Bounded)

connectsTo :: Dir -> String
connectsTo DirLeft = "-J7"
connectsTo DirRight = "-FL"
connectsTo DirTop = "|JL"
connectsTo DirBottom = "|F7"

blocksTo :: Dir -> String
blocksTo DirLeft = "#|FL"
blocksTo DirRight = "#|J7"
blocksTo DirTop = "#-F7"
blocksTo DirBottom = "#-JL"

allValid :: Set Char
allValid = Set.fromList "-|FLJ7"

baseTimes :: Map Char Integer
baseTimes = Map.fromList [('|', 2), ('-', 3), ('F', 5), ('7', 7), ('L', 11), ('J', 13)]

printTime :: Grid -> Integer
printTime grid = sum $ map calcTime $ Map.toList grid
 where
  calcTime :: ((Int, Int), Char) -> Integer
  calcTime (_, '#') = 0
  calcTime (_, '.') = 0
  calcTime ((y, x), c) = (1 + (1000 * toInteger x) + toInteger y) * (baseTimes Map.! c)

neighbors :: [(Int, Int)]
neighbors = [(0, -1), (-1, 0), (0, 1), (1, 0)]

connecting :: Map (Int, Int) String
connecting =
  Map.fromList
    [ ((0, -1), connectsTo DirRight)
    , ((-1, 0), connectsTo DirBottom)
    , ((0, 1), connectsTo DirLeft)
    , ((1, 0), connectsTo DirTop)
    ]

blocking :: Map (Int, Int) String
blocking =
  Map.fromList
    [ ((0, -1), blocksTo DirRight)
    , ((-1, 0), blocksTo DirBottom)
    , ((0, 1), blocksTo DirLeft)
    , ((1, 0), blocksTo DirTop)
    ]

add :: (Int, Int) -> (Int, Int) -> (Int, Int)
add (y1, x1) (y2, x2) = (y1 + y2, x1 + x2)

neg :: (Int, Int) -> (Int, Int)
neg (y, x) = (negate y, negate x)

getAllUncertain :: Grid -> [(Int, Int)]
getAllUncertain grid = Map.keys (Map.filter (== '.') grid)

fillMissingGrid :: Grid -> (Grid, [(Int, Int)])
fillMissingGrid grid = case fillMissing grid (getAllUncertain grid) of
  (_, []) -> (grid, [])
  (newGrid, newTiles) -> (filledGrid, newTiles ++ newTiles2)
   where
    (filledGrid, newTiles2) = fillMissingGrid newGrid
 where
  fillMissing :: Grid -> [(Int, Int)] -> (Grid, [(Int, Int)])
  fillMissing grid' [] = (grid', [])
  fillMissing grid' (pos : rest) = case findMissing grid' pos of
    Just (p, c) -> (newGrid, p : newTiles)
     where
      (newGrid, newTiles) = fillMissing (Map.insert p c grid') rest
    _ -> fillMissing grid' rest

  findMissing :: Grid -> (Int, Int) -> Maybe ((Int, Int), Char)
  findMissing grid' pos = case getConnectingNeighbors pos of
    [True, True, False, False] -> Just (pos, 'J')
    [True, False, True, False] -> Just (pos, '-')
    [True, False, False, True] -> Just (pos, '7')
    [False, True, True, False] -> Just (pos, 'L')
    [False, True, False, True] -> Just (pos, '|')
    [False, False, True, True] -> Just (pos, 'F')
    n | length (filter id n) > 2 -> Nothing
    _ -> case getBlockingNeighbors pos of
      [True, True, False, False] -> Just (pos, 'F')
      [True, False, True, False] -> Just (pos, '|')
      [True, False, False, True] -> Just (pos, 'L')
      [False, True, True, False] -> Just (pos, '7')
      [False, True, False, True] -> Just (pos, '-')
      [False, False, True, True] -> Just (pos, 'J')
      _ -> Nothing
   where
    getConnectingNeighbors :: (Int, Int) -> [Bool]
    getConnectingNeighbors p = [connects dp (Map.findWithDefault '#' (add p dp) grid') | dp <- neighbors]
     where
      connects :: (Int, Int) -> Char -> Bool
      connects p' c = c `elem` (connecting Map.! p')

    getBlockingNeighbors :: (Int, Int) -> [Bool]
    getBlockingNeighbors p = [blocks dp (fromMaybe '#' (Map.lookup (add p dp) grid')) | dp <- neighbors]
     where
      blocks :: (Int, Int) -> Char -> Bool
      blocks p' c = c `elem` (blocking Map.! p')

part1 :: Solver Integer
part1 input = printTime newGrid
 where
  newGrid = fst $ fillMissingGrid (parseGrid input)

possibleCandidates :: Map (Int, Int) (([Char], Set Char), ([Char], Set Char))
possibleCandidates =
  Map.fromList
    [ ((0, -1), ((connectsTo DirRight, Set.fromList (connectsTo DirLeft)), (blocksTo DirRight, Set.fromList (blocksTo DirLeft))))
    , ((-1, 0), ((connectsTo DirBottom, Set.fromList (connectsTo DirTop)), (blocksTo DirBottom, Set.fromList (blocksTo DirTop))))
    , ((0, 1), ((connectsTo DirLeft, Set.fromList (connectsTo DirRight)), (blocksTo DirLeft, Set.fromList (blocksTo DirRight))))
    , ((1, 0), ((connectsTo DirTop, Set.fromList (connectsTo DirBottom)), (blocksTo DirTop, Set.fromList (blocksTo DirBottom))))
    ]

getCandidates :: Grid -> (Int, Int) -> [Char]
getCandidates grid p = case candidates of
  c | Set.null c -> []
  c | Set.size c == 1 -> error ("One candidate should not happen: " ++ show (p, c))
  c -> Set.toList c
 where
  lookupNeighbor :: (Int, Int) -> Char
  lookupNeighbor dp = Map.findWithDefault '#' (add p dp) grid

  getDirCandidates :: (Int, Int) -> Char -> Set Char
  getDirCandidates dir c = case Map.lookup dir possibleCandidates of
    Just ((allow, allowCandidates), (block, blockCandidates)) ->
      if c `elem` allow
        then allowCandidates
        else
          if c `elem` block
            then blockCandidates
            else allValid
    Nothing -> allValid

  candidates = foldl' (\set dir -> Set.intersection set (getDirCandidates dir (lookupNeighbor dir))) allValid neighbors

getLoopNeighborDirs :: Char -> Maybe ((Int, Int), (Int, Int))
getLoopNeighborDirs '-' = Just ((0, -1), (0, 1))
getLoopNeighborDirs '|' = Just ((-1, 0), (1, 0))
getLoopNeighborDirs 'F' = Just ((0, 1), (1, 0))
getLoopNeighborDirs 'L' = Just ((0, 1), (-1, 0))
getLoopNeighborDirs 'J' = Just ((0, -1), (-1, 0))
getLoopNeighborDirs '7' = Just ((0, -1), (1, 0))
getLoopNeighborDirs _ = Nothing

testLoop :: Grid -> Set (Int, Int) -> (Int, Int) -> Int -> (Set (Int, Int), Maybe Bool)
testLoop grid seen startPos count' =
  case getLoopNeighborDirs (grid Map.! startPos) of
    Nothing -> error ("Invalid char at " ++ show startPos ++ ": " ++ show (grid Map.! startPos))
    Just (dir, _) -> innerLoop (Set.insert startPos seen) (neg dir, add startPos dir) (count' - 1)
     where
      innerLoop :: Set (Int, Int) -> ((Int, Int), (Int, Int)) -> Int -> (Set (Int, Int), Maybe Bool)
      innerLoop seen' (_, thisPos) count | thisPos == startPos = (seen', Just (count == 0))
      innerLoop seen' (lastDir, thisPos) count =
        if Set.member thisPos seen'
          then (seen', Nothing)
          else case getLoopNeighborDirs (grid Map.! thisPos) of
            Just (dir1, dir2) ->
              if dir1 == lastDir
                then innerLoop seen'' (neg dir2, add dir2 thisPos) (count - 1)
                else innerLoop seen'' (neg dir1, add dir1 thisPos) (count - 1)
            _ -> (seen'', Nothing)
       where
        seen'' = Set.insert thisPos seen'

testInvalidLoops :: Grid -> [(Int, Int)] -> Int -> Maybe Bool
testInvalidLoops grid positions count = snd $ testForLoops' Set.empty positions
 where
  testForLoops' :: Set (Int, Int) -> [(Int, Int)] -> (Set (Int, Int), Maybe Bool)
  testForLoops' seen [] = (seen, Nothing)
  testForLoops' seen (pos : rest) = case testLoop grid seen pos count of
    (seen', Just result) -> (seen', Just result)
    (seen', Nothing) -> testForLoops' seen' rest

updateCandidateGrid :: Grid -> Map (Int, Int) [Char] -> [(Int, Int)] -> Maybe (Map (Int, Int) [Char])
updateCandidateGrid grid oldCandidates positions = if any invalidCandidate updatedCandidates then Nothing else Just newCandidates
 where
  fixCandidateGrid :: Grid -> (Int, Int) -> [((Int, Int), [Char])]
  fixCandidateGrid grid' pos = map (\n -> (n, getCandidates grid' n)) neighbors'
   where
    -- cleanedMap = Map.delete pos candidateMap
    neighbors' = filter (\p -> '.' == Map.findWithDefault '#' p grid) $ map (add pos) neighbors

  invalidCandidate :: ((Int, Int), [Char]) -> Bool
  invalidCandidate (_, chars) = length chars < 2

  cleanedCandidatesMap = Map.withoutKeys oldCandidates (Set.fromList positions)
  updatedCandidates = concat [fixCandidateGrid grid p | p <- positions]
  newCandidates = Map.union (Map.fromList updatedCandidates) cleanedCandidatesMap

fillMissingGrid2 :: Grid -> Map (Int, Int) [Char] -> Int -> Maybe Grid
fillMissingGrid2 previousGrid previousCandidateGrid count = tryCandidates
 where
  tryCandidates :: Maybe Grid
  tryCandidates = case find candidateFilter (Map.toList previousCandidateGrid) of
    Just (pos, [c1, c2]) -> try [c1, c2]
     where
      try :: [Char] -> Maybe Grid
      try [] = Nothing
      try (candidate : remaining) =
        case (validLoopOrOpen, newCandidateGrid) of
          (Just False, _) -> try remaining
          (Just True, _) -> Just nextGrid
          (_, Just newCandidateGrid') ->
            case fillMissingGrid2 nextGrid newCandidateGrid' count of
              Nothing -> try remaining
              r -> r
          (_, Nothing) -> try remaining
       where
        (nextGrid, newTiles) = fillMissingGrid $ Map.insert pos candidate previousGrid
        validLoopOrOpen = testInvalidLoops nextGrid (pos : newTiles) count
        newCandidateGrid = updateCandidateGrid nextGrid previousCandidateGrid (pos : newTiles)
    _ -> Nothing
   where
    candidateFilter :: ((Int, Int), [Char]) -> Bool
    candidateFilter (_, cands) = case cands of
      [_, _] -> True
      _ -> False

-- tryCandidates :: [(Int, Int)] -> Maybe Grid
-- tryCandidates [] = Nothing
-- tryCandidates (c : rest) = case getCandidates newGrid c of
--   Just ['#'] -> Nothing
--   Just candidates -> try candidates
--    where
--     try :: [Char] -> Maybe Grid
--     try [] = Nothing
--     try (candidate : remaining) = case fillMissingGrid2 nextGrid newCandMap count of
--       Nothing -> try remaining
--       result -> result
--      where
--       nextGrid = Map.insert c candidate newGrid
--       newCandMap = fixCandidateGrid newGrid candMap c
--   Nothing -> tryCandidates rest

part2 :: Solver Integer
part2 input = maybe 0 printTime newGrid
 where
  newGrid = fillMissingGrid2 grid candidatesMap (Map.size (Map.filter (/= '#') grid))
  unknownFields = Map.keys $ Map.filter (== '.') grid
  candidatesMap = Map.fromList $ map (\key -> (key, getCandidates grid key)) unknownFields
  grid = fst $ fillMissingGrid (parseGrid input)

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
    [ (1, Known 662985)
    , (3, Known 2663193)
    , (0, Known 8743376654)
    ]
