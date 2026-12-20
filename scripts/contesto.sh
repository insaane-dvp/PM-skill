#!/usr/bin/env bash
# How big is this session's context right now? Read from Claude Code's status-line file, no model call.
# Usage: contesto.sh [threshold_k]   (default 150) → «contesto 212k token · SOPRA 150k: …» or «contesto 91k token».
# The file is %TEMP%\claude-statusline-<session id>.json, written by the owner's status line after every turn;
# PM_STATUSLINE_FILE overrides it. No file → «contesto: non lo so». Test: scripts/test_contesto.sh
set -uo pipefail
SOGLIA="${1:-150}"
F="${PM_STATUSLINE_FILE:-${TEMP:-${TMPDIR:-/tmp}}/claude-statusline-${CLAUDE_CODE_SESSION_ID:-none}.json}"
k=$(python3 - "$F" <<'EOF' 2>/dev/null
import json, sys
u = json.load(open(sys.argv[1], encoding="utf-8"))["context_window"]["current_usage"]
print((u.get("input_tokens", 0) + u.get("cache_creation_input_tokens", 0) + u.get("cache_read_input_tokens", 0)) // 1000)
EOF
)
[ -n "$k" ] || { echo "contesto: non lo so (nessun file della status line per questa sessione)"; exit 0; }
if [ "$k" -ge "$SOGLIA" ]; then
  echo "contesto ${k}k token · SOPRA ${SOGLIA}k: proponi al proprietario il checkpoint e il /clear, poi aspetta il suo sì"
else
  echo "contesto ${k}k token"
fi
