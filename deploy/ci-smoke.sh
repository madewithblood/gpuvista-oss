#!/bin/sh
# Docker image smoke test for GPUVista (no Compose needed).
# Usage: sh deploy/ci-smoke.sh [image]
set -eu
IMAGE="${1:-gpuvista:ci}"
NET="gpuvista-ci-net"
PG="gpuvista-ci-pg"
WEB="gpuvista-ci-web"
PORT="${GPUVISTA_SMOKE_PORT:-18080}"
ADMIN_PW="ci_admin_pw"
cleanup() {
  docker rm -f "$WEB" >/dev/null 2>&1 || true
  docker rm -f "$PG" >/dev/null 2>&1 || true
  docker network rm "$NET" >/dev/null 2>&1 || true
}
trap cleanup EXIT
docker network inspect "$NET" >/dev/null 2>&1 || docker network create "$NET" >/dev/null
docker rm -f "$WEB" >/dev/null 2>&1 || true
docker rm -f "$PG" >/dev/null 2>&1 || true
docker run -d --name "$PG" --network "$NET" \
  -e POSTGRES_USER=gpuvista_migrator -e POSTGRES_PASSWORD="$ADMIN_PW" -e POSTGRES_DB=gpuvista \
  postgres:16-alpine >/dev/null
i=0
while [ "$i" -lt 40 ]; do
  if docker exec "$PG" psql -U gpuvista_migrator -d gpuvista -Atc 'SELECT 1' >/dev/null 2>&1; then break; fi
  i=$((i + 1)); sleep 1
done
docker exec -i "$PG" psql -U gpuvista_migrator -d gpuvista -v ON_ERROR_STOP=1 \
  -c 'CREATE EXTENSION IF NOT EXISTS pg_trgm SCHEMA public;' >/dev/null
DB_URL="postgres://gpuvista_migrator:${ADMIN_PW}@${PG}:5432/gpuvista"

echo "1) setup + demo seed"
docker run --rm --network "$NET" --user 10001:10001 --read-only \
  --tmpfs /tmp:rw,noexec,nosuid,size=64m \
  -e HOME=/tmp -e TMPDIR=/tmp -e GPUVISTA_DEMO=1 -e "GPUVISTA_DATABASE_URL=$DB_URL" \
  "$IMAGE" /app/gpuvista setup | tee /tmp/ci-setup.out
grep -q 'providers=87' /tmp/ci-setup.out
grep -q 'demo offers seeded:' /tmp/ci-setup.out

echo "2) start web"
docker run -d --name "$WEB" --network "$NET" --user 10001:10001 --read-only \
  --tmpfs /tmp:rw,noexec,nosuid,size=64m \
  -e HOME=/tmp -e TMPDIR=/tmp -e "GPUVISTA_DATABASE_URL=$DB_URL" \
  -p "127.0.0.1:${PORT}:8080" "$IMAGE" >/dev/null
i=0
while [ "$i" -lt 30 ]; do
  if curl -fsS "http://127.0.0.1:${PORT}/health/ready" >/dev/null 2>&1; then break; fi
  i=$((i + 1)); sleep 1
done
curl -fsS "http://127.0.0.1:${PORT}/health/ready" | grep -q '"schema_version":4'
curl -fsS "http://127.0.0.1:${PORT}/v1/health" | grep -q '"providers":87'
OFFERS=$(curl -fsS "http://127.0.0.1:${PORT}/v1/offers?limit=5" | python3 -c 'import json,sys; print(len(json.load(sys.stdin)))')
[ "$OFFERS" -ge 1 ]
HTTP_CODE=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${PORT}/")
[ "$HTTP_CODE" = "200" ]
curl -fsS -D /tmp/ci-root.hdr "http://127.0.0.1:${PORT}/" -o /tmp/ci-root.html
grep -qi '^x-content-type-options: nosniff' /tmp/ci-root.hdr
grep -qi '^x-request-id: gv-' /tmp/ci-root.hdr
grep -q 'GPUVista' /tmp/ci-root.html
curl -fsS "http://127.0.0.1:${PORT}/providers" | grep -q '87 GPU clouds'
NOT_FOUND=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${PORT}/not-a-page")
[ "$NOT_FOUND" = "404" ]
echo "ci-smoke: ok"
