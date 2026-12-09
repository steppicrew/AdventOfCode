{- | Shared helpers for Advent of Code, across years.

Days are dispatched by a single @aoc@ executable:

> cabal run aoc -- <year> <day> [dataset]

The optional /dataset/ number selects which input file to read, alongside
the day's source in @Y<year>\/@:

  * @0@ (default) — the real puzzle input, @DayNN_input.txt@
  * @1@, @2@, …   — reference/sample sets, @DayNN_input_refN.txt@

Each day exposes a 'Day' (see 'day') carrying its year and number; the
dispatcher looks it up and runs it with 'runDay'. Set @AOC_DEBUG=1@ to
enable 'debug' messages (to stderr).
-}
module AoC (
  -- * Defining a day
  Day (..),
  Solver,
  Expected (..),
  day,
  dayWith,

  -- * Running a day
  runDayAll,
  runDayDataset,

  -- * Input reading
  readInput,
  readLines,
  readInts,
  inputPath,

  -- * Debug messages
  debug,
  debugShow,

  -- * Output
  printPart,

  -- * Parsing helpers
  splitOn,
  wordsBy,
  transpose,
  pairup,
  ints,
  Grid,
  parseGrid,
  showGrid,
  printGrid,
) where

import Control.Monad (forM_, when)
import Data.Char (isDigit)
import Data.List (foldl', sort, tails, union)
import qualified Data.List.Split as Split
import Data.Map.Strict (Map)
import qualified Data.Map.Strict as Map
import System.CPUTime (getCPUTime)
import System.Environment (lookupEnv)
import System.Exit (exitFailure)
import System.IO (hIsTerminalDevice, hPutStr, hPutStrLn, stderr, stdout)
import Text.Printf (printf)

{- | A solver takes the raw input file contents and produces an answer that
can be shown (an 'Int', 'String', etc.).
-}
type Solver a = String -> a

{- | The expected result of a part on a given dataset.

The three-state model that drives running & coloring:

  * /absent/ from a part's expectation list — do not run this combo.
  * @'Unknown'@ — run it, but the answer isn't recorded yet (shown orange).
  * @'Known' v@ — run it and compare against @v@ (green on match, red on
    mismatch, showing both values).
-}
data Expected a = Known a | Unknown
  deriving (Show)

{- | A day's two solvers plus the year, day, and per-part expectations,
packaged so the dispatcher can store them uniformly. The existential
constraints let each part return whatever type is convenient; 'Eq' is needed
to compare against a 'Known' expected value.
-}
data Day = forall a b.
  (Show a, Eq a, Show b, Eq b) =>
  Day
  { dayYear :: Int
  , dayNumber :: Int
  , part1 :: Solver a
  , part2 :: Solver b
  , expected1 :: [(Int, Expected a)]
  -- ^ (dataset, expectation) for part 1
  , expected2 :: [(Int, Expected b)]
  -- ^ (dataset, expectation) for part 2
  }

{- | Build a 'Day' with no expectations. Since nothing is declared, no dataset
runs under 'runDayAll' and every explicit dataset is "not declared".

> solve :: Day
> solve = day 2025 1 part1 part2
-}
day :: (Show a, Eq a, Show b, Eq b) => Int -> Int -> Solver a -> Solver b -> Day
day y n p1 p2 = Day y n p1 p2 [] []

{- | Build a 'Day' with per-part expectation lists. Only the @(dataset, _)@
pairs listed here ever run.

> solve = dayWith 2025 1 part1 part2
>   [ (1, Known 3), (0, Unknown) ]   -- part 1
>   [ (1, Known 3), (0, Unknown) ]   -- part 2
-}
dayWith ::
  (Show a, Eq a, Show b, Eq b) =>
  Int ->
  Int ->
  Solver a ->
  Solver b ->
  [(Int, Expected a)] ->
  [(Int, Expected b)] ->
  Day
dayWith = Day

{- | Run every declared @(part, dataset)@ combo. Datasets are gathered from
both parts' expectation lists (deduped); reference sets run first in
ascending order, then dataset 0 (the real input) last, since it's usually
the slowest. Each dataset's input is read once and only the parts that
declare it are run. A combo with no entry is skipped entirely.
-}
runDayAll :: Day -> IO ()
runDayAll d@(Day y n _ _ e1 e2) = do
  let datasets = realInputLast (sort (map fst e1 `union` map fst e2))
  forM_ datasets $ \dataset -> do
    input <- readInput y n dataset
    runParts d dataset input
 where
  -- Move dataset 0 (real input) to the end; ref sets stay ascending.
  realInputLast ds = filter (/= 0) ds ++ filter (== 0) ds

{- | Run a single dataset. Each part runs only if it declares an entry for this
dataset. If /neither/ part declares it, the dataset is undeclared: report an
error to stderr and exit non-zero rather than run an undeclared combo.
-}
runDayDataset :: Int -> Day -> IO ()
runDayDataset dataset d@(Day y n _ _ e1 e2)
  | dataset `notElem` (map fst e1 ++ map fst e2) =
      hPutStrLn
        stderr
        ( "dataset "
            ++ show dataset
            ++ " not declared for "
            ++ show y
            ++ " day "
            ++ show n
        )
        >> exitFailure
  | otherwise = do
      input <- readInput y n dataset
      runParts d dataset input

{- | Run whichever of the two parts declare an entry for @dataset@, timing and
printing each with its verdict against the declared expectation.
-}
runParts :: Day -> Int -> String -> IO ()
runParts (Day _ _ p1 p2 e1 e2) dataset input = do
  runPart 1 p1 e1
  runPart 2 p2 e2
 where
  runPart :: (Show a, Eq a) => Int -> Solver a -> [(Int, Expected a)] -> IO ()
  runPart n p es = case lookup dataset es of
    Nothing -> pure () -- undeclared for this part: skip
    Just exp' -> do
      (got, secs) <- timed (p input)
      printPart n dataset (show got, secs) (verdict got exp')

{- | Compare a computed answer against its expectation, capturing the expected
value's shown form for the mismatch message.
-}
verdict :: (Show a, Eq a) => a -> Expected a -> Verdict
verdict _ Unknown = VUnknown
verdict got (Known v)
  | got == v = VMatch
  | otherwise = VMismatch (show v)

{- | Force a pure value (fully, via 'show' to drive evaluation) and return it
alongside the elapsed CPU time in seconds.
-}
timed :: (Show a) => a -> IO (a, Double)
timed x = do
  start <- getCPUTime
  end <- length (show x) `seq` getCPUTime
  pure (x, fromIntegral (end - start) / 1e12)

-- * Input reading -----------------------------------------------------------

{- | Path to the input file for a year, day, and dataset number. Inputs sit
alongside the day's source under @Y<year>\/@.

  * dataset @0@ → @Y2025\/DayNN_input.txt@       (the real input)
  * dataset @k@ → @Y2025\/DayNN_input_refK.txt@  (reference set @k@)
-}
inputPath :: Int -> Int -> Int -> FilePath
inputPath year dayNo dataset
  | dataset <= 0 = printf "Y%d/Day%02d_input.txt" year dayNo
  | otherwise = printf "Y%d/Day%02d_input_ref%d.txt" year dayNo dataset

-- | Read the input file for a year, day, and dataset number.
readInput :: Int -> Int -> Int -> IO String
readInput year dayNo dataset = do
  let path = inputPath year dayNo dataset
  debug ("reading input: " ++ path)
  readFile path

-- | Read the input as a list of lines.
readLines :: Int -> Int -> Int -> IO [String]
readLines year dayNo dataset = lines <$> readInput year dayNo dataset

-- | Read the input as a list of integers, one per line.
readInts :: Int -> Int -> Int -> IO [Int]
readInts year dayNo dataset = map read . lines <$> readInput year dayNo dataset

-- * Debug -------------------------------------------------------------------

{- | Print a debug message to stderr when @AOC_DEBUG=1@. Never touches stdout,
so it won't corrupt the answer.
-}
debug :: String -> IO ()
debug msg = do
  on <- envFlag "AOC_DEBUG"
  when on $ hPutStrLn stderr ("[debug] " ++ msg)

-- | Like 'debug' but for any 'Show'-able value, with a label.
debugShow :: (Show a) => String -> a -> IO ()
debugShow label x = debug (label ++ " = " ++ show x)

-- * Output ------------------------------------------------------------------

-- | The outcome of checking a computed answer against its expectation.
data Verdict
  = -- | equalled a 'Known' value        → green
    VMatch
  | -- | ran, but expectation 'Unknown'  → orange
    VUnknown
  | -- | differed from 'Known' (shown)   → red
    VMismatch String
  deriving (Show, Eq)

{- | Print one part's answer to stdout with its dataset, timing, and a verdict.
Matching answers show green, unknown-expectation orange, mismatches red with
both the got and expected values. ANSI colors are emitted only when stdout is
a terminal, so redirected/piped output stays plain.
-}
printPart :: Int -> Int -> (String, Double) -> Verdict -> IO ()
printPart n dataset (answer, secs) v = do
  tty <- hIsTerminalDevice stdout
  let body = case v of
        VMismatch want ->
          printf
            "Part %d [set %d]: %s  (expected %s)  (%.3fs)"
            n
            dataset
            answer
            want
            secs
        _ ->
          printf "Part %d [set %d]: %s  (%.3fs)" n dataset answer secs
  putStrLn (colorize tty (verdictColor v) body)

-- | ANSI SGR color code for a verdict.
verdictColor :: Verdict -> String
verdictColor VMatch = "32" -- green
verdictColor VUnknown = "33" -- orange/yellow
verdictColor (VMismatch _) = "31" -- red

{- | Wrap text in an ANSI SGR color when on a terminal; otherwise return it
unchanged so piped output has no escape codes.
-}
colorize :: Bool -> String -> String -> String
colorize False _ s = s
colorize True code s = "\ESC[" ++ code ++ "m" ++ s ++ "\ESC[0m"

-- * Parsing helpers ---------------------------------------------------------

{- | Split a list on every occurrence of a delimiter sublist, dropping the
delimiters. E.g. @splitOn \",\" \"a,b,c\" == [\"a\",\"b\",\"c\"]@.
-}
splitOn :: (Eq a) => [a] -> [a] -> [[a]]
splitOn = Split.splitOn

{- | Split a list into maximal runs of elements failing the predicate,
dropping the separators. Useful for splitting on any whitespace/punctuation.
-}
wordsBy :: (a -> Bool) -> [a] -> [[a]]
wordsBy = Split.wordsBy

transpose :: [[a]] -> [[a]]
transpose [] = []
transpose rows = if null firstRow then [] else firstRow : transpose (map tail rows)
 where
  firstRow = foldl' (\acc' row -> case row of [] -> acc'; (x : _) -> acc' ++ [x]) [] rows

pairup :: [a] -> [(a, a)]
pairup l = [(e1, e2) | (e1 : rest) <- tails l, e2 <- rest]

{- | Extract every (optionally signed) integer embedded in a string, ignoring
all other characters. E.g. @ints \"x=3, y=-7\" == [3,-7]@.
-}
ints :: String -> [Integer]
ints [] = []
ints s@(c : cs)
  | c == '-'
  , (d : _) <- cs
  , isDigit d =
      let (num, rest) = span isDigit cs
       in read (c : num) : ints rest
  | isDigit c =
      let (num, rest) = span isDigit s
       in read num : ints rest
  | otherwise = ints cs

-- | A 2D character grid keyed by @(row, col)@ coordinates (both 0-based).
type Grid = Map (Int, Int) Char

-- | Parse newline-separated text into a 'Grid'. Row 0 is the first line.
parseGrid :: String -> Grid
parseGrid = foldl' addRow Map.empty . zip [0 ..] . lines
 where
  addRow g (r, row) =
    foldl' (\g' (c, ch) -> Map.insert (r, c) ch g') g (zip [0 ..] row)

{- | Render a 'Grid' back to text under a title line, one line per row (the
inverse of 'parseGrid'). Cells missing from the map are shown as spaces; an
empty title omits the title line. Pure, so a solver can print it with
@Debug.Trace.trace (showGrid "after fill" g) g@.
-}
showGrid :: String -> Grid -> String
showGrid title grid = header ++ body
 where
  header = if null title then "" else title ++ "\n"
  body
    | Map.null grid = ""
    | otherwise = unlines [[Map.findWithDefault ' ' (r, c) grid | c <- [c0 .. c1]] | r <- [r0 .. r1]]
  ks = Map.keys grid
  (r0, r1) = (minimum (map fst ks), maximum (map fst ks))
  (c0, c1) = (minimum (map snd ks), maximum (map snd ks))

-- | Print a titled 'Grid' to stderr, so it doesn't mix with the part results.
printGrid :: String -> Grid -> IO ()
printGrid title = hPutStr stderr . showGrid title

-- * Internals ---------------------------------------------------------------

-- | True when an environment variable is set to a truthy value (@1@/@true@/@yes@).
envFlag :: String -> IO Bool
envFlag name = do
  mv <- lookupEnv name
  pure $ case mv of
    Just v -> v `elem` ["1", "true", "yes", "True", "TRUE"]
    Nothing -> False
