#!/usr/bin/env bash
set -euo pipefail
curl -fsS -u "${ART_USER:-admin}:${ART_PASSWORD:?}" "http://127.0.0.1:8082/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz" |
python3 -c 'import json,sys; print(json.load(sys.stdin)["checksums"]["sha256"])'
