#!/usr/bin/env bash
# The open panels: session name -> state -> branch -> how far from main, one line each. Under 2 s, read-only.
# Session names repeat («Polaris objective handoff» three times in a day): the branch is what tells two panels apart.
# Usage (inside the repo): pannelli.sh            the table
#                          pannelli.sh <word>     what that panel wrote last to the owner (word = part of its branch or folder)
# Test: scripts/test_pannelli.sh
set -uo pipefail
common="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || { echo "run it inside the repo" >&2; exit 1; }
PYTHONUTF8=1 python3 - "$(dirname "$common")" "${PM_SESSIONS_DIR:-$HOME/.claude/sessions}" "${PM_PROJECTS_DIR:-$HOME/.claude/projects}" "${1:-}" <<'PY'
import glob, json, os, re, subprocess, sys, time
root, sessions, projects, word = sys.argv[1:5]
def git(cwd, *a):
    r = subprocess.run(["git", "-C", cwd, *a], capture_output=True, text=True, encoding="utf-8")
    return r.stdout.strip() if r.returncode == 0 else ""
def alive(pid):
    if os.name != "nt":
        try: os.kill(pid, 0)
        except ProcessLookupError: return False
        except PermissionError: pass
        return True
    import ctypes
    k = ctypes.windll.kernel32
    h = k.OpenProcess(0x1000, False, pid)
    if not h: return False
    code = ctypes.c_ulong(); k.GetExitCodeProcess(h, ctypes.byref(code)); k.CloseHandle(h)
    return code.value == 259
norm = lambda p: os.path.normcase(os.path.normpath(p))
rows = []
for f in glob.glob(os.path.join(sessions, "*.json")):
    try: d = json.load(open(f, encoding="utf-8"))
    except (OSError, ValueError): continue
    cwd = d.get("cwd") or ""
    if not (norm(cwd) + os.sep).startswith(norm(root) + os.sep) or not alive(d.get("pid", 0)): continue
    rows.append((d, cwd, git(cwd, "rev-parse", "--abbrev-ref", "HEAD") or "?"))
if not word:
    for d, cwd, branch in sorted(rows, key=lambda r: r[2]):
        ago = int((time.time() - d.get("statusUpdatedAt", 0) / 1000) / 60)
        far = git(cwd, "rev-list", "--left-right", "--count", "HEAD...origin/main").split()
        up = int((time.time() - d.get("startedAt", 0) / 1000) / 60)  # as «started … ago» in ListAgents, to find its [ref]
        print(f"{branch} · {d.get('status', '?')} da {ago} min · +{far[0]} -{far[1]} da main · {os.path.basename(cwd)} · «{d.get('name', '?')}» aperta da {up} min"
              if len(far) == 2 else f"{branch} · {d.get('status', '?')} · {os.path.basename(cwd)}")
    print(f"{len(rows)} sessioni aperte") ; sys.exit(0)
hit = [r for r in rows if word.lower() in (r[2] + " " + os.path.basename(r[1])).lower()]
if len(hit) != 1:
    print(f"«{word}»: {len(hit)} pannelli ({', '.join(r[2] for r in hit) or 'nessuno'})"); sys.exit(1)
d, cwd, branch = hit[0]
path = os.path.join(projects, re.sub(r"[^A-Za-z0-9]", "-", cwd), d["sessionId"] + ".jsonl")
said = []
for line in open(path, encoding="utf-8"):
    try: o = json.loads(line)
    except ValueError: continue
    c = (o.get("message") or {}).get("content")
    if o.get("type") == "assistant" and isinstance(c, list):
        said += [((o.get("timestamp") or "")[11:16], b["text"]) for b in c if b.get("type") == "text"]
# the question to the owner opens with ⚠️; after it the panel may only have written a line or two
ask = next((s for s in reversed(said[-6:]) if "⚠️" in s[1][:8]), said[-1] if said else ("", "niente"))
# a SERVE line leaves before the panel writes its question: while it is busy, what is printed may be the one before
late = " · sta ancora scrivendo: può essere la domanda di prima, rilancia fra un minuto" if d.get("status") != "idle" else ""
print(f"{branch} · scritto alle {ask[0]} UTC, ora sono le {time.strftime('%H:%M', time.gmtime())}{late}\n{ask[1][:6000]}")
PY
