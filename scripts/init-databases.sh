#!/usr/bin/env bash
set +x
set -Eeuo pipefail
# Executed only on initial creation of PostgreSQL data directory.
# psql reads credentials from environment, not command arguments.
for service in NPM CROWDSEC GRAFANA; do
    name_key="${service}_DB_NAME"
    user_key="${service}_DB_USER"
    pass_key="${service}_DB_PASSWORD"
    export APP_DB_NAME="${!name_key}" APP_DB_USER="${!user_key}" APP_DB_PASSWORD="${!pass_key}"
    [[ "$APP_DB_NAME" =~ ^[a-z_][a-z0-9_]{0,62}$ && "$APP_DB_USER" =~ ^[a-z_][a-z0-9_]{0,62}$ ]]
    [[ "$APP_DB_USER" != "$POSTGRES_USER" && "$APP_DB_NAME" != "$POSTGRES_DB" && "$APP_DB_NAME" != template0 && "$APP_DB_NAME" != template1 ]]
    [[ -n "$APP_DB_PASSWORD" && "$APP_DB_PASSWORD" != CHANGE_ME* ]]
    psql -X -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<'SQL'
\getenv db APP_DB_NAME
\getenv role APP_DB_USER
\getenv password APP_DB_PASSWORD
CREATE ROLE :"role" LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE PASSWORD :'password';
CREATE DATABASE :"db" OWNER :"role";
REVOKE ALL ON DATABASE :"db" FROM PUBLIC;
SQL
    unset APP_DB_NAME APP_DB_USER APP_DB_PASSWORD
done
