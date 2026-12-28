#!/usr/bin/env bash
# Emails the owner once when something goes down and once when it's all back.
# The open issue is the memory between runs. It opens only after its email has gone, so a failed email is tried again next time.
set -euo pipefail
down="$(cat)"
open="$(gh issue list --label outage --state open --limit 1 --json number --jq '.[0].number // empty')"

# By SMTP, not Resend's web address: that sits behind Cloudflare, which may be what's down.
mail() {
  local message; message="$(mktemp)"
  { printf 'From: Lamplighter <lamplighter@wwarby.com>\nTo: %s\nSubject: %s\nDate: %s\nMessage-ID: <%s.%s@wwarby.com>\nMIME-Version: 1.0\nContent-Type: text/plain; charset=utf-8\n\n%s\n' \
      "$TO_EMAIL" "$1" "$(date -uR)" "${GITHUB_RUN_ID:-0}" "$RANDOM" "$2"; } | sed 's/$/\r/' > "$message"
  curl -sS --fail -m 60 --retry 3 --retry-all-errors --url smtps://smtp.resend.com:465 --user "resend:$RESEND_API_KEY" \
    --mail-from lamplighter@wwarby.com --mail-rcpt "$TO_EMAIL" --upload-file "$message"
}

if [[ -n "$down" && -z "$open" ]]; then
  first="$(head -1 <<<"$down" | sed 's/^- //; s/: https.*//')"
  count="$(wc -l <<<"$down")"
  title="$first is down"; (( count == 1 )) || title="$title, and $((count - 1)) more"
  body="Checked from GitHub three times, a minute apart:

$down

You'll get one more email when everything answers again."
  mail "$title" "$body"
  gh label create outage --color D73A4A --force >/dev/null
  gh issue create --title "$title" --label outage --body "$down"
elif [[ -z "$down" && -n "$open" ]]; then
  mail "Everything is back" "Every address watched from GitHub answers again."
  gh issue close "$open" --comment "Everything answers again."
fi
