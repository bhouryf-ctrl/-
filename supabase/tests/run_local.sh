#!/usr/bin/env bash
# Applique les migrations sur un Postgres 16 jetable et joue rls_test.sql.
set -euo pipefail
cd "$(dirname "$0")/.."
B=${PG_BIN:-/usr/lib/postgresql/16/bin}
D=$(mktemp -d /var/tmp/alq-pg.XXXX); chmod 755 "$D"
RUN() { if [ "$(id -u)" = 0 ]; then chown postgres "$D"; su postgres -c "$*"; else bash -c "$*"; fi; }
RUN "$B/initdb -D $D/data -A trust >/dev/null && $B/pg_ctl -D $D/data -o '-p 5499 -k $D' -l $D/log start >/dev/null"
trap 'RUN "$B/pg_ctl -D $D/data stop -m fast >/dev/null"; rm -rf "$D"' EXIT
sleep 1
P="psql -h $D -p 5499 -U postgres -d postgres -q"
$P -v ON_ERROR_STOP=1 -f tests/local_stub.sql
for f in migrations/*.sql; do $P -v ON_ERROR_STOP=1 -f "$f" 2>&1 | grep -v -E 'wal_level|HINT' || true; done
$P -f tests/rls_test.sql 2>&1 | sed -E 's/^psql:[^ ]+ //'
