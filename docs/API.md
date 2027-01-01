# API reference

Base URL: `http://<host>:<port>` (default `http://127.0.0.1:8080`). All endpoints are read-only GET (plus OPTIONS for CORS preflight). Responses are JSON unless noted; API errors use `{"error":{"code":"...","message":"..."}}`.

## Health & metrics
- `GET /health/live` → `{ok:true}`
- `GET /health/ready` → DB + schema readiness (`schema_version`, `expected_schema_version`, fresh offer count)
- `GET /health/scheduler` → 200 when scheduler heartbeat fresh, 503 otherwise
- `GET /v1/health` → service summary: providers, GPU models, offers, scheduler heartbeat
- `GET /v1/health/scheduler` → scheduler heartbeat snapshot
- `GET /metrics` → Prometheus text metrics (provider runs, scheduler lease/heartbeat, FX, jobs due)

## Read API (`/v1`)
| Endpoint | Query parameters | Returns |
|---|---|---|
| `/v1/gpu-models` | `limit`, `offset` | Canonical GPU model catalogue |
| `/v1/gpu-models/{key}` | — | One GPU model spec |
| `/v1/gpu-summaries` | `q`, `gpu_class`, `country`, `sort`, `limit`, `offset`, etc. | Live median/lowest summaries |
| `/v1/providers` | `q`, `country`, `provider_type`, `api_kind`, `sort`, `limit`, `offset` | Provider directory with offer/GPU counts and lowest price |
| `/v1/providers/{slug}` | — | One provider summary |
| `/v1/offers` | `gpu`, `provider`, `billing`, `in_stock`, `min_price`, `max_price`, `country`, `available_mode`, `sort`, `limit`, `offset` | Offer rows |
| `/v1/offers/{id}` | — | One offer detail |
| `/v1/gpu-medians` | — | Median prices per GPU model |
| `/v1/gpus/coverage` | — | Provider coverage per GPU |
| `/v1/history` | `gpu`, `limit` | Change-only price history |
| `/v1/gpu-history` | `gpu`, `range` | Daily snapshot history |
| `/v1/market/overview` | — | Market overview aggregates |
| `/v1/search` | `q`, `limit` | Search across GPUs/providers |
| `/v1/datacenters` | — | Datacenter list |

## Web pages & exports
HTML routes: `/`, `/gpus`, `/gpus/{key}`, `/providers`, `/providers/{slug}`, `/compare`, `/calculator`, `/market`, `/market/weekly`, `/deals`, `/clusters`, `/best-cloud-gpu`, `/search`, `/methodology`, `/sitemap.xml`, `/robots.txt`, `/llms.txt`.

Exports: `/exports/movers.csv`, `/exports/movers.svg`, `/exports/gpu-history.csv`.

## Example
```bash
curl -fsS 'http://127.0.0.1:8080/v1/offers?gpu=h100-80gb&limit=5'
curl -fsS 'http://127.0.0.1:8080/v1/providers?api_kind=html_sidecar&limit=5'
```
CORS currently allows the project's public origins (`https://gpuvista.com`, `https://www.gpuvista.com`); self-host deployments embedding the API cross-origin from another domain need a matching CORS configuration change (planned configurable setting).
