#!/usr/bin/env bash
# Who holds staging right now, and is GitHub itself healthy? Read-only.
# Usage: stato_staging.sh [gh_repo]
set -uo pipefail
REPO="${1:-quotan-ai/preventivi-ai}"
echo "now: $(date +%H:%M) local · $(date -u +%H:%MZ) UTC   (gh prints UTC: add the offset before telling anyone a time)"
h=$(curl -s --max-time 10 https://api-staging.quotan.it/health)
sha=$(echo "$h" | grep -o '"commit":"[0-9a-f]*' | cut -d'"' -f4)
echo "staging serves: ${sha:-UNREACHABLE (502 during a deploy is normal for ~1 min)}"
main=$(git ls-remote "https://github.com/$REPO" refs/heads/main 2>/dev/null | cut -c1-40)
[ -n "$sha" ] && [ "${main:0:${#sha}}" = "$sha" ] && echo "  = origin/main (staging is FREE)"
echo "== last staging deploys (who triggered them: a name that is not a panel = someone outside the queue)"
for id in $(gh run list -R "$REPO" --workflow deploy-backend-staging.yml --limit 4 --json databaseId -q '.[].databaseId'); do
  gh api "repos/$REPO/actions/runs/$id" -q '"\(.created_at[11:16])Z \(.status) \(.conclusion // "-") by \(.triggering_actor.login) sha=\(.head_sha[0:9])"'
done
echo "== GitHub Actions status (check this FIRST when runs fail with no .github change)"
curl -s --max-time 10 https://www.githubstatus.com/api/v2/components.json \
  | python3 -c "import json,sys; [print(' ',c['name'],'-',c['status']) for c in json.load(sys.stdin)['components'] if c['name'] in ('Actions','API Requests','Git Operations')]" 2>/dev/null
