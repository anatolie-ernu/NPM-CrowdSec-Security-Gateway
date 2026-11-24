#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
docker compose ps
docker compose exec -T npm nginx -t
docker compose exec -T crowdsec cscli metrics
docker compose exec -T crowdsec cscli bouncers list
echo 'Inspect acquisition counters and test enforcement separately.'
