#!/usr/bin/env bash
# One open issue per outage: opening it emails the owner, closing it says it's over.
set -euo pipefail
down="$(cat)"
open="$(gh issue list --label outage --state open --limit 1 --json number --jq '.[0].number // empty')"
if [[ -n "$down" && -z "$open" ]]; then
  first="$(head -1 <<<"$down" | sed 's/^- //; s/: https.*//')"
  count="$(wc -l <<<"$down")"
  title="$first is down"; (( count == 1 )) || title="$title, and $((count - 1)) more"
  gh label create outage --color D73A4A --force >/dev/null
  gh issue create --title "$title" --label outage --assignee "$OWNER" --body "@$OWNER, checked from GitHub three times, a minute apart:

$down

This closes by itself when everything answers again."
elif [[ -z "$down" && -n "$open" ]]; then
  gh issue close "$open" --comment "@$OWNER, everything answers again."
fi
