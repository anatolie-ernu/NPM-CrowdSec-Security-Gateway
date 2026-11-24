#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
db="${1:?SQLite database path}"
domain="${2:?domain}"
out="${3:?output JSON}"
python3 - "$db" "$domain" "$out" <<'PY'
import sqlite3,json,sys
from pathlib import Path
db,domain,out=sys.argv[1:]
con=sqlite3.connect(Path(db).resolve().as_uri()+"?mode=ro",uri=True)
con.row_factory=sqlite3.Row
rows=[dict(r) for r in con.execute("select * from proxy_host where is_deleted=0")]
matches=[r for r in rows if domain in json.loads(r["domain_names"])]
if len(matches)!=1: raise SystemExit("Expected exactly one proxy host")
Path(out).write_text(json.dumps(matches[0],indent=2))
PY
