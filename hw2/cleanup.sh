#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
source "$root/common.sh"
mode=${1:---dry-run}
[[ "$mode" == --dry-run || "$mode" == --apply ]] || exit 2
if [[ "$mode" == --apply && "$ART_URL" != http://localhost:* && "$ART_URL" != http://127.0.0.1:* ]]; then
  echo 'Deletion is restricted to the local lab' >&2; exit 2
fi
raw=$(versions)
v=()
while IFS= read -r entry; do if [[ -n "$entry" ]]; then v+=("$entry"); fi; done <<< "$raw"
if (( ${#v[@]} <= 2 )); then echo 'Nothing to delete'; exit 0; fi
for ((i=0;i<${#v[@]}-2;i++)); do
  printf 'Retention candidate: %s\n' "${v[i]}"
  if [[ "$mode" == --apply ]]; then
    art -f -X DELETE -o /dev/null "$ART_URL/$ART_REPO/$APP_PATH/${v[i]}/"
  fi
done
