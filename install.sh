#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"
[[ $EUID == 0 ]] || { echo 'Run as root'; exit 1; }
. /etc/os-release
[[ "$ID" == debian && "$VERSION_ID" == 13 ]] || exit 1
[[ -f .env ]] || { echo 'Copy .env.example to .env and configure verified image digests'; exit 1; }
apt-get update
apt-get install -y ca-certificates curl git jq nftables auditd apparmor chrony sqlite3
if ! command -v docker >/dev/null; then
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
  chmod a+r /etc/apt/keyrings/docker.asc
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian trixie stable" > /etc/apt/sources.list.d/docker.list
  apt-get update
  apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi
docker compose config --quiet
while IFS= read -r image; do
  [[ "$image" =~ @sha256:[a-f0-9]{64}$ ]] || { echo "Unpinned image: $image"; exit 1; }
done < <(docker compose config --images)
mkdir -p state/npm/{data,letsencrypt} state/crowdsec/{config,data} backups
chmod 700 state backups
docker compose pull
docker compose up -d
bash scripts/healthcheck.sh
echo 'BASE STACK ONLY: WAF enforcement and firewall integration require validation before exposure.'
