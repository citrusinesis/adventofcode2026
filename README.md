# Advent of Code 2026

Advent of Code 2026 workspace.
The `aoc` helper CLI (input downloading, scaffolding, running, testing, and benchmarking) is packaged under `nix/` using `writeShellApplication`.

## 1. Entering the Environment

```bash
# With direnv (recommended)
direnv allow

# Or directly with Nix
nix develop
```

Entering the `devShell` provides the pinned Rust toolchain (`rustc`, `cargo`, `clippy`, `rustfmt`, `rust-analyzer`, `rust-src`) and the `aoc` CLI on `PATH`.

> Outside the `devShell`, you can also invoke the helper directly via `nix run .#aoc -- <subcommand>`.

## 2. Configuring Your AoC Session Cookie

To download puzzle inputs automatically, configure your Advent of Code session cookie:

1. Log in at https://adventofcode.com/2026
2. Open browser DevTools -> `Application` (or `Storage`) -> `Cookies` -> copy the `session` value
3. Provide it via any of the following (checked in order):

```bash
# Option 1: project-local .env (gitignored, auto-loaded by direnv)
cp .env.example .env
# Set AOC_SESSION=<your-session-cookie> in .env

# Option 2: XDG user config file (reusable across years)
mkdir -p ~/.config/aoc
echo "<your-session-cookie>" > ~/.config/aoc/session

# Option 3: environment variable
export AOC_SESSION="<your-session-cookie>"
```

## 3. `aoc` CLI Usage

During December 1–25, omitting `[day]` automatically selects today's day number.

```bash
# Scaffold a new day (creates src/bin/day01.rs, inputs/day01.example.txt, and fetches input)
aoc new 1

# Download puzzle input only (skips if already present; use --force to overwrite)
aoc fetch 1
aoc fetch 1 --force

# Run a solution (prints Part 1 & Part 2 answers with timings)
aoc run 1
aoc run 1 --example    # Run against inputs/day01.example.txt
aoc run 1 --release    # Run in release mode

# Run tests (tests read inputs/dayXX.example.txt via read_example)
aoc test 1             # Test day01 only
aoc test               # Run all tests

# Benchmark release builds
aoc bench 1            # Benchmark day01
aoc bench              # Benchmark all implemented days

# Show session status and day progress
aoc status
```

## 4. Directory Layout

```text
.
├── flake.nix                  # flake-parts entry point
├── flake.lock
├── nix/
│   ├── toolchain.nix          # fenix Rust toolchain module
│   ├── aoc.nix                # aoc CLI package & app module
│   ├── devshell.nix           # devShell module
│   ├── scripts/
│   │   └── aoc.sh             # aoc helper shell script
│   └── templates/
│       └── day.rs             # per-day Rust solution template
├── .envrc                     # direnv (use flake + dotenv_if_exists)
├── .env.example               # AOC_SESSION template
├── Cargo.toml
├── src/
│   ├── lib.rs                 # input reader & timing runner
│   └── bin/
│       └── day01.rs           # per-day solution binary
└── inputs/
    ├── day01.txt              # personal puzzle input (gitignored)
    └── day01.example.txt      # example input (gitignored)
```
