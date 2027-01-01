#!/bin/sh
# GPUVista container entrypoint.
# Stateless single-role containers: no migrations/seeding here.
# - migrate one-shot service runs `/app/gpuvista setup` with migrator DSN
# - web runs default `serve` with web-role DSN
# - scheduler runs explicit `["/app/gpuvista","scheduler"]` with scheduler-role DSN
set -eu
if [ "$#" -gt 0 ]; then
    exec "$@"
fi
exec /app/gpuvista serve "${GPUVISTA_PORT:-8080}"
