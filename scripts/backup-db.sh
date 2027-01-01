#!/bin/sh
# Logical custom-format backup of the self-host PostgreSQL container.
# Usage: ./scripts/backup-db.sh [output-dir]
set -eu
cd "$(dirname "$0")/.."
OUT_DIR=${1:-backups}
mkdir -p "$OUT_DIR"
STAMP=$(date -u +%Y%m%dT%H%M%SZ)
FILE="$OUT_DIR/gpuvista-$STAMP.dump"
docker compose exec -T postgres sh -c 'PGPASSWORD=$GPUVISTA_MIGRATOR_PASSWORD pg_dump -U gpuvista_migrator -d gpuvista -Fc --exclude-extension=pg_trgm' > "$FILE"
echo "$FILE"
