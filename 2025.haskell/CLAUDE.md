# AdventOfCode 2025.haskell — project guide

Multi-year Advent of Code solutions in Haskell. A single `aoc` executable
dispatches to any year's day against any input set.

## Running

```sh
./run.sh <year> <day> [dataset]     # dataset: 0 = real input, 1.. = ref sets
./run.sh 2025 1        # 2025 day 1, EVERY declared combo (see Expected results)
./run.sh 2025 1 0      # 2025 day 1, real input only
./run.sh 2025 1 1      # 2025 day 1, reference set 1 only
AOC_DEBUG=1 ./run.sh 2025 1 1       # debug messages on stderr
cabal build all
```

`run.sh` wraps `cabal run -v0 aoc -- <year> <day> [dataset]`.

## Expected results & colored output

Each day declares, per part, which datasets to run and their expected answers,
via `dayWith` (from "AoC"). Only listed `(dataset, _)` pairs ever run — dataset
`0` is the real input, `1..` the reference sets. The per-entry state mirrors a
JS `undefined`/`null`/value:

```haskell
solve = dayWith 2025 1 part1 part2
  [ (1, Known 3), (0, Unknown) ]   -- part 1: ref set 1 = 3; real input TBD
  [ (1, Known 6), (0, Unknown) ]   -- part 2
```

- **absent** from the list → don't run this combo (like `undefined`).
- **`Unknown`** → run, answer not recorded yet → **orange**.
- **`Known v`** → run and compare → **green** on match, **red** on mismatch
  (prints both the got value and the expected one).

`./run.sh Y D` runs every declared combo; `./run.sh Y D N` runs just dataset
`N` (error if `N` isn't declared for either part). Expected values are typed —
they must match the part's result type and need `Eq` (all `Show`/`Eq` types
work). ANSI colors are emitted only when stdout is a TTY, so piped/redirected
output stays plain. `day` (no expectations) still exists but nothing runs under
it; prefer `dayWith`. `new-day.sh` scaffolds the `dayWith` skeleton.

## Adding a day

```sh
./new-day.sh <year> <day>           # e.g. ./new-day.sh 2025 3  or  ./new-day.sh 2026 1
```

`new-day.sh` creates `Y<year>/DayNN.hs` + input files and registers the module
in `x2025-haskell.cabal` (the `days` library), `app/Main.hs` (the dispatcher
map), and — for a brand-new year — `hie.yaml`. Don't wire days up by hand;
use the script so all three stay in sync.

## Layout

```
lib/AoC.hs         shared helpers: input reading, debug, output, parsing (library aoc-lib)
app/Main.hs        dispatcher, keyed by (year, day)                       (executable aoc)
Y<year>/DayNN.hs   one module per day (module Y<year>.DayNN)              (library days)
Y<year>/DayNN_input.txt        real input   (GITIGNORED — personal per account)
Y<year>/DayNN_input_refN.txt   reference sets (committed)
```

Each day exposes `solve :: Day` (built with `AoC.day year dayNo part1 part2`);
inputs sit next to the day's source, filename matching the module (`Day01.hs`
→ `Day01_input.txt`). Multiple reference sets per day are supported.

## Conventions & gotchas

- **Component names:** the helpers library is `aoc-lib` (not `aoc`) — cabal
  forbids a library and executable sharing a name; the executable is `aoc`.
- **Build on Arch Linux:** `cabal.project` forces dynamic linking because
  Arch's system `ghc` ships only `.dyn_hi` interface files. Without it the
  build fails with `Could not find module 'Prelude'`. Don't remove it.
- **Real inputs are gitignored** (`Y*/Day*_input.txt`). Reference sets are
  committed so every day stays runnable after a fresh clone.
- **HLS:** `hie.yaml` maps source paths to cabal components; more specific
  paths must precede the per-year `days` entries. Regenerate carefully — plain
  `gen-hie` mis-orders/over-broadens these.

## Debugging a solution

- `AoC.debug` / `debugShow` (stderr, gated by `AOC_DEBUG=1`) are the intended
  debug channel, but they live in `IO`. Solvers and their helpers (e.g.
  `processPart1`) are **pure**, so you can't call them there.
- To inspect a value inside a pure function without changing its type, wrap the
  return value with `Debug.Trace.traceShow x x` (or `trace ("label " ++ show x) x`).
  Prints to stderr, returns the value unchanged, lazy (only fires when forced).
  It's a temporary hack — remove before committing; prefer `scanl'` if you want
  all intermediate fold states as real output.
- Compiling a scratch `.hs` with plain `ghc` on this Arch box fails to find
  `Prelude` — pass `-dynamic` (same reason as the `cabal.project` note above).
