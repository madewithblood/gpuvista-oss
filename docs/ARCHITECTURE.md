# Architecture

```
                 ┌──────────────┐        ┌──────────────┐
  HTTP clients ──▶│  web (serve) │◀───────│  PostgreSQL  │◀───────┐
  (browser/API)  └──────────────┘  SELECT│   16         │        │ DML
                                          └──────▲───────┘        │
                                       DDL/setup │                │
                 ┌──────────────┐                │        ┌───────┴────────┐
                 │ migrate      │────────────────┘        │ scheduler      │
                 │ (one-shot)   │                         │ leader lease   │
                 └──────────────┘                         │ worker pool    │
                                                           └──────┬─────────┘
                                                    JSON providers│optional html profile
                                                           ┌──────▼─────────┐
                                                           │ blood-browser  │
                                                           │ sidecar (9222) │
                                                           └────────────────┘
```

- **web** (`gpuvista.api`): stateless SSR pages + read-only `/v1` API + health/metrics; uses SELECT-only `gpuvista_web`.
- **migrate** (`gpuvista setup`): one-shot migrations + seed catalogue (87 providers, 49 GPU models) + reconcile provider enablement + optional demo seed; uses `gpuvista_migrator`.
- **scheduler** (`gpuvista.pipeline`): leader lease, `fetch_jobs` queue (`FOR UPDATE SKIP LOCKED`), 4 workers, retries/backoff, per-host pacing, FX refresh, stale sweep, retention pruning, summary refresh, change counters/rollup; uses `gpuvista_scheduler`.
- **blood-browser** (optional): MIT HTTP rendering API on internal port 9222; scheduler sends `{url, script, timeout_ms}` to `/v1/evaluate` via system curl (plain HTTP internal, token in a temp header file) and maps normalized rows to canonical offers.
- **Adapters**: 44 JSON providers (37 keyless + 7 keyed) and 43 HTML/SSR providers. HTML scripts live in generated `adapters/html_scripts.blood` + shared JS helper; Blood drops unknown-catalog GPUs and stores bounded raw payloads.
- **Deploy**: Docker Compose self-host (`docker-compose.yml`) or any orchestrator running the same image + PostgreSQL 16; container runs non-root read-only rootfs with tmpfs.
