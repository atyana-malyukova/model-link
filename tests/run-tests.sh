#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
BIN="$ROOT/bin/model-link"
WORK=$(mktemp -d)
trap 'rm -rf -- "$WORK"' EXIT

pass=0
fail=0

check() {
  local label=$1
  shift
  if "$@"; then
    pass=$((pass + 1))
    printf 'ok %s\n' "$label"
  else
    fail=$((fail + 1))
    printf 'not ok %s\n' "$label"
  fi
}

expect_status() {
  local want=$1
  shift
  local got=0
  "$@" >/dev/null 2>&1 || got=$?
  [ "$got" -eq "$want" ]
}

mkdir -p "$WORK/models" "$WORK/cache"
cat >"$WORK/config.json" <<JSON
{
  "cache_root": "$WORK/cache",
  "links": [
    { "name": "models", "source": "$WORK/models", "mode": "symlink" }
  ]
}
JSON

cat >"$WORK/bad.json" <<JSON
{
  "cache_root": "$WORK/cache",
  "links": [
    { "name": "gone", "source": "$WORK/gone", "mode": "symlink" }
  ]
}
JSON

check "check reports drift" expect_status 3 "$BIN" --config "$WORK/config.json" --check
check "apply creates link" expect_status 0 "$BIN" --config "$WORK/config.json" --apply
check "link points at source" [ "$(readlink -- "$WORK/cache/models")" = "$WORK/models" ]
check "check passes after apply" expect_status 0 "$BIN" --config "$WORK/config.json" --check
check "apply is idempotent" expect_status 0 "$BIN" --config "$WORK/config.json" --apply
check "dry run writes nothing" expect_status 0 "$BIN" --config "$WORK/config.json" --dry-run
rm -f -- "$WORK/cache/models"
check "drift returns after removal" expect_status 3 "$BIN" --config "$WORK/config.json" --check
check "missing source fails" expect_status 4 "$BIN" --config "$WORK/bad.json" --apply

printf '%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
