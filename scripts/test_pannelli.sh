#!/usr/bin/env bash
# Test of pannelli.sh on a made-up repo, session registry and transcript. Run: bash scripts/test_pannelli.sh → «ok» or the failing case.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
fail=0; bad() { echo "FAIL $*"; fail=1; }
G() { git -C "$1" -c user.name=t -c user.email=t@t -c commit.gpgsign=false "${@:2}" >/dev/null 2>&1; }
git init -q -b main "$T/repo"; G "$T/repo" commit --allow-empty -m a
G "$T/repo" update-ref refs/remotes/origin/main HEAD
G "$T/repo" worktree add -b fix/12-window "$T/repo/wt/window"; G "$T/repo/wt/window" commit --allow-empty -m b
G "$T/repo" worktree add -b fix/34-totals "$T/repo/wt/totals"
PYTHONUTF8=1 python3 - "$T" <<'PY'
import json, os, re, subprocess, sys, time
t = sys.argv[1]; os.makedirs(t + "/s"); wt = lambda n: os.path.join(t, "repo", "wt", n)
# one live process for the open panels, one already ended for the closed one
live = os.getppid() if os.name != "nt" else int(subprocess.check_output(["powershell", "-NoProfile", "-Command", "(Get-Process explorer | Select-Object -First 1).Id"]))
gone = subprocess.Popen([sys.executable, "-c", ""]); gone.wait()
def s(n, cwd, pid, sid, name="Same name"):
    json.dump({"pid": pid, "sessionId": sid, "cwd": cwd, "name": name, "status": "idle", "statusUpdatedAt": time.time() * 1000, "startedAt": (time.time() - 660) * 1000}, open(f"{t}/s/{n}.json", "w"))
s(1, wt("window"), live, "aa"); s(2, wt("totals"), live, "bb"); s(3, wt("window"), gone.pid, "cc", "Closed"); s(4, t, live, "dd", "Other project")
p = f"{t}/p/" + re.sub(r"[^A-Za-z0-9]", "-", wt("window")); os.makedirs(p)
say = lambda x: json.dumps({"type": "assistant", "timestamp": "2026-12-29T09:10:00Z", "message": {"content": [{"type": "text", "text": x}]}}) + "\n"
open(p + "/aa.jsonl", "w", encoding="utf-8").write(say("old") + say("⚠️ WINDOW · the question") + say("Sent."))
PY
run() { (cd "$T/repo" && PM_SESSIONS_DIR="$T/s" PM_PROJECTS_DIR="$T/p" bash "$HERE/pannelli.sh" "$@" 2>&1); }
out="$(run)"
echo "$out" | grep -q '^fix/12-window · idle da 0 min · +1 -0 da main · window' || bad "the table names branch, state and distance: $out"
echo "$out" | grep -q '«Same name» aperta da 11 min' || bad "the table says how long ago each session opened: $out"
echo "$out" | grep -q '^2 sessioni aperte' || bad "closed sessions and other projects are left out: $out"
out="$(run window)"; echo "$out" | grep -q 'WINDOW · the question' || bad "the question is found under a later short line: $out"
echo "$out" | grep -q 'sta ancora scrivendo' && bad "an idle panel has finished writing: $out"
sed -i 's/"status": "idle"/"status": "busy"/' "$T/s/1.json"
out="$(run window)"; echo "$out" | head -1 | grep -q 'sta ancora scrivendo' || bad "a busy panel may not have written its question yet: $out"
out="$(run wt-nothing)"; [ $? = 1 ] && echo "$out" | grep -q 'nessuno' || bad "an unknown word says so: $out"
[ $fail = 0 ] && echo ok; exit $fail
