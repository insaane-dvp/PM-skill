#!/usr/bin/env bash
# Test of coda.sh with a fake free-RAM reading and a temporary queue folder.
# Run: bash scripts/test_coda.sh  → «ok» or the failing cases.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
export CODA_DIR="$T/coda" CODA_ATTESA=1 CODA_PASSO=1
c() { CODA_FREE_MB="$1"; shift; CODA_FREE_MB="$CODA_FREE_MB" bash "$HERE/coda.sh" "$@" 2>&1; }
fail=0
bad() { echo "FAIL $*"; fail=1; }

out="$(c 9300 prendi prova-a pesante 7)"; rc=$?
[ $rc = 0 ] && echo "$out" | grep -q '^PRESO pesante prova-a' || bad "enough RAM must take the turn: rc=$rc $out"

out="$(c 6000 prendi prova-b pesante 7)"; rc=$?
[ $rc = 2 ] && echo "$out" | grep -q '^NON PRESO pesante prova-b' || bad "too little RAM must refuse after the wait: rc=$rc $out"

out="$(c 9300 prendi prova-c pesante 7)"; rc=$?
[ $rc = 0 ] || bad "a second heavy run fits when RAM allows it: rc=$rc $out"

out="$(c 6700 prendi prova-d pesante 6.5)"; rc=$?
[ $rc = 0 ] || bad "a decimal threshold under the free RAM must pass (6.5 GB = 6656 MB): rc=$rc $out"
out="$(c 6600 prendi prova-d2 pesante 6.5)"; rc=$?
[ $rc = 2 ] || bad "6600 MB is under 6.5 GB and must wait: rc=$rc $out"

out="$(c 20000 prendi prova-a locale 6.5)"; rc=$?
[ $rc = 0 ] || bad "the first local stack must be taken: rc=$rc $out"
out="$(c 20000 prendi prova-e locale 6.5)"; rc=$?
[ $rc = 2 ] && echo "$out" | grep -q 'prova-a' || bad "a second local stack must wait and name the holder: rc=$rc $out"

out="$(c 20000 prendi prova-f giro 5)"; rc=$?
[ $rc = 0 ] || bad "the first browser walk must be taken: rc=$rc $out"
out="$(c 20000 prendi prova-g giro 5)"; rc=$?
[ $rc = 2 ] || bad "a second browser walk must wait: rc=$rc $out"

out="$(c 20000 prendi prova-h nuoto 5)"; rc=$?
[ $rc = 1 ] || bad "an unknown run type must be refused at once: rc=$rc $out"

# a holder older than the expiry no longer blocks, and stato says so
printf '%s 6.5\n' "$(( $(date +%s) - 4*3600 ))" > "$CODA_DIR/prova-a.locale"
out="$(c 20000 stato)"
echo "$out" | grep -q 'prova-a locale.*SCADUTO' || bad "an expired holder must show as SCADUTO: $out"
out="$(c 20000 prendi prova-e locale 6.5)"; rc=$?
[ $rc = 0 ] || bad "an expired local stack must not block: rc=$rc $out"

out="$(c 20000 lascia prova-f)"
echo "$out" | grep -q '^LASCIATO prova-f' || bad "lascia must confirm: $out"
c 20000 stato | grep -q 'prova-f' && bad "a released turn must leave stato"

out="$(c 20000 stato)"
echo "$out" | grep -q '^prova-c pesante' || bad "stato must list the live holders: $out"
echo "$out" | grep -q 'liberi 19.5 GB' || bad "stato must print the free RAM: $out"

[ $fail = 0 ] && echo ok
exit $fail
