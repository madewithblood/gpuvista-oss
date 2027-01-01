# Configuration

Copy `.env.example` to `.env` and change all secrets. Never commit `.env`.

## Environment variables

| Variable | Default | Purpose |
|---|---|---|
| `GPUVISTA_IMAGE` | `gpuvista-oss:local` | Container image tag/digest for self-host compose |
| `GPUVISTA_WEB_BIND` | `127.0.0.1` | Host bind address for the web port |
| `GPUVISTA_WEB_PORT` | `8080` | Host port mapped to container web port 8080 |
| `POSTGRES_PASSWORD` | required | Admin password for PostgreSQL first init only |
| `GPUVISTA_MIGRATOR_PASSWORD` | required | Password for `gpuvista_migrator` role (DDL/setup) |
| `GPUVISTA_WEB_PASSWORD` | required | Password for `gpuvista_web` role (SELECT-only) |
| `GPUVISTA_SCHEDULER_PASSWORD` | required | Password for `gpuvista_scheduler` role (DML) |
| `GPUVISTA_BACKUP_PASSWORD` | required | Password for `gpuvista_backup` role (read-only) |
| `GPUVISTA_DEMO` | `0` in compose | `1` seeds a small demo catalogue if the DB has no offers |
| `BLOOD_BROWSER_TOKEN` | empty | Enables 43 HTML providers when non-empty; also sidecar bearer token |
| `BLOOD_BROWSER_URL` | `http://blood-browser:9222` | Scheduler → sidecar URL |
| `BLOOD_BROWSER_IMAGE` | `ghcr.io/context-dot-dev/blood-browser:latest` | Sidecar image (pin a digest/tag) |
| `CUDO_API_KEY`, `E2E`, `E2E_AUTH`, `HYPERBOLIC_API_KEY`, `HYPERSTACK_API_KEY`, `NOVITA_API_KEY`, `RUNPOD_API_KEY`, `SALAD_API_KEY`, `SALAD_ORG` | empty | Keyed provider credentials; provider stays disabled while missing |
| `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID` | empty | Optional failure/recovery Telegram alerts |
| `GPUVISTA_DATABASE_URL` | set by compose | Direct CLI/build-from-source DB DSN (migrator for setup, scheduler for fetch, web for serve) |
| `GPUVISTA_PORT` | `8080` | Web listen port inside the container |

`gpuvista setup` (run by the `migrate` service) reconciles `providers.fetch_enabled`: keyless JSON providers on; keyed JSON and HTML providers on only when their required env vars/token are present.

## Database settings (`app_settings`)
These are seeded by migrations and can be changed with SQL (e.g. `docker compose exec postgres psql -U gpuvista_admin -d gpuvista`):

| Key | Default | Meaning |
|---|---|---|
| `fetch_interval_mins` | `15` | Standard provider fetch interval |
| `hot_fetch_interval_mins` | `5` | Hot provider interval (`Vast.ai`, `RunPod`) |
| `stale_after_mins` | `1440` | Offers unseen longer than this are excluded from live comparisons |
| `history_retention_days` | `90` | `price_history` change-only retention |
| `snapshot_retention_days` | `400` | `gpu_daily_snapshots` retention |
| `payload_retention_days` | `3` | `provider_payloads` retention (Phase 1) |
| `fetch_runs_retention_days` | `30` | `fetch_runs` retention (Phase 1) |
| `worker_concurrency` | `4` | Scheduler worker threads |
| `host_rate_limit_ms` | `500` | Per-host minimum pacing between provider fetches |

## Schema
Current schema version: **4** (migrations v1 baseline → v2 pg_trgm search indexes → v3 `html_sidecar` api kind → v4 change tracking & daily rollup). `/health/ready` reports `schema_version` and `expected_schema_version`.
