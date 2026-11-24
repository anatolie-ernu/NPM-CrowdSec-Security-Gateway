#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
command -v trivy >/dev/null
mkdir -p reports
trivy fs --scanners vuln,misconfig,secret --format json -o reports/filesystem.json .
while read -r image; do trivy image --severity HIGH,CRITICAL --exit-code 1 "$image"; done < <(docker compose config --images)
