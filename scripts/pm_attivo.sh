#!/usr/bin/env bash
# Is a PM already running? A PM is a session that sent messages with its own «<name> (PM):» prefix.
# Usage: pm_attivo.sh <peer name>...   — the peer names ListAgents prints (not your own name).
# Prints «PM: <name> · <n> messages sent as PM · last <HH:MM>» per live PM; prints nothing when there is none.
# Reads only transcripts touched in the last 24 h. Test: scripts/test_pm_attivo.sh
set -uo pipefail
if [ -z "${PM_PROJ_DIR:-}" ]; then
  top="$(git rev-parse --path-format=absolute --show-toplevel 2>/dev/null)" || { echo "run inside the repo, or set PM_PROJ_DIR" >&2; exit 2; }
  PM_PROJ_DIR="$HOME/.claude/projects/$(echo "$top" | sed 's/[^A-Za-z0-9]/-/g')"
fi
recent="$(find "$PM_PROJ_DIR" -maxdepth 1 -name '*.jsonl' -mtime -1 2>/dev/null)"
[ -n "$recent" ] || exit 0
# ISO UTC stamp → local HH:MM (GNU date, else BSD date)
hm() { local t="${1%%.*}"; t="${t%Z}"
  date -d "${t}Z" +%H:%M 2>/dev/null || date -r "$(date -j -u -f '%Y-%m-%dT%H:%M:%S' "$t" +%s)" +%H:%M; }
for n in "$@"; do
  # a sent message is a tool input of an «assistant» line, so its quotes are not escaped; a received or quoted
  # one always is; «api-request-blob» lines repeat old turns and are not messages
  sent="$(echo "$recent" | tr '\n' '\0' | xargs -0 grep -h "\"message\":\"$n (PM):" 2>/dev/null | grep '"type":"assistant"')"
  [ -n "$sent" ] || continue
  last="$(echo "$sent" | grep -o '"timestamp":"[^"]*"' | cut -d'"' -f4 | sort | tail -1)"
  echo "PM: $n · $(echo "$sent" | wc -l | tr -d ' ') messages sent as PM · last ${last:+$(hm "$last")}"
done
exit 0
