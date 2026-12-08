#!/usr/bin/env bash
set +x
set -Eeuo pipefail
# Initial deployment only; not a live credential rotation tool.
# Anatolie Ernu | https://www.ernu.eu
umask 077
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${1:-${SCRIPT_DIR}/.env}"
keys=(POSTGRES_ADMIN_PASSWORD NPM_DB_PASSWORD NPM_ADMIN_PASSWORD CROWDSEC_DB_PASSWORD GRAFANA_DB_PASSWORD GRAFANA_ADMIN_PASSWORD BACKUP_ENCRYPTION_PASSWORD)
[[ $EUID == 0 ]] || { echo '[ERROR] Run as root.' >&2; exit 1; }
for cmd in openssl awk mktemp cp mv chmod chown flock date; do
    command -v "$cmd" >/dev/null || { echo "[ERROR] Missing command: $cmd" >&2; exit 1; }
done
[[ -f "$ENV_FILE" && ! -L "$ENV_FILE" ]] || { echo '[ERROR] Invalid .env file.' >&2; exit 1; }
[[ "$(basename -- "$ENV_FILE")" == .env ]] || { echo '[ERROR] Expected an operational .env file.' >&2; exit 1; }
echo '[WARNING] Initial deployment only. Existing passwords will be replaced.'
echo '[WARNING] This does not rotate credentials in databases or running applications.'
read -r -p 'Continue? [y/N]: ' answer
[[ "$answer" =~ ^[yY]$ ]] || { echo '[CANCELLED]'; exit 0; }
exec 9>"${ENV_FILE}.lock"
flock -n 9 || { echo '[ERROR] Another generator is running.' >&2; exit 1; }
chmod 600 "$ENV_FILE"
backup="${ENV_FILE}.backup-$(date +%Y%m%d-%H%M%S)-$$"
cp -- "$ENV_FILE" "$backup"
chmod 600 "$backup"
chown root:root "$backup"
tmp="$(mktemp "${ENV_FILE}.tmp.XXXXXXXX")"
next=''
trap 'rm -f -- "$tmp" "${next:-}"' EXIT
cp -- "$ENV_FILE" "$tmp"
for key in "${keys[@]}"; do
    password="$(openssl rand -hex 32)"
    [[ "$password" =~ ^[a-f0-9]{64}$ ]] || { echo '[ERROR] Password generation failed.' >&2; exit 1; }
    next="$(mktemp "${ENV_FILE}.tmp.XXXXXXXX")"
    # Pass the secret through stdin, not process arguments or environment.
    printf '%s\n' "$password" | awk -v key="$key" '
        BEGIN { if ((getline pass < "/dev/stdin") != 1) exit 1 }
        $0 ~ "^[[:space:]]*(export[[:space:]]+)?" key "[[:space:]]*=" {
            if (!found) { print key "=" pass; found=1 }
            next
        }
        { print }
        END { if (!found) print key "=" pass }
    ' "$tmp" > "$next"
    mv -- "$next" "$tmp"
    next=''
    unset password
    printf '[OK] %s\n' "$key"
done
chmod 600 "$tmp"
chown root:root "$tmp"
mv -- "$tmp" "$ENV_FILE"
printf '[OK] Updated %s passwords (64 hex characters each).\n' "${#keys[@]}"
printf 'Backup: %s\n' "$backup"
echo 'Keep .env and backups private. Register bouncer keys separately with cscli.'
