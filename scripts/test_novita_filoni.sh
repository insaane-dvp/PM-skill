#!/usr/bin/env bash
# Test of novita_filoni.sh with a fake gh and a throwaway git repo. Run: bash scripts/test_novita_filoni.sh → «ok» or
# the failing cases.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
fail=0
bad() { echo "FAIL $*"; fail=1; }

# --- git: main with one released commit of ours, one not released, and one of a colleague that collides with a lane
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_EMAIL=x@x GIT_COMMITTER_EMAIL=x@x GIT_COMMITTER_NAME=x
g() { git -C "$T/r" "$@" >/dev/null 2>&1; }
ci() { printf '%s\n' "$2" > "$T/r/$1"; g add -A; GIT_AUTHOR_NAME="$3" git -C "$T/r" commit -qm "$4"; }
git init -q --bare "$T/o.git"; git init -q -b main "$T/r"; g remote add origin "$T/o.git"
ci a.py 1 me "feat: ours released (#10)"; PROD="$(git -C "$T/r" rev-parse HEAD)"
g checkout -b lane-red; ci a.py 2 me "lane work"
g checkout main; g checkout -b lane-ok; ci b.py 1 me "other lane work"
g checkout main; ci c.py 1 me "feat: ours waiting (#11)"; ci a.py 3 colleague "fix: the colleague's (#12)"
g push origin main

# --- gh: one file per endpoint, already in the «--slurp» shape
mkdir "$T/bin" "$T/f"
cat > "$T/bin/gh" <<'F'
#!/usr/bin/env bash
p="${*: -1}"; p="${p%%\?*}"; f="$FAKE_GH/$(echo "${p#repos/o/r/}" | tr '/' '_').json"
[ -f "$f" ] && cat "$f" || { echo "HTTP 502" >&2; exit 1; }
F
chmod +x "$T/bin/gh"
u() { printf '"user":{"login":"%s","type":"%s"}' "$1" "${2:-User}"; }
c() { printf '{"issue_url":"https://x/issues/%s",%s,"created_at":"%s","body":"%s"}' "$1" "$2" "$3" "$4"; }
NEW=2026-01-02T10:00:00Z; OLD=2025-12-01T10:00:00Z
echo "[[$(c 5 "$(u colleague)" $NEW 'three things to add'),$(c 5 "$(u me)" $NEW 'my own receipt'),$(c 5 "$(u robot Bot)" $NEW 'bot noise'),\
$(c 40 "$(u colleague)" $NEW 'ask @me about this'),$(c 41 "$(u colleague)" $NEW 'nothing to do with us'),$(c 41 "$(u colleague)" $NEW 'ping @me-too, another login'),\
$(c 5 "$(u colleague)" $OLD 'an old comment edited today')],[$(c 20 "$(u colleague)" $NEW 'second page, on a PR nobody listed')]]" > "$T/f/issues_comments.json"
echo "[[{\"pull_request_url\":\"https://x/pulls/20\",$(u colleague),\"created_at\":\"$NEW\",\"path\":\"a.py\",\"body\":\"inline remark\"}]]" > "$T/f/pulls_comments.json"
i() { printf '{"number":%s,"title":"%s",%s,"created_at":"%s","body":"%s","assignees":[%s]}' "$1" "$2" "$3" "$4" "$5" "${6:-}"; }
echo "[[$(i 50 'new issue for us' "$(u colleague)" $NEW 'cc @me'),$(i 51 'old issue touched today' "$(u colleague)" $OLD 'cc @me'),\
$(i 52 'handed to us' "$(u colleague)" $OLD 'x' '{"login":"me"}'),$(i 53 'ours for a month' "$(u colleague)" $OLD 'x' '{"login":"me"}')]]" > "$T/f/issues.json"
echo "[[{\"event\":\"assigned\",\"created_at\":\"$NEW\",\"assignee\":{\"login\":\"me\"},\"assigner\":{\"login\":\"colleague\"}}]]" > "$T/f/issues_52_events.json"
echo "[[{\"event\":\"assigned\",\"created_at\":\"$OLD\",\"assignee\":{\"login\":\"me\"},\"assigner\":{\"login\":\"colleague\"}}]]" > "$T/f/issues_53_events.json"
echo "[[{\"number\":20,\"title\":\"our PR\",$(u me),\"requested_reviewers\":[]},{\"number\":30,\"title\":\"wants our eyes\",$(u colleague),\"requested_reviewers\":[{\"login\":\"me\"}]}]]" > "$T/f/pulls.json"
echo "[[{$(u colleague),\"state\":\"CHANGES_REQUESTED\",\"submitted_at\":\"$NEW\",\"body\":\"fix the total\"}]]" > "$T/f/pulls_20_reviews.json"
for w in backend frontend; do
  echo "{\"workflow_runs\":[{\"head_sha\":\"$PROD\",\"updated_at\":\"$NEW\",\"conclusion\":\"success\"}]}" > "$T/f/actions_workflows_deploy-$w-prod.yml_runs.json"
done

run() { (cd "$T/r" && PATH="$T/bin:$PATH" FAKE_GH="$T/f" NOVITA_REPO=o/r NOVITA_LOGIN=me TZ=UTC bash "$HERE/novita_filoni.sh" "$@" 2>&1); }
out="$(run 2026-01-01T00:00:00Z red=lane-red:5 ok=lane-ok:6)"; rc=$?
has() { echo "$out" | grep -Eq -- "$1" || bad "$2"; }
no() { echo "$out" | grep -Eq -- "$1" && bad "$2"; }
[ $rc -eq 0 ] || bad "everything was read, so exit 0: rc=$rc"
has 'red #5 .*colleague.*three things' "a colleague's comment on a lane's issue is shown with the lane"
no 'my own receipt|bot noise|edited today' "our own comments, the bots' and the old ones are left out"
has '#20 .*colleague.*second page' "a comment on an open PR of ours that no lane lists is shown"
has '#20 .*inline remark' "a remark on a line of the diff is shown"
has '#20 .*CHANGES_REQUESTED' "a review is shown with its verdict"
has '#40 .*ask @me' "a tag in a comment outside the lanes is shown"
has '#50 .*new issue for us' "a tag in a new issue is shown"
has '#52 .*handed to us' "an issue a colleague assigned to us is shown"
has '#30 .*wants our eyes' "a review asked of us is shown"
no '#41 |#51 |#53 ' "talk that does not name us, an old tag and an old assignment are left out"
has 'red .*2 .*a\.py' "a lane that collides with main names the file and how far behind it is"
has 'ok .*nessun conflitto' "a lane that merges clean says so"
has '#10.*in produzione' "a commit of ours already released is said"
has '#11.*non ancora' "a commit of ours not released yet is said"
has "#12" "what the others put on main is listed"

rm "$T/f/issues_comments.json"
out="$(run 2026-01-01T00:00:00Z red=lane-red:5)"; rc=$?
[ $rc -eq 1 ] && echo "$out" | grep -q 'NON LETTO.*issues/comments' || bad "a read that failed is said and exits 1, never «nothing new»: rc=$rc"
out="$(run yesterday red=lane-red:5)"; [ $? -eq 2 ] || bad "a date that is not ISO UTC is refused"
out="$(run 2026-01-01T00:00:00Z gone=no-such-ref:5)"; echo "$out" | grep -q 'gone .*ramo non trovato' || bad "a branch that is gone is said"
[ $fail -eq 0 ] && echo ok
exit $fail
