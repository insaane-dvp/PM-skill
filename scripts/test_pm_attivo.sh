#!/usr/bin/env bash
# Test of pm_attivo.sh on fake transcripts. Run: bash scripts/test_pm_attivo.sh  → «ok» or the failing case.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
# a live PM: its own name, and messages it sent with its «(PM):» prefix
cat > "$T/pm.jsonl" <<'EOF'
{"type":"user","message":{"content":"This session is quotan-zz [abcdef] — the name other sessions use"}}
{"type":"assistant","timestamp":"2026-12-01T09:40:00.000Z","message":{"content":[{"type":"tool_use","name":"SendMessage","input":{"to":"quotan-yy","message":"quotan-zz (PM): your lane"}}]}}
{"type":"assistant","timestamp":"2026-12-01T10:05:00.000Z","message":{"content":[{"type":"tool_use","name":"SendMessage","input":{"to":"quotan-yy","message":"quotan-zz (PM): go setup"}}]}}
{"type":"api-request-blob","message":{"role":"assistant","content":[{"type":"tool_use","name":"SendMessage","input":{"to":"quotan-yy","message":"quotan-zz (PM): your lane"}}]}}
EOF
# a worker panel that only received the PM's message
cat > "$T/worker.jsonl" <<'EOF'
{"type":"user","message":{"content":"This session is quotan-yy [123456] — the name other sessions use"}}
{"type":"user","message":{"content":"<cross-session-message from-name=\"quotan-zz\">quotan-zz (PM): your lane</cross-session-message>"}}
{"type":"assistant","timestamp":"2026-12-01T11:00:00.000Z","message":{"content":[{"type":"tool_use","name":"Bash","input":{"command":"grep '\"message\":\"quotan-zz (PM):' x.jsonl"}}]}}
EOF
# yesterday's PM, no longer live
cat > "$T/old.jsonl" <<'EOF'
{"type":"user","message":{"content":"This session is quotan-ae [fedcba] — the name other sessions use"}}
{"type":"assistant","message":{"content":[{"type":"tool_use","name":"SendMessage","input":{"to":"quotan-yy","message":"quotan-ae (PM): night"}}]}}
EOF
out="$(TZ=UTC PM_PROJ_DIR="$T" bash "$HERE/pm_attivo.sh" quotan-zz quotan-yy 2>&1)"
fail=0
echo "$out" | grep -q '^PM: quotan-zz · 2 ' || { echo "FAIL live PM not reported once per message sent: $out"; fail=1; }
echo "$out" | grep -q 'last 10:05$' || { echo "FAIL time is not its last message's: $out"; fail=1; }
echo "$out" | grep -q 'quotan-yy' && { echo "FAIL worker reported as PM: $out"; fail=1; }
echo "$out" | grep -q 'quotan-ae' && { echo "FAIL a PM not passed as live was reported: $out"; fail=1; }
none="$(PM_PROJ_DIR="$T" bash "$HERE/pm_attivo.sh" quotan-yy 2>&1)"
[ -z "$none" ] || { echo "FAIL output without a live PM: $none"; fail=1; }
[ $fail = 0 ] && echo ok
exit $fail
