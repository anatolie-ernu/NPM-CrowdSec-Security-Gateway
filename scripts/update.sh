#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
[[ "${1:-}" == APPROVE ]] || { echo 'Review pinned digests and use APPROVE'; exit 1; }
bash scripts/backup.sh
docker compose config --images | while read -r image; do [[ "$image" =~ @sha256:[a-f0-9]{64}$ ]] || exit 1; done
docker compose pull
docker compose up -d
bash scripts/healthcheck.sh
