#!/bin/sh
# Restore a custom-format dump into the self-host PostgreSQL container.
# Usage: ./scripts/restore-db.sh backups/gpuvista-YYYYMMDDTHHMMSSZ.dump
set -eu
cd "$(dirname "$0")/.."
if [ "$#" -lt 1 ] || [ ! -f "$1" ]; then
  echo "usage: $0 <dump-file>" >&2
  exit 2
fi
DUMP="$1"
echo "Stopping web and scheduler during restore..."
docker compose stop web scheduler || true
docker compose exec -T postgres sh -c 'PGPASSWORD=$GPUVISTA_MIGRATOR_PASSWORD pg_restore --clean --if-exists --no-owner -U gpuvista_migrator -d gpuvista' < "$DUMP"
echo "Starting web and scheduler..."
docker compose start web scheduler
echo "Restore complete. Check: curl -fsS http://127.0.0.1:${GPUVISTA_WEB_PORT:-8080}/health/ready"
