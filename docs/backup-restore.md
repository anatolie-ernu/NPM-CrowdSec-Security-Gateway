# Backup și restaurare
sudo bash scripts/backup.sh oprește temporar serviciile; planificați fereastră. Copiați arhiva și checksum în storage extern criptat. sudo bash scripts/restore.sh ARHIVA RESTORE numai după test pe VM izolată. Backupul include state și config, nu volumele Grafana/Prometheus din această versiune. Nu utilizați ca backup complet Production până la extindere.
