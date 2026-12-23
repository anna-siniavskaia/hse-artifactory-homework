#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
source "$root/common.sh"
version=$(versions | tail -n 1)
valid_version "$version" || { echo 'No release found' >&2; exit 1; }
file=myapp-$version.tar.gz
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
art -f -o "$tmp/$file" "$ART_URL/$ART_REPO/$APP_PATH/$version/$file"
expected=$(art -f "$ART_URL/api/storage/$ART_REPO/$APP_PATH/$version/$file" | python3 -c 'import json,sys; print(json.load(sys.stdin)["checksums"]["sha256"])')
dir=${ART_DEPLOY_DIR:-"$root/deploy"}
python3 - "$tmp/$file" "$expected" "$version" "$dir" <<'PY'
import hashlib, pathlib, sys, tarfile
file, want, version, out = sys.argv[1:]
if hashlib.sha256(pathlib.Path(file).read_bytes()).hexdigest() != want:
    sys.exit('SHA256 mismatch')
with tarfile.open(file) as t:
    members = t.getmembers()
    if sorted(m.name for m in members) != ['VERSION','main.py'] or not all(m.isfile() for m in members):
        sys.exit('Unexpected archive contents')
    version_file = t.extractfile('VERSION').read()
    app = t.extractfile('main.py').read()
if version_file.decode().strip() != version:
    sys.exit('VERSION mismatch')
path = pathlib.Path(out)
path.mkdir(parents=True, exist_ok=True)
for name, data in [('main.py',app),('VERSION',version_file)]:
    temp=path / ('.' + name + '.incoming')
    temp.write_bytes(data)
    temp.replace(path / name)
PY
printf 'Deployed %s (sha256 verified)\n' "$version"
