YEAR="${AOC_YEAR:-2026}"
TEMPLATE_FILE="${AOC_TEMPLATE_FILE:?AOC_TEMPLATE_FILE must be set}"

find_root() {
  if git rev-parse --show-toplevel >/dev/null 2>&1; then
    git rev-parse --show-toplevel
  else
    pwd
  fi
}

ROOT="$(find_root)"

usage() {
  cat <<'EOF'
Advent of Code 2026 helper (Nix-managed)

Usage:
  aoc new    [day] [--no-fetch] [--force]     Create src/bin/dayXX.rs & fetch input
  aoc fetch  [day] [--force]                  Download inputs/dayXX.txt from AoC
  aoc run    [day] [--release] [--example]    Run solution for dayXX
  aoc test   [day]                            Run cargo test (for dayXX or all)
  aoc bench  [day]                            Run release build with timing (dayXX or all)
  aoc status                                  Show session & day progress overview
  aoc help                                    Show this help

Session lookup order:
  1. $AOC_SESSION environment variable
  2. ./.env (AOC_SESSION=...)
  3. ${XDG_CONFIG_HOME:-$HOME/.config}/aoc/session

If [day] is omitted during Dec 1-25, today's day number is used automatically.
EOF
}

resolve_day() {
  local raw="${1:-}"
  if [[ -z "$raw" ]]; then
    local month day_today
    month="$(date +%m)"
    day_today="$(date +%d)"
    if [[ "$month" == "12" && $((10#$day_today)) -ge 1 && $((10#$day_today)) -le 25 ]]; then
      raw="$day_today"
    else
      echo "error: day argument is required (e.g. 'aoc fetch 1')." >&2
      exit 1
    fi
  fi

  raw="${raw#day}"
  if [[ ! "$raw" =~ ^[0-9]+$ ]]; then
    echo "error: invalid day '$raw' (expected 1..25)." >&2
    exit 1
  fi

  local num=$((10#$raw))
  if (( num < 1 || num > 25 )); then
    echo "error: day must be between 1 and 25 (got $num)." >&2
    exit 1
  fi

  printf '%d' "$num"
}

pad_day() {
  printf '%02d' "$1"
}

load_session() {
  if [[ -n "${AOC_SESSION:-}" ]]; then
    printf '%s' "$AOC_SESSION"
    return 0
  fi

  local env_file="$ROOT/.env"
  if [[ -f "$env_file" ]]; then
    local line val
    line="$(grep -E '^[[:space:]]*(export[[:space:]]+)?AOC_SESSION=' "$env_file" | tail -n 1 || true)"
    if [[ -n "$line" ]]; then
      val="${line#*=}"
      val="$(printf '%s' "$val" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e 's/^"//' -e 's/"$//' -e "s/^'//" -e "s/'$//")"
      if [[ -n "$val" ]]; then
        printf '%s' "$val"
        return 0
      fi
    fi
  fi

  local config_session="${XDG_CONFIG_HOME:-$HOME/.config}/aoc/session"
  if [[ -f "$config_session" ]]; then
    local val
    val="$(tr -d '[:space:]' < "$config_session")"
    if [[ -n "$val" ]]; then
      printf '%s' "$val"
      return 0
    fi
  fi

  return 1
}

cmd_fetch() {
  local day_arg=""
  local force=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -f|--force) force=1 ;;
      -h|--help) usage; return 0 ;;
      -*) echo "error: unknown option '$1'" >&2; exit 1 ;;
      *) day_arg="$1" ;;
    esac
    shift
  done

  local day_num day_pad dest
  day_num="$(resolve_day "$day_arg")"
  day_pad="$(pad_day "$day_num")"
  dest="$ROOT/inputs/day${day_pad}.txt"

  mkdir -p "$ROOT/inputs"

  if [[ -s "$dest" && "$force" -eq 0 ]]; then
    echo "inputs/day${day_pad}.txt already exists (use --force to re-download)."
    return 0
  fi

  local session
  if ! session="$(load_session)"; then
    cat >&2 <<EOF
error: AOC_SESSION is not set.
Set it via one of:
  1) cp .env.example .env && edit AOC_SESSION=...
  2) export AOC_SESSION=<your-session-cookie>
  3) echo <your-session-cookie> > "${XDG_CONFIG_HOME:-$HOME/.config}/aoc/session"
EOF
    exit 1
  fi

  local url="https://adventofcode.com/${YEAR}/day/${day_num}/input"
  local tmp_file
  tmp_file="$(mktemp)"
  trap 'rm -f "$tmp_file"' RETURN

  echo "Fetching $url ..."
  local http_code
  http_code="$(curl -sS -w '%{http_code}' \
    -H "Cookie: session=${session}" \
    -H "User-Agent: ${AOC_USER_AGENT:-https://github.com/citrusinesis/adventofcode2026 by me@jihosong.dev}" \
    -o "$tmp_file" \
    "$url")"

  case "$http_code" in
    200)
      mv "$tmp_file" "$dest"
      local lines bytes
      lines="$(wc -l < "$dest" | tr -d ' ')"
      bytes="$(wc -c < "$dest" | tr -d ' ')"
      echo "Saved inputs/day${day_pad}.txt (${lines} lines, ${bytes} bytes)."
      ;;
    400|500)
      echo "error: HTTP $http_code — session cookie may be invalid or expired." >&2
      head -n 5 "$tmp_file" >&2 || true
      exit 1
      ;;
    404)
      echo "error: HTTP 404 — Day ${day_num} (${YEAR}) is not unlocked yet." >&2
      exit 1
      ;;
    *)
      echo "error: unexpected HTTP $http_code while fetching $url" >&2
      head -n 5 "$tmp_file" >&2 || true
      exit 1
      ;;
  esac
}

