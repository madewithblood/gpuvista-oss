# Data schema

PostgreSQL 16 schema is managed by Blood migrations in `store/schema.blood` / `store/store.blood`.

Core tables:
- `providers` — provider metadata, `api_kind` (`keyless_json` | `keyed_json` | `html_sidecar`), API env names, `hot`, `fetch_enabled`, fetch status.
- `gpu_models` — canonical GPU catalogue (key, vendor, marketing name, memory/bandwidth/TDP/form factor/use cases).
- `gpu_offers` — normalized live/stale offers keyed by `(provider_id, sku)`: `gpu_model_key`, `gpu_count`, `billing`, `per_gpu_usd_h`, `total_usd_h`, `currency`, `fx_rate`, `available_bool`, `availability_known`, `stock_label`, `offer_url`, `raw_json`.
- `price_history` — change-only history rows (price/total/availability/billing) with `recorded_at`.
- `gpu_daily_snapshots`, `gpu_summary`, `provider_summary`, `market_index` — derived aggregates refreshed by the scheduler.
- `fetch_runs` — one row per provider fetch attempt with status, rows returned/upserted, HTTP status, attempts, duration, error, and v4 change counters (`price_changes`, `availability_changes`, `new_offers`, `removed_offers`, `unchanged_offers`).
- `provider_change_daily` — daily rollup per provider (cycles, ok/error cycles, price/availability changes, new/removed offers, total duration).
- `provider_payloads` — bounded raw provider payload per fetch (retained 3 days by default).
- `datacenters`, `fx_rates`, `fetch_jobs`, `scheduler_lease`, `backup_runs`, `app_settings`.

Normalization: all prices are converted to **USD per GPU-hour** (`per_gpu_usd_h`); monthly prices use 720 hours; non-USD HTML prices use the FX rates embedded in the extraction helper at fetch time. Missing values stay `NULL`, never zero/estimated. Only offers whose GPU maps to a canonical `gpu_models.model_key` are upserted into comparisons; unmapped labels stay in provider payloads only.
