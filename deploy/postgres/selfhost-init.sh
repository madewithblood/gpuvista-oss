#!/bin/sh
# First-start PostgreSQL initialisation for the self-host compose stack.
# Runs only when the pgdata volume is empty. Creates the least-privilege roles,
# pg_trgm extension and grants used by the GPUVista services.
set -eu
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  -v migrator_password="$GPUVISTA_MIGRATOR_PASSWORD" \
  -v web_password="$GPUVISTA_WEB_PASSWORD" \
  -v scheduler_password="$GPUVISTA_SCHEDULER_PASSWORD" \
  -v backup_password="$GPUVISTA_BACKUP_PASSWORD" \
  -f /docker-entrypoint-initdb.d/roles.sql