cmd_new() {
  local day_arg=""
  local no_fetch=0
  local force=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --no-fetch) no_fetch=1 ;;
      -f|--force) force=1 ;;
      -h|--help) usage; return 0 ;;
      -*) echo "error: unknown option '$1'" >&2; exit 1 ;;
      *) day_arg="$1" ;;
    esac
    shift
  done

  local day_num day_pad src_file example_file
  day_num="$(resolve_day "$day_arg")"
  day_pad="$(pad_day "$day_num")"
  src_file="$ROOT/src/bin/day${day_pad}.rs"
  example_file="$ROOT/inputs/day${day_pad}.example.txt"

  mkdir -p "$ROOT/src/bin" "$ROOT/inputs"

  if [[ -f "$src_file" && "$force" -eq 0 ]]; then
    echo "src/bin/day${day_pad}.rs already exists (use --force to overwrite)."
  else
    sed -e "s/__DAY_NUM__/${day_num}/g" -e "s/__DAY_PAD__/${day_pad}/g" "$TEMPLATE_FILE" > "$src_file"
    echo "Created src/bin/day${day_pad}.rs"
  fi

  if [[ ! -f "$example_file" ]]; then
    : > "$example_file"
    echo "Created inputs/day${day_pad}.example.txt"
  fi

  if [[ "$no_fetch" -eq 0 ]]; then
    if load_session >/dev/null 2>&1; then
      local fetch_args=("$day_num")
      if [[ "$force" -eq 1 ]]; then
        fetch_args+=(--force)
      fi
      cmd_fetch "${fetch_args[@]}"
    else
      echo "Skipping input fetch (AOC_SESSION not configured yet; run 'aoc fetch ${day_num}' later)."
    fi
  fi
}

cmd_run() {
  local day_arg=""
  local release=0
  local example=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -r|--release) release=1 ;;
      -e|--example) example=1 ;;
      -h|--help) usage; return 0 ;;
      -*) echo "error: unknown option '$1'" >&2; exit 1 ;;
      *) day_arg="$1" ;;
    esac
    shift
  done

  local day_num day_pad
  day_num="$(resolve_day "$day_arg")"
  day_pad="$(pad_day "$day_num")"

  local cargo_args=(run --manifest-path "$ROOT/Cargo.toml" --bin "day${day_pad}")
  if [[ "$release" -eq 1 ]]; then
    cargo_args+=(--release)
  fi

  if [[ "$example" -eq 1 ]]; then
    AOC_EXAMPLE=1 cargo "${cargo_args[@]}"
  else
    cargo "${cargo_args[@]}"
  fi
}

cmd_test() {
  local day_arg="${1:-}"
  if [[ -z "$day_arg" ]]; then
    cargo test --manifest-path "$ROOT/Cargo.toml"
  else
    local day_num day_pad
    day_num="$(resolve_day "$day_arg")"
    day_pad="$(pad_day "$day_num")"
    cargo test --manifest-path "$ROOT/Cargo.toml" --bin "day${day_pad}"
  fi
}

cmd_bench() {
  local day_arg="${1:-}"
  if [[ -n "$day_arg" ]]; then
    cmd_run "$day_arg" --release
    return 0
  fi

  local found=0
  local f base
  for f in "$ROOT"/src/bin/day*.rs; do
    [[ -e "$f" ]] || continue
    found=1
    base="$(basename "$f" .rs)"
    cargo run --quiet --release --manifest-path "$ROOT/Cargo.toml" --bin "$base"
  done

  if [[ "$found" -eq 0 ]]; then
    echo "No solutions found in src/bin/day*.rs yet. Run 'aoc new 1' to start."
  fi
}

cmd_status() {
  if load_session >/dev/null 2>&1; then
    echo "Session : configured"
  else
    echo "Session : NOT configured (set AOC_SESSION or .env)"
  fi
  echo "Year    : ${YEAR}"
  echo ""
  printf "%-8s %-10s %-10s\n" "Day" "Code" "Input"
  printf "%-8s %-10s %-10s\n" "----" "--------" "--------"

  local any=0
  local d dp has_code has_input
  for d in $(seq 1 25); do
    dp="$(pad_day "$d")"
    has_code="-"
    has_input="-"
    [[ -f "$ROOT/src/bin/day${dp}.rs" ]] && has_code="yes"
    [[ -s "$ROOT/inputs/day${dp}.txt" ]] && has_input="yes"
    if [[ "$has_code" == "yes" || "$has_input" == "yes" ]]; then
      any=1
      printf "day%-5s %-10s %-10s\n" "$dp" "$has_code" "$has_input"
    fi
  done

  if [[ "$any" -eq 0 ]]; then
    echo "(no days created yet — run 'aoc new 1')"
  fi
}

subcmd="${1:-help}"
shift || true

case "$subcmd" in
  fetch)  cmd_fetch "$@" ;;
  new)    cmd_new "$@" ;;
  run)    cmd_run "$@" ;;
  test)   cmd_test "$@" ;;
  bench)  cmd_bench "$@" ;;
  status) cmd_status "$@" ;;
  help|-h|--help) usage ;;
  *)
    echo "error: unknown subcommand '$subcmd'" >&2
    echo "" >&2
    usage >&2
    exit 1
    ;;
esac
