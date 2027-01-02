#!/usr/bin/env bash
# Prints one line for each address that fails three tries. ADDRESSES and PAUSE can be changed for a test.
set -uo pipefail
cd "$(dirname "$0")"
trim() { sed 's/^ *//; s/ *$//'; }
while IFS='|' read -r name url; do
  name="$(trim <<<"$name")"; url="$(trim <<<"${url:-}")"
  [[ -z "$url" || "$name" == \#* ]] && continue
  for try in 1 2 3; do
    status="$(curl -sSL -o /dev/null -m 20 -w '%{http_code}' "$url" 2>/dev/null)"
    [[ "$status" == 200 ]] && continue 2
    [[ "$try" == 3 ]] || sleep "${PAUSE:-60}"
  done
  if [[ "$status" == 000 ]]; then echo "- $name: $url gave no answer"; else echo "- $name: $url answered $status"; fi
done < "${ADDRESSES:-addresses.txt}"
