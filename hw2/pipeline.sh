#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
version=${1:?Usage: ./pipeline.sh X.Y.Z}
[[ -f "$root/myapp/main.py" && "$(cat "$root/myapp/VERSION")" == "$version" ]] || { echo "Missing source for $version" >&2; exit 1; }
"$root/publish.sh" "$version"
"$root/deploy.sh"
dir=${ART_DEPLOY_DIR:-"$root/deploy"}
actual=$(cat "$dir/VERSION")
[[ "$actual" == "$version" ]] || { echo "Requested $version, deployed $actual" >&2; exit 1; }
printf 'В продуктиве версия %s\n' "$actual"
