-- | AoC 2025, Day 9.
module Y2025.Day09 (solve) where

import AoC (Day, Expected (..), Solver, dayWith, splitOn)
import Data.List (foldl', sortOn, tails)
import Data.Maybe (isNothing)

type Pos = (Integer, Integer)
type Border = (Pos, Pos)
type Rectangle = (Pos, Pos)
data Orientation = BottomRightBound | TopLeftBound deriving (Show, Eq)
type OrientedBorder = (Orientation, Border)

parseInput :: String -> [Pos]
parseInput = map split . lines
 where
  split :: String -> Pos
  split s = case splitOn "," s of
    [x, y] -> (read x, read y)
    _ -> error $ "Invalid input line: " ++ s

getRectArea :: Rectangle -> Integer
getRectArea ((x1, y1), (x2, y2)) = (abs (x1 - x2) + 1) * (abs (y1 - y2) + 1)

-- Integer (arbitrary precision) by default so accumulations/products can't
-- silently overflow; switch to Int for speed once you know the range is small.
part1 :: Solver Integer
part1 input = maximum [getRectArea (pos1, pos2) | (pos1 : rest) <- tails points, pos2 <- rest]
 where
  points = parseInput input

part2 :: Solver Integer
part2 input = maximum rectangles
 where
  points = parseInput input

  -- all pairs of points, sorted so that the first point is always the top-left corner of the rectangle
  pointPairs =
    [ ((min x1 x2, min y1 y2), (max x1 x2, max y1 y2))
    | ((x1, y1) : rest) <- tails points
    , (x2, y2) <- rest
    ]

  -- all borders of the rectangles formed by the point pairs
  borders = zip points (tail points ++ [head points])
  topLeft = minimum points
  filterTopLeft (p1, p2) = p1 == topLeft || p2 == topLeft

  -- Get the orientation of a (clockwise) border
  getOrientation :: Border -> Orientation
  getOrientation (pos1@(x1, y1), pos2@(x2, y2))
    | x1 < x2 || y1 > y2 = BottomRightBound
    | x1 > x2 || y1 < y2 = TopLeftBound
    | otherwise = error $ "Invalid horizontal border: " ++ show (pos1, pos2)

  -- Make all borders got clockwise (the borders that contain the top-left-point bust be BottomRightBound)
  clockwiseBorders = case getOrientation (head (filter filterTopLeft borders)) of
    BottomRightBound -> borders
    TopLeftBound -> [(pos2, pos1) | (pos1, pos2) <- borders]

  -- make every border go from small -> large
  normalizeBorder :: Border -> OrientedBorder
  normalizeBorder b@((x1, y1), (x2, y2)) = (getOrientation b, ((min x1 x2, min y1 y2), (max x1 x2, max y1 y2)))

  -- Get all vertical and horizontal borders, ordered by x (vertical) or y (horizontal)
  vBorderOrientations, hBorderOrientations :: [OrientedBorder]
  vBorderOrientations = map normalizeBorder $ sortOn (fst . fst) $ filter (\((x1, _), (x2, _)) -> x1 == x2) clockwiseBorders
  hBorderOrientations = map normalizeBorder $ sortOn (snd . fst) $ filter (\((_, y1), (_, y2)) -> y1 == y2) clockwiseBorders

  -- Get all relevant borders from horizontal/vertical borders
  -- getConstant: get the constant part: y for horizontal and x for vertical
  -- getVariable: get the variable part: x for horizontal and y for vertical
  relevantBorders :: (Pos -> Integer) -> (Pos -> Integer) -> Rectangle -> [OrientedBorder] -> (Maybe OrientedBorder, Bool, Maybe OrientedBorder)
  relevantBorders getConstant getVariable (topLeft', bottomRight) borders' =
    foldl' acc (Nothing, True, Nothing) $ filter f borders'
   where
    topLeftConstant = getConstant topLeft'
    bottomRightConstant = getConstant bottomRight
    topLeftVariable = getVariable topLeft'
    bottomRightVariable = getVariable bottomRight

    -- remove every border with both variable parts outside the rectangle
    f :: OrientedBorder -> Bool
    f (_, (p1, p2)) = not $ getVariable p2 <= topLeftVariable || getVariable p1 >= bottomRightVariable

    -- find the last border above/left of the rectangle, true if nothing is inbetween, the frist below/right of the rectangle
    acc :: (Maybe OrientedBorder, Bool, Maybe OrientedBorder) -> OrientedBorder -> (Maybe OrientedBorder, Bool, Maybe OrientedBorder)
    acc (before, empty, after) b@(_, (b1, _))
      -- the last border above/left of the rectangle
      | getConstant b1 <= topLeftConstant = (Just b, empty, after)
      -- the first border below/right of the rectangle
      | getConstant b1 >= bottomRightConstant = (before, empty, if isNothing after then Just b else after)
      -- Anything inbetween: not empty
      | otherwise = (before, False, after)

  testRectangle :: (Pos, Pos) -> Bool
  testRectangle rect = hEmpty && vEmpty && test above BottomRightBound && test below TopLeftBound && test left BottomRightBound && test right TopLeftBound
   where
    (above, hEmpty, below) = relevantBorders snd fst rect hBorderOrientations
    (left, vEmpty, right) = relevantBorders fst snd rect vBorderOrientations
    test :: Maybe OrientedBorder -> Orientation -> Bool
    test border orientation = case border of
      Just (orientation', _) -> orientation' == orientation
      _ -> False

  rectangles = map getRectArea $ filter testRectangle pointPairs

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2025
    9
    part1
    part2
    [ (1, Known 50) -- ref set 1: runs, expected TBD (orange)
    , (0, Known 4740155680) -- real input (dataset 0): runs, expected TBD
    ]
    [ (1, Known 24)
    , (0, Known 1543501936)
    ]
