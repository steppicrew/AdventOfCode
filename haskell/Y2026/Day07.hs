-- | AoC 2026, Day 7.
module Y2026.Day07 (solve) where

import AoC (Day, Expected (..), Solver, dayWith, splitOn)
import AoC.Map (Map)
import qualified AoC.Map as Map
import Data.List (foldl')

type Row = (Map String Rational, (Rational, Rational))

parseInput :: String -> [Row]
parseInput input = map parseLine $ lines input
 where
  parseLine :: String -> Row
  parseLine line = case words line of
    [n, "is", "at", coords] -> (Map.fromList [(n, 1)], parseCoords coords)
    [n, "is", coords, "from", from] -> (Map.fromList [(n, 1), (from, -1)], parseCoords coords)
    [n, "is", "between", n1, "and", n2] -> (Map.fromList [(n, 2), (n1, -1), (n2, -1)], (0, 0))
    _ -> error ("Wrong line format " ++ line)

  parseCoords :: String -> (Rational, Rational)
  parseCoords str = case splitOn "," str of
    [x, y] -> (readSigned x, readSigned y)
    _ -> error ("Wrong coordniates: " ++ str)
   where
    readSigned :: String -> Rational
    readSigned num = case num of
      '+' : n -> fromInteger (read n)
      n -> fromInteger (read n)

mul :: Rational -> Row -> Row
mul f (m, (x, y)) = (Map.map (* f) m, (x * f, y * f))

add :: Rational -> Row -> Row -> Row
add factor r1 = add' (mul factor r1)
 where
  add' :: Row -> Row -> Row
  add' (m1, (x1, y1)) (m2, (x2, y2)) = (Map.filter (/= 0) (Map.unionWith (+) m1 m2), (x1 + x2, y1 + y2))

eliminate :: [Row] -> Map String Row
eliminate [] = Map.empty
eliminate (row : rest) | Map.null (fst row) = eliminate rest
eliminate (row : restRows) = Map.insert name cleanRow newRestMap
 where
  (name, factor) = Map.findMin $ fst row
  normRow = mul (1 / factor) row

  eliminate' :: Row -> Row
  eliminate' row2 = case Map.lookup name (fst row2) of
    Nothing -> row2
    Just f -> add (negate f) normRow row2

  newRestMap = eliminate $ map eliminate' restRows
  subs = [(f, pr) | (n, f) <- Map.toList (Map.delete name (fst normRow)), Just pr <- [Map.lookup n newRestMap]]

  cleanRow = foldl' (\r (f, pr) -> add (negate f) pr r) normRow subs

position :: Map String Row -> String -> (Rational, Rational)
position pivots n = case Map.lookup n pivots of
  Just (m, v) | Map.keys m == [n] -> v
  _ -> error (n ++ " is not determined")

part1 :: Solver (Rational, Rational)
part1 input = position (eliminate (parseInput input)) "SHOVEL"

part2 :: Solver (Rational, Rational)
part2 input = position (eliminate (parseInput input)) "X"

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2026
    7
    part1
    part2
    [ (1, Known (10185, 13797))
    , (0, Known (15589, 12211))
    ]
    [ (0, Known (15026, 12341))
    ]
