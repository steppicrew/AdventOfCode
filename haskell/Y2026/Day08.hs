{-# LANGUAGE NumericUnderscores #-}

-- | AoC 2026, Day 8.
module Y2026.Day08 (solve) where

import AoC (Day, Expected (..), Solver, dayWith)
import Data.List (stripPrefix)

data Config = Config
  { seed :: String
  , passwordStart :: Integer
  , passwordLength :: Integer
  }
  deriving (Show)

parseConfig :: String -> Config
parseConfig input = case lines input of
  [seedLine, startLine, lengthLine] ->
    Config
      { seed = field "Seed: " seedLine
      , passwordStart = read (field "Password start: " startLine)
      , passwordLength = read (field "Password length: " lengthLine)
      }
  _ -> error "unexpected input format"
 where
  field prefix line = case stripPrefix prefix line of
    Just value -> value
    Nothing -> error ("expected " ++ show prefix ++ " in " ++ show line)

-- floor (sqrt value), exact for any size
-- uses Newton's method to evaluate the square root
integerSqrt :: Integer -> Integer
integerSqrt value
  | value < 0 = error "integerSqrt: negative argument"
  | value < 2 = value
  | otherwise = improve value
 where
  improve guess
    | nextGuess >= guess = guess
    | otherwise = improve nextGuess
   where
    nextGuess = (guess + value `div` guess) `div` 2

-- largest k with n + k*(k+1)/2 <= l
-- that makes k' = -1/2 + sqrt(1/4 + 2*(l-n)) = (-1 + sqrt(1 + 8*(l-n))) / 2
-- as we are interested in the largest Integer k that is smaller than k' we can use `integerSqrt`
largestK :: Integer -> Integer -> Integer
largestK l n
  | remaining < 0 = error ("Could not compute largestK: l=" ++ show l ++ " n=" ++ show n)
  | otherwise = (integerSqrt (1 + 8 * remaining) - 1) `div` 2
 where
  remaining = l - n

traceBack :: Integer -> Integer -> Int
traceBack seedLength pos =
  if seedLength <= pos
    then traceBack seedLength sourcePosition
    else fromInteger pos
 where
  -- chunk at iteration k starts at `n + (k*(k+1)/2)` (0-based)
  k = largestK pos seedLength
  -- the first position of the kth chunk (0-based)
  chunkStart = seedLength + (k * (k + 1)) `div` 2
  -- the offset in that chunk
  positionInside = pos - chunkStart
  -- as k is 0-based it's the (k+1)th iteration
  -- the block copied before started from (k+1) until excl. (k+1+k)
  -- so the first char inside that block was (k+1) and the last was (2*k)
  -- the block has been reversed, so we have go backward in this block
  sourcePosition = 2 * k - positionInside

password :: Integer -> String -> String
password offset input = [seed config !! p | p <- seedPositions]
 where
  config' = parseConfig input
  config = config'{passwordStart = passwordStart config' + offset}
  seedLength = toInteger (length (seed config))
  start = passwordStart config - 1 -- input is 1-based
  positionsToFind = [start .. start + passwordLength config - 1]
  seedPositions = [traceBack seedLength p | p <- positionsToFind]

part1 :: Solver String
part1 = password 0

part2 :: Solver String
part2 = password 100_000_000_000_000

-- Only the listed (dataset, _) pairs run: 0 = real input, 1.. = reference sets.
-- Unknown = run, expected TBD (orange); Known v = compare (green/red).
solve :: Day
solve =
  dayWith
    2026
    8
    part1
    part2
    [ (1, Known "dceacbed")
    , (0, Known "rdmrwmhvrwbqhvrd")
    ]
    [ (1, Known "edebcaac")
    , (0, Known "dmbqrvrdmbqhvwrd")
    ]
