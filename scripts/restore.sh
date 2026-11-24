#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
archive=$(realpath "${1:?backup archive}")
[[ "${2:-}" == RESTORE ]] || exit 1
sha256sum -c "$archive.sha256"
bash scripts/backup.sh
docker compose down
mv state "state-before-restore-$(date +%s)"
tar -xzf "$archive"
docker compose up -d
bash scripts/healthcheck.sh
