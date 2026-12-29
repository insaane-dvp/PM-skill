#!/usr/bin/env bash
# Census of the worktrees that hold work: branch -> PR -> CI -> receipt on head. Minutes: for the weekly cleanup.
# Who is open right now: scripts/pannelli.sh.
# Usage: censimento.sh [repo_root] [gh_repo]
# Read-only. Times are printed in local time AND UTC (never read a UTC stamp as local).
set -uo pipefail
ROOT="${1:-$(git rev-parse --show-toplevel 2>/dev/null)}"
REPO="${2:-quotan-ai/preventivi-ai}"
echo "now: $(date +%H:%M) local · $(date -u +%H:%MZ) UTC"
echo "== worktrees with work (branch | ahead | unpushed | behind main | PR | CI | receipt on head)"
git -C "$ROOT" fetch -q origin 2>/dev/null
git -C "$ROOT" worktree list | awk '{print $1}' | while read -r p; do
  b=$(git -C "$p" rev-parse --abbrev-ref HEAD 2>/dev/null) || continue
  [ "$b" = main ] && continue
  base=$(git -C "$p" merge-base origin/main HEAD 2>/dev/null) || continue
  ahead=$(git -C "$p" rev-list --count "$base"..HEAD); [ "$ahead" = 0 ] && continue
  up=$(git -C "$p" rev-list --count "origin/$b"..HEAD 2>/dev/null || echo not-pushed)
  behind=$(git -C "$p" rev-list --count HEAD..origin/main)
  pr=$(gh pr list -R "$REPO" --head "$b" --state open --json number,isDraft,headRefOid,statusCheckRollup,comments -q '.[0] | (.headRefOid) as $h | "#\(.number) draft=\(.isDraft) ci=\([.statusCheckRollup[]|(.conclusion // "PENDING")]|group_by(.)|map("\(.[0])=\(length)")|join(",")) receipt=\([.comments[]|select(.body|test("real-test v1 sha="+$h))|(.body|capture("verdict=(?<v>[A-Z-]+)").v)]|join(",") // "none")"' 2>/dev/null)
  echo "$(basename "$p") | $b | +$ahead | unpushed=$up | behind=$behind | ${pr:-no open PR}"
done
