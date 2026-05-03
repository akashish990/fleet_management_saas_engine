#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DB_NAME="${DB_NAME:-fleet_management}"
DB_USER="${DB_USER:-postgres}"
DB_PASSWORD="${DB_PASSWORD:-Admin@1234}"
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-5432}"
PGADMIN_USER="${PGADMIN_USER:-postgres}"
FULL_DUMP_SQL="$ROOT/db/full_dump.sql"
FULL_DUMP_GZ="$ROOT/db/full_dump.sql.gz"
if [[ ! -f "$FULL_DUMP_SQL" && ! -f "$FULL_DUMP_GZ" ]]; then
  echo "ERROR: Dump file not found: $FULL_DUMP_SQL or $FULL_DUMP_GZ" >&2
  exit 1
fi
echo "Creating role/database if needed..."
psql -h "$DB_HOST" -p "$DB_PORT" -U "$PGADMIN_USER" -d postgres -v ON_ERROR_STOP=1 -c "DO \$\$ BEGIN IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '$DB_USER') THEN CREATE ROLE $DB_USER LOGIN PASSWORD '$DB_PASSWORD'; ELSE ALTER ROLE $DB_USER WITH LOGIN PASSWORD '$DB_PASSWORD'; END IF; END \$\$;"
if ! psql -h "$DB_HOST" -p "$DB_PORT" -U "$PGADMIN_USER" -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname = '$DB_NAME'" | grep -q 1; then
  createdb -h "$DB_HOST" -p "$DB_PORT" -U "$PGADMIN_USER" -O "$DB_USER" "$DB_NAME"
fi
echo "Restoring FleetIQ database..."
if [[ -f "$FULL_DUMP_SQL" ]]; then
  PGPASSWORD="$DB_PASSWORD" psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f "$FULL_DUMP_SQL"
else
  gzip -dc "$FULL_DUMP_GZ" | PGPASSWORD="$DB_PASSWORD" psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -v ON_ERROR_STOP=1
fi
echo "Done. Database restored."
