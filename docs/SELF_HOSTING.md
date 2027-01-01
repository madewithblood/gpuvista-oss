# Self-hosting GPUVista

## Requirements
- Docker Engine + Compose v2
- ~2 GB RAM/2 vCPU recommended for core (PostgreSQL + web + scheduler)
- More RAM/CPU if you enable the optional HTML sidecar (`--profile html`)
- A reverse proxy (Caddy/Nginx/Traefik) for HTTPS if exposing beyond localhost

## First start
```bash
git clone https://github.com/madewithblood/gpuvista-oss.git
cd gpuvista-oss
cp .env.example .env
# edit .env — change all database passwords; set GPUVISTA_DEMO=1 or 0
docker compose up -d --build
curl -fsS http://127.0.0.1:8080/health/ready
```
Open `http://127.0.0.1:8080` (or set `GPUVISTA_WEB_BIND=0.0.0.0` / configure `GPUVISTA_WEB_PORT`).

First start runs PostgreSQL init once (creates `pg_trgm`, roles and grants). The `migrate` one-shot service applies schema migrations and seeds the 87-provider catalogue. With `GPUVISTA_DEMO=1`, a small synthetic demo catalogue is seeded only when `gpu_offers` is empty so the UI works before the first live fetch.

## Optional HTML/SSR providers (43 providers)
```bash
# put a random token in .env
#   BLOOD_BROWSER_TOKEN=<long-random-token>
docker compose --profile html up -d --build
```
- The sidecar service `blood-browser` listens only on the internal Compose network at `http://blood-browser:9222`.
- `gpuvista setup` enables `html_sidecar` providers only when `BLOOD_BROWSER_TOKEN` is set (the same env must reach `migrate` and `scheduler`, which the compose file does).
- Sidecar pulls `ghcr.io/context-dot-dev/blood-browser:latest` (MIT); pin `BLOOD_BROWSER_IMAGE` to a digest/tag for reproducibility.
- HTML fetching is slower (average ~6–7 s/page, max ~22 s); keep an eye on RAM/CPU.

## Optional keyed JSON providers (7 providers)
Set the relevant env vars in `.env` (`CUDO_API_KEY`, `E2E` + `E2E_AUTH`, `HYPERBOLIC_API_KEY`, `HYPERSTACK_API_KEY`, `NOVITA_API_KEY`, `RUNPOD_API_KEY`, `SALAD_API_KEY` + `SALAD_ORG`) and run `docker compose up -d`. `setup` enables only providers whose required env vars are non-empty; unset providers stay disabled and do not generate fetch-error noise.

## Upgrades
```bash
git pull
docker compose pull        # if using a prebuilt GPUVISTA_IMAGE
docker compose up -d --build
```
`migrate` runs `setup` (pending migrations + idempotent catalogue/seed refresh) before web/scheduler restart. Release images should be pinned by tag/digest.

## Reverse proxy / HTTPS
Expose only the web port to your proxy; never publish PostgreSQL or the blood-browser sidecar publicly. Example Nginx:
```nginx
location / {
  proxy_pass http://127.0.0.1:8080;
  proxy_set_header Host $host;
  proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
  proxy_set_header X-Forwarded-Proto $scheme;
}
```
Set firewall rules so `POSTGRES` and sidecar ports are not reachable externally. Schedule backups of the `pgdata` volume or use the backup script in `scripts/`.

## Backups
```bash
# creates backups/gpuvista-<UTC timestamp>.dump (custom format)
./scripts/backup-db.sh
# restore into the running postgres container (drops/recreates objects in the database)
./scripts/restore-db.sh backups/gpuvista-YYYYMMDDTHHMMSSZ.dump
```
For production, also keep off-host encrypted copies.

## Reset / clean start
```bash
docker compose down -v   # WARNING: removes pgdata and all history
```

## Troubleshooting
- `port is already allocated`: change `GPUVISTA_WEB_PORT` in `.env`.
- Migration fails: inspect `docker compose logs migrate`; ensure the `pgdata` volume was initialised with the matching passwords (role passwords are only created on first init).
- Empty UI: check `GPUVISTA_DEMO=1` or run `docker compose exec scheduler /app/gpuvista fetch-all` (core keyless providers work without keys). For HTML providers check `docker compose --profile html logs blood-browser` and that `BLOOD_BROWSER_TOKEN` matches in scheduler and sidecar.
- Keyed provider still shows disabled: verify both `api_env` and `extra_env` (if any) are set in `.env`, then restart (`migrate` re-runs setup).
