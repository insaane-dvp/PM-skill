#!/usr/bin/env bash
# What moved on GitHub around our open lanes since a moment: colleagues' comments and reviews, tags and assignments in
# issues no lane lists, how far each lane's branch is from main, what is in production. Read-only (one git fetch).
# Usage: novita_filoni.sh <since, ISO UTC> <lane>=<branch or sha>:<n,n,...> ...      (run inside the repo)
#   novita_filoni.sh 2026-12-27T00:30:00Z totale-3457=fix/3457-totale:3457,1694 pos-2739=fix/2739-testi:2739,4330
# Open PRs of ours that no lane lists are read too. Exit 1 + «NON LETTO» = a read failed: that part is unknown, not empty.
# Test: scripts/test_novita_filoni.sh
set -uo pipefail
S="${1:-}"; shift || true
[[ "$S" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}Z$ && $# -gt 0 ]] || { sed -n '4,5p' "$0" >&2; exit 2; }
R="${NOVITA_REPO:-quotan-ai/preventivi-ai}"
L="${NOVITA_LOGIN:-$(gh api user -q .login)}"; [ -n "$L" ] || { echo "NON LETTO: gh user (gh auth status)"; exit 1; }
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
get() { # <file> <path> [gh options]: a failed read leaves a line in «errors», never an empty answer
  local f="$1" p="$2"; shift 2
  timeout 45 gh api "$@" "repos/$R/$p" > "$T/$f" 2>/dev/null || { echo "${p%%\?*}" >> "$T/errors"; rm -f "$T/$f"; }
}
all=(--paginate --slurp)
get comments.json "issues/comments?since=$S&per_page=100" "${all[@]}" &
get inline.json "pulls/comments?since=$S&per_page=100" "${all[@]}" &
get issues.json "issues?since=$S&state=all&per_page=100" "${all[@]}" &
get pulls.json "pulls?state=open&per_page=100" "${all[@]}" &
for w in backend frontend; do get "prod_$w.json" "actions/workflows/deploy-$w-prod.yml/runs?status=success&per_page=1" & done
{ timeout 60 git fetch -q origin 2>/dev/null || echo "git fetch origin" >> "$T/errors"; } &
wait

export PYTHONUTF8=1
# second round: the reviews of the lanes' and our open PRs, and who assigned us the issues no lane lists
python3 - "$T" "$L" "$@" > "$T/second" <<'PY'
import json, os, sys
t, me, lanes = sys.argv[1], sys.argv[2], sys.argv[3:]
def pages(f):
    p = os.path.join(t, f)
    return [x for page in json.load(open(p, encoding="utf-8")) for x in page] if os.path.exists(p) else []
known = {n for l in lanes for n in l.rpartition(":")[2].split(",")}
for p in pages("pulls.json"):
    if str(p["number"]) in known or p["user"]["login"] == me: print("reviews", p["number"])
for i in pages("issues.json"):
    if str(i["number"]) not in known and any(a["login"] == me for a in i["assignees"]): print("events", i["number"])
PY
while read -r kind n; do
  n="${n%$'\r'}"
  if [ "$kind" = reviews ]; then get "reviews_$n.json" "pulls/$n/reviews?per_page=100" "${all[@]}" &
  else get "events_$n.json" "issues/$n/events?per_page=100" "${all[@]}" & fi
  [ "$(jobs -rp | wc -l)" -lt 10 ] || wait -n
done < "$T/second"
wait

python3 - "$T" "$L" "$S" "$@" <<'PY'
import datetime, glob, json, os, re, subprocess, sys
t, me, since, lanes = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
def load(f):
    p = os.path.join(t, f)
    return json.load(open(p, encoding="utf-8")) if os.path.exists(p) else None
def pages(f): return [x for page in load(f) or [] for x in page]
def git(*a):
    r = subprocess.run(["git", *a], capture_output=True, text=True, encoding="utf-8")
    return r.returncode, r.stdout.strip()
def hm(s): return datetime.datetime.fromisoformat(s.replace("Z", "+00:00")).astimezone().strftime("%d/%m %H:%M")
def short(s, n=170): return re.sub(r"\s+", " ", re.sub(r"<!--.*?-->", "", s or "", flags=re.S)).strip()[:n]
def other(u): return bool(u) and u["login"] != me and u.get("type") != "Bot"
tag = re.compile(rf"@{re.escape(me)}(?![\w-])", re.I)
def section(title, rows):
    print(f"== {title}")
    print("\n".join("  " + r for r in rows) if rows else "  nessuno")

lane_of = {n: l.partition("=")[0] for l in lanes for n in l.rpartition(":")[2].split(",")}
pulls, issues = pages("pulls.json"), pages("issues.json")
ours = {str(p["number"]) for p in pulls if p["user"]["login"] == me}
said, tags = [], []
def note(n, who, when, text, body):
    row = f"{lane_of.get(n, '(nessun filone)')} #{n} {hm(when)} {who}: {text}"
    if n in lane_of or n in ours: said.append((when, row))
    elif tag.search(body or ""): tags.append((when, row))
for c in pages("comments.json") + pages("inline.json"):
    if other(c["user"]) and c["created_at"] >= since:
        n = (c.get("issue_url") or c.get("pull_request_url")).rsplit("/", 1)[1]
        where = c["path"] + " · " if c.get("path") else ""
        note(n, c["user"]["login"], c["created_at"], where + short(c["body"]), c["body"])
for f in glob.glob(os.path.join(t, "reviews_*.json")):
    n = os.path.basename(f)[8:-5]
    for r in pages(os.path.basename(f)):
        if other(r["user"]) and (r.get("submitted_at") or "") >= since:
            note(n, r["user"]["login"], r["submitted_at"], f"{r['state']} {short(r['body'])}", "")
for i in issues:
    n, title = str(i["number"]), short(i["title"], 110)
    if n not in lane_of and other(i["user"]) and i["created_at"] >= since and tag.search(i["body"] or ""):
        tags.append((i["created_at"], f"#{n} {hm(i['created_at'])} {i['user']['login']} ti cita: {title}"))
    for e in pages(f"events_{n}.json"):
        if e["event"] == "assigned" and e["created_at"] >= since and e["assignee"]["login"] == me \
                and (e.get("assigner") or {}).get("login") != me:
            tags.append((e["created_at"], f"#{n} {hm(e['created_at'])} assegnata a te: {title}"))
for p in pulls:
    if p["user"]["login"] != me and any(r["login"] == me for r in p.get("requested_reviewers") or []):
        tags.append(("9", f"#{p['number']} {p['user']['login']} chiede la tua revisione: {short(p['title'], 110)}"))

print(f"dal {hm(since)} (ora locale) · {me}")
section("commenti e revisioni di altri sui nostri filoni e PR", [r for _, r in sorted(said)])
section("tag, assegnazioni e revisioni chieste fuori dai filoni", [r for _, r in sorted(tags)])

rows = []
for l in lanes:
    name, _, rest = l.partition("=")
    ref = rest.rpartition(":")[0]
    found = [git("rev-parse", "-q", "--verify", r + "^{commit}") for r in (ref, "origin/" + ref)]
    sha = next((s for code, s in found if code == 0), None)
    if not sha:
        rows.append(f"{name} · ramo non trovato: {ref}")
        continue
    behind = git("rev-list", "--count", f"{sha}..origin/main")[1]
    code, out = git("merge-tree", "--write-tree", "--name-only", "--no-messages", sha, "origin/main")
    clash = out.splitlines()[1:]
    state = {0: "nessun conflitto", 1: f"{len(clash)} in conflitto: {', '.join(clash[:4])}"}.get(code, "unione non provata")
    rows.append(f"{name} · {behind} dietro main · {state}")
section("rami dei filoni contro main", rows)

log = [x.split("\t", 2) for x in git("log", "origin/main", f"--since={since}", "--format=%h%x09%an%x09%s")[1].splitlines()]
theirs = [f"{h} {short(s, 120)}" for h, a, s in log if a != me and not s.startswith("docs(sessions)")]
section(f"entrato in main dagli altri ({len(theirs)}, i primi 20): tocca un filone anche senza file in comune?", theirs[:20])

rows, prod = [], {}
for w in ("backend", "frontend"):
    run = ((load(f"prod_{w}.json") or {}).get("workflow_runs") or [None])[0]
    if run:
        prod[w] = run["head_sha"]
        rows.append(f"{w} {run['head_sha'][:10]} del {hm(run['updated_at'])}")
for x in git("log", "origin/main", "--since=7.days", "--format=%H%x09%an%x09%s")[1].splitlines() if len(prod) == 2 else []:
    h, a, s = x.split("\t", 2)
    if a != me or s.startswith("docs"): continue
    inside = [w for w, sha in prod.items() if git("merge-base", "--is-ancestor", h, sha)[0] == 0]
    where = {2: "in produzione", 1: f"in produzione solo {''.join(inside)}", 0: "non ancora in produzione"}[len(inside)]
    title, _, number = s.rpartition(" (#")
    rows.append(f"#{number[:-1]} {short(title, 90)} → {where}" if title else f"{h[:10]} {short(s, 90)} → {where}")
section("produzione, e i nostri lavori uniti negli ultimi 7 giorni", rows)

errors = os.path.join(t, "errors")
if os.path.exists(errors):
    failed = sorted(set(open(errors, encoding="utf-8").read().split("\n")) - {""})
    print("NON LETTO (non vuol dire «niente di nuovo»: rilancia): " + ", ".join(failed))
    sys.exit(1)
PY
