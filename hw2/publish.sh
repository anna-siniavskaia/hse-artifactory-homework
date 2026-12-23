#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
source "$root/common.sh"
version=${1:?Usage: ./publish.sh X.Y.Z}
valid_version "$version" || { echo "Expected X.Y.Z" >&2; exit 2; }
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cp "$root/myapp/main.py" "$tmp/main.py"
printf '%s\n' "$version" > "$tmp/VERSION"
file=myapp-$version.tar.gz
tar -czf "$tmp/$file" -C "$tmp" main.py VERSION
code=$(art -o "$tmp/reply.json" -w '%{http_code}' -T "$tmp/$file" "$ART_URL/$ART_REPO/$APP_PATH/$version/$file")
if [[ "$code" != 201 ]]; then
  printf 'Upload failed (HTTP %s)\n' "$code" >&2
  cat "$tmp/reply.json" >&2
  exit 1
fi
printf "Published %s/$APP_PATH/%s/%s (HTTP %s)\n" "$ART_REPO" "$version" "$file" "$code"
cat "$tmp/reply.json"
