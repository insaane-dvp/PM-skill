#!/usr/bin/env bash
# Test of contesto.sh on fake status-line files. Run: bash scripts/test_contesto.sh  → «ok» or the failing cases.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
fail=0
bad() { echo "FAIL $*"; fail=1; }
riga() { printf '{"context_window":{"current_usage":{"input_tokens":%s,"cache_creation_input_tokens":%s,"cache_read_input_tokens":%s,"output_tokens":900}}}' "$1" "$2" "$3" > "$T/s.json"; }

riga 2 5000 607000
out="$(PM_STATUSLINE_FILE="$T/s.json" bash "$HERE/contesto.sh" 2>&1)"
echo "$out" | grep -q '^contesto 612k token · SOPRA 500k' || bad "612k must be over the default threshold of 500k: $out"

riga 2 5000 207000
out="$(PM_STATUSLINE_FILE="$T/s.json" bash "$HERE/contesto.sh" 2>&1)"
[ "$out" = "contesto 212k token" ] || bad "212k is under the default threshold and must print only the size: $out"

riga 2 1000 90000
out="$(PM_STATUSLINE_FILE="$T/s.json" bash "$HERE/contesto.sh" 2>&1)"
[ "$out" = "contesto 91k token" ] || bad "91k must print only the size: $out"

out="$(PM_STATUSLINE_FILE="$T/s.json" bash "$HERE/contesto.sh" 80 2>&1)"
echo "$out" | grep -q 'SOPRA 80k' || bad "the threshold argument must apply: $out"

out="$(PM_STATUSLINE_FILE="$T/none.json" bash "$HERE/contesto.sh" 2>&1)"; rc=$?
[ $rc = 0 ] && echo "$out" | grep -q '^contesto: non lo so' || bad "a missing file must say «non lo so» and not fail: rc=$rc $out"

[ $fail = 0 ] && echo ok
exit $fail
