-- | Advent of Code dispatcher (all years).
--
-- > cabal run aoc -- <year> <day> [dataset]
--
-- @year@ and @day@ select the puzzle; the optional @dataset@ selects the input
-- file (0 = real input, 1.. = reference sets). With no @dataset@, every combo
-- the day declares an expected value for is run. See "AoC" for details.
--
-- To wire up a new day, add it to 'days' below (new-day.sh does this).
module Main (main) where

import AoC (Day, runDayAll, runDayDataset)
import qualified Data.Map.Strict as Map
import System.Environment (getArgs, getProgName)
import System.Exit (exitFailure)
import System.IO (hPutStrLn, stderr)
import Text.Read (readMaybe)

import qualified Y2025.Day01
import qualified Y2025.Day02
import qualified Y2025.Day03
import qualified Y2025.Day04
import qualified Y2025.Day05
import qualified Y2025.Day06
import qualified Y2025.Day07
import qualified Y2025.Day08
import qualified Y2025.Day09
import qualified Y2026.Day01
import qualified Y2026.Day02
import qualified Y2026.Day03
import qualified Y2026.Day04
import qualified Y2026.Day05
import qualified Y2026.Day06
import qualified Y2026.Day07
import qualified Y2026.Day08
import qualified Y2026.Day09

-- | Registry of solvable days, keyed by @(year, day)@.
days :: Map.Map (Int, Int) Day
days = Map.fromList
  [ ((2025, 1), Y2025.Day01.solve)
  , ((2025, 2), Y2025.Day02.solve)
  , ((2025, 3), Y2025.Day03.solve)
  , ((2025, 4), Y2025.Day04.solve)
  , ((2025, 5), Y2025.Day05.solve)
  , ((2025, 6), Y2025.Day06.solve)
  , ((2025, 7), Y2025.Day07.solve)
  , ((2025, 8), Y2025.Day08.solve)
  , ((2025, 9), Y2025.Day09.solve)
  , ((2026, 1), Y2026.Day01.solve)
  , ((2026, 2), Y2026.Day02.solve)
  , ((2026, 3), Y2026.Day03.solve)
  , ((2026, 4), Y2026.Day04.solve)
  , ((2026, 5), Y2026.Day05.solve)
  , ((2026, 6), Y2026.Day06.solve)
  , ((2026, 7), Y2026.Day07.solve)
  , ((2026, 8), Y2026.Day08.solve)
  , ((2026, 9), Y2026.Day09.solve)
  ]

main :: IO ()
main = do
  args <- getArgs
  case args of
    [y, d]       -> dispatch y d Nothing
    [y, d, dset] -> dispatch y d (Just dset)
    _            -> usage

-- | Parse arguments and run the requested day, or report a helpful error.
-- With no dataset, run every declared combo ('runDayAll'); with one, run just
-- that dataset ('runDayDataset').
dispatch :: String -> String -> Maybe String -> IO ()
dispatch yStr dStr mDset =
  case (readMaybe yStr, readMaybe dStr) of
    (Just y, Just d) ->
      case Map.lookup (y, d) days of
        Nothing -> die $ "year " ++ show y ++ " day " ++ show d
                          ++ " is not registered (available: "
                          ++ show (Map.keys days) ++ ")"
        Just theDay -> case mDset of
          Nothing    -> runDayAll theDay
          Just dStr' -> case readMaybe dStr' of
            Just dataset -> runDayDataset dataset theDay
            Nothing      -> die $ "not a dataset number: " ++ dStr'
    (Nothing, _) -> die $ "not a year: " ++ yStr
    (_, Nothing) -> die $ "not a day number: " ++ dStr

usage :: IO ()
usage = do
  prog <- getProgName
  die $ "usage: " ++ prog ++ " <year> <day> [dataset]\n"
     ++ "  year    e.g. 2025\n"
     ++ "  day     1..25\n"
     ++ "  dataset 0 = real input, 1.. = reference sets\n"
     ++ "          (omit to run every declared combo)"

die :: String -> IO a
die msg = hPutStrLn stderr msg >> exitFailure
