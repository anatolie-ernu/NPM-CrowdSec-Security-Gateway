#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
umask 077
mkdir -p backups
dest="backups/gateway-$(date -u +%Y%m%dT%H%M%SZ).tar.gz"
docker compose stop
trap 'docker compose start' EXIT
tar -czf "$dest" state config .env docker-compose.yml
gzip -t "$dest"
sha256sum "$dest" > "$dest.sha256"
echo "$dest"
