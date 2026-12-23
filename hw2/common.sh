#!/usr/bin/env bash
set -euo pipefail
: "${ART_URL:=http://localhost:8081/artifactory}"
: "${ART_USER:=admin}"
: "${ART_REPO:=myapp-local}"
ART_URL=${ART_URL%/}
: "${APP_PATH:=myapp}"
[[ "$APP_PATH" =~ ^[a-zA-Z0-9_-]+$ ]] || exit 2
[[ "$ART_REPO" =~ ^[a-zA-Z0-9._-]+$ && "$ART_REPO" != "." && "$ART_REPO" != ".." ]] || { echo "Invalid repository" >&2; exit 2; }
# curl -n uses permissions-restricted ~/.netrc when ART_PASSWORD is unset.
art() {
  local -a auth=(-n)
  if [[ -n ${ART_PASSWORD:-} ]]; then auth=(--user "$ART_USER:$ART_PASSWORD"); fi
  curl -sS "${auth[@]}" "$@"
}
valid_version() { [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; }
versions() {
  art -f "$ART_URL/api/storage/$ART_REPO/$APP_PATH/" |
  python3 -c 'import json,re,sys; v=[x["uri"][1:] for x in json.load(sys.stdin).get("children",[]) if x.get("folder") and re.fullmatch(r"/[0-9]+\.[0-9]+\.[0-9]+",x.get("uri",""))]; print("\n".join(sorted(set(v),key=lambda s:tuple(map(int,s.split("."))))))'
}
