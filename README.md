# GPUVista

**Open-source, self-hostable GPU cloud price and availability tracker.** GPUVista collects listed GPU pricing from cloud providers, normalizes it to USD per GPU-hour, tracks price and availability history, and exposes a web dashboard + read-only JSON API.

Built from scratch in [Blood](https://github.com/anomalyco/blood) (0.0.28) with PostgreSQL 16.

> Listed prices are indicative, normalized from public provider pricing pages/APIs; they are **not quotes** and availability can change. GPUVista is not affiliated with any provider.

## Features

- **87 provider adapters** in the default catalogue:
  - **37 keyless JSON APIs** (public endpoints, no key needed)
  - **7 keyed JSON APIs** (enable only when you provide your own API keys)
  - **43 static HTML/SSR providers** via an optional self-hosted [`blood-browser`](https://github.com/context-dot-dev/blood-browser) sidecar
- **Normalized offers**: per-GPU and multi-GPU offers, on-demand / spot / reserved billing, GPU model catalogue, availability and stock labels, regions/countries where published, source URL.
- **History & summaries**: change-only price history, daily snapshots, medians (two-stage provider median), provider comparison, price change tracking (schema v4).
- **Web dashboard** (server-rendered, no JS framework): homepage market index, GPU pages, provider pages, compare, calculator, market movers, deals, clusters, search, methodology, sitemap, robots, `/llms.txt`.
- **Read-only JSON API** (`/v1/...`) plus health/metrics endpoints and CSV/SVG exports.
- **Operations-friendly**: separate stateless web + scheduler containers, least-privilege PostgreSQL roles, migrations, healthchecks, retries/backoff, stale-offer handling, configurable retention, optional Telegram alerts.

## Quick start (self-hosted)

Requirements: Docker with Compose v2, ~2 GB free RAM (more if you enable the optional HTML browser sidecar), and a host port (default `127.0.0.1:8080`).

```bash
git clone https://github.com/madewithblood/gpuvista-oss.git
cd gpuvista-oss
cp .env.example .env
# edit .env: change the five database passwords; keep GPUVISTA_DEMO=1 for demo data
docker compose up -d --build
# open http://127.0.0.1:8080
```

On first start, `GPUVISTA_DEMO=1` seeds a small synthetic catalogue if the database has no offers, so you can see the UI immediately. Set `GPUVISTA_DEMO=0` and restart if you prefer an empty database (or remove the demo rows by recreating the volume).

Live fetching starts automatically in the scheduler (keyless JSON providers every 15 minutes by default; HTML providers need the optional profile below; keyed providers stay disabled until their env vars are set).

### Enable the 43 HTML/SSR providers (optional)

```bash
# generate a random token and put it in .env as BLOOD_BROWSER_TOKEN=...
openssl rand -hex 24   # or: python3 -c "import secrets; print(secrets.token_urlsafe(32))"
docker compose --profile html up -d --build
```

The sidecar is internal-only on the Compose network (`http://blood-browser:9222`) and is never published to the host. It downloads/pulls the MIT-licensed `ghcr.io/context-dot-dev/blood-browser` image. HTML pages are slower (~2–22 s/fetch), so this profile uses more RAM/CPU.

### Enable keyed JSON providers (optional)

Fill the relevant keys in `.env` (`CUDO_API_KEY`, `E2E` + `E2E_AUTH`, `HYPERBOLIC_API_KEY`, `HYPERSTACK_API_KEY`, `NOVITA_API_KEY`, `RUNPOD_API_KEY`, `SALAD_API_KEY` + `SALAD_ORG`) and restart. `gpuvista setup` runs on every start and enables a keyed provider only when both its required env vars are present.

See [`docs/SELF_HOSTING.md`](docs/SELF_HOSTING.md) for reverse proxy/HTTPS, upgrades, backups, resetting data, and troubleshooting.

## Configuration

All environment variables and database settings are documented in [`docs/CONFIGURATION.md`](docs/CONFIGURATION.md). Copy `.env.example` to `.env` and change all passwords/tokens before exposing GPUVista.

## API & exports

- Base: `http://127.0.0.1:8080/v1`
- Examples: `/v1/health`, `/v1/providers`, `/v1/offers?gpu=h100-80gb&limit=20`, `/v1/gpu-summaries`, `/v1/gpu-history?gpu=h100-80gb`, `/v1/market/overview`
- Exports: `/exports/movers.csv`, `/exports/gpu-history.csv`, `/exports/movers.svg`
- Full route list and query parameters: [`docs/API.md`](docs/API.md)
- Health: `/health/live`, `/health/ready`, `/health/scheduler`; Prometheus text `/metrics`.

## Build from source (developers)

Requires Blood 0.0.28, clang/lld and PostgreSQL 16; or simply use the Docker image.

```bash
blood check
blood test                         # requires GPUVISTA_TEST_PG_URL for store/API tests
blood build gpuvista.app.main -o target/gpuvista
GPUVISTA_DATABASE_URL=postgres://... ./target/gpuvista setup
GPUVISTA_DATABASE_URL=postgres://... ./target/gpuvista serve 8080
```

Key CLI commands: `migrate`, `setup`, `demo-seed`, `doctor`, `fetch-one SLUG`, `fetch-all`, `scheduler [--once]`, `scheduler-health`, `alerts-check`, `alert-test`, `serve [port]`.

## Architecture

Blood code is split into packages: `domain` (offer contract/catalog), `adapters` (transport + 87 provider adapters), `store` (PostgreSQL schema/queries), `pipeline` (scheduler/worker/change tracking), `api` (SSR web + REST API + hardening), `app` (CLI entry). See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## Data policy, attribution and provider terms

- Prices are public listed rates from provider websites/APIs; GPUVista does not own them and they remain subject to each provider's terms.
- Only GPU compute pricing is indexed (no LLM token/inference/storage pricing).
- HTML providers are parsed through the optional sidecar; rate limits, source attribution and a disable/takedown process apply.
- Compiled data exports and documentation are licensed **CC BY 4.0**; sample/demo fixtures are **CC0 1.0**.
- Read [`docs/DATA_POLICY.md`](docs/DATA_POLICY.md) before redistributing data or adding providers.

## License

- **Code:** [Apache License 2.0](LICENSE)
- **Documentation and compiled data exports:** [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
- **Sample/demo fixtures:** CC0 1.0
- **Embedded fonts:** SIL OFL 1.1; see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) and `licenses/`
- **Trademark:** GPUVista name/logo/domain are covered by [`TRADEMARK.md`](TRADEMARK.md)
- Contributions are accepted under the DCO (`Signed-off-by`); see [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Disclaimer

GPUVista is an independent open-source project, not affiliated with or endorsed by any GPU provider. Prices are listed prices, not offers or quotes; verify pricing, availability, terms, taxes and region before buying. The software is provided “as is” without warranty; see LICENSE.
