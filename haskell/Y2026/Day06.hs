-- | AoC 2026, Day 6.
module Y2026.Day06 (solve) where

import AoC (Day, Expected (..), Solver, dayWith)
import qualified AoC.LazyMap as Map
import AoC.Map (Map)
import Data.List (find, sortOn)
import Data.List.Split (splitOneOf)
import Data.Set (Set)
import qualified Data.Set as Set

parseLine :: Map Int (Set Int) -> String -> Map Int (Set Int)
parseLine _map line = case map (\w -> read w :: Int) $ splitOneOf ",-" line of
  first : rest -> foldr insertOne main rest
   where
    main = Map.insertWith Set.union first (Set.fromList rest) _map
    firstSet = Set.singleton first
    insertOne :: Int -> Map Int (Set Int) -> Map Int (Set Int)
    insertOne x = Map.insertWith Set.union x firstSet
  _ -> error ("Wrong line: " ++ line)

parseInput :: String -> Map Int (Set Int)
parseInput input = foldl parseLine Map.empty $ lines input

buildGrid :: String -> Map (Int, Int) Int
buildGrid input = addNext grid' done'
 where
  m = parseInput input
  (pos_0_0, pos_0_1, pos_1_0) = case find ((== 2) . Set.size . snd) (Map.toList m) of
    Just (k, s) -> (k, Set.elemAt 0 s, Set.elemAt 1 s)
    Nothing -> error "no position with 2 neighbors"
  grid' = Map.fromList [((0 :: Int, 0 :: Int), pos_0_0), ((0, 1), pos_0_1), ((1, 0), pos_1_0)]
  done' = Set.fromList [pos_0_0]
  addNext :: Map (Int, Int) Int -> Set Int -> Map (Int, Int) Int
  addNext grid done =
    case filter (\(_, value) -> Set.notMember value done) $ sortOn fst $ Map.toList grid of
      [] -> grid
      (((x, y), value) : _) -> addNext newGrid' newDone
       where
        newDone = Set.insert value done
        newNeighbors = case Map.lookup value m of
          Just n -> Set.difference n done
          Nothing -> error "next not in grid"
        (newGrid, newNeighbors') = case Map.lookup (x + 1, y - 1) grid of
          Just p -> (Map.insert (x + 1, y) saveNeighbor grid, Set.delete saveNeighbor newNeighbors)
           where
            saveNeighbor = Set.elemAt 0 $ Set.intersection (m Map.! p) newNeighbors
          Nothing -> (grid, newNeighbors)
        newGrid' = case Set.toList newNeighbors' of
          [] -> newGrid
          [n] -> Map.insert (x, y + 1) n newGrid
          [n1, n2] | y == 0 -> case (Set.member n1 s, Set.member n2 s) of
            (True, False) -> addRightDown n2 n1
            (False, True) -> addRightDown n1 n2
            _ -> error ""
           where
            s = m Map.! (newGrid Map.! (x - 1, y + 1))
            addRightDown :: Int -> Int -> Map (Int, Int) Int
            addRightDown right down = Map.insert (x, 1) down $ Map.insert (x + 1, 0) right newGrid
          _ -> error ("Too many neighbors' " ++ show newNeighbors' ++ " at " ++ show done)

part1 :: Solver Int
part1 input = grid Map.! (xMax `div` 2, yMax `div` 2)
 where
  grid = buildGrid input
  (xMax, yMax) = last $ Map.keys grid

part2 :: Solver String
part2 input = show $ tryTransform transformations
 where
  grid' = buildGrid input
  grid = Map.fromList [(v, k) | (k, v) <- Map.toList grid']
  xMax = maximum $ map fst $ Map.keys grid'
  expectedPositions' =
    if xMax > 10
      then [(1 :: Int, (47 :: Int, 30 :: Int)), (2, (29, 59)), (3, (56, 35))]
      else [(1, (11, 20)), (2, (10, 22)), (3, (12, 20))]

  knownIds = map fst expectedPositions'

  currentPositions = map (grid Map.!) knownIds

  expectedPositions = zipWith (curry (\((_, ep), cp) -> (ep, cp))) expectedPositions' currentPositions

  searchedValue = if xMax > 10 then 2026 :: Int else 7

  rotate :: (Int, Int) -> (Int, Int)
  rotate (x, y) = (xMax - y, x)

  flip' :: (Int, Int) -> (Int, Int)
  flip' (x, y) = (xMax - x, y)

  transformations =
    [ id
    , rotate
    , rotate . rotate
    , rotate . rotate . rotate
    , flip'
    , flip' . rotate
    , flip' . rotate . rotate
    , flip' . rotate . rotate . rotate
    ]

  (firstExpected, firstCurrent) = head expectedPositions
  remainingExpectedPositions = tail expectedPositions

  sub :: (Int, Int) -> (Int, Int) -> (Int, Int)
  sub (x1, y1) (x2, y2) = (x1 - x2, y1 - y2)

  add :: (Int, Int) -> (Int, Int) -> (Int, Int)
  add (x1, y1) (x2, y2) = (x1 + x2, y1 + y2)

  tryTransform :: [(Int, Int) -> (Int, Int)] -> (Int, Int)
  tryTransform transforms = case transforms of
    [] -> error "No transformation found"
    transform : rest ->
      if all (\(ep, cp) -> ep == add diff (transform cp)) remainingExpectedPositions
        then add diff $ transform $ grid Map.! searchedValue
        else tryTransform rest
     where
      diff = sub firstExpected $ transform firstCurrent

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2026
    6
    part1
    part2
    [ (1, Known 6)
    , (0, Known 215)
    ]
    [ (1, Known "(12,22)")
    , (0, Known "(37,52)")
    ]
