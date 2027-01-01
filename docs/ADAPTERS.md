# Provider adapters

## JSON providers (keyless/keyed)
- Metadata: `domain/providers.blood` (`ProviderInfo`: name, slug, website_url, country_code, provider_type, tier, api_kind, api_env, extra_env, hot).
- Adapter: `adapters/<slug>.blood` exporting `pub fn <slug>_fetch(ctx: FetchCtx) -> Vec<gpuvista.domain.Offer> needs { http.Client } fails { AdapterError }`.
- Registry: add a branch in `adapters/registry.blood`, update `implemented_count()` and tests.
- Helpers: `adapters/common.blood` (`get_json`, `get_json_via_curl`, `num_field`, `slug_part`, `clean_price`, `vram_for_key`, `set_raw`).
- Keyed providers read credentials through `ctx.api_key` / `ctx.extra_key`, populated from env vars named by `api_env` / `extra_env`; `setup` disables them while either required env var is empty.
- Map only GPU compute offers to canonical GPU keys via `gpuvista.domain.gpu_key_for`; skip unknown models. Prices normalized to USD/GPU-hour; use `.OnDemand`, `.Spot`, `.Reserved` appropriately.

## Static HTML/SSR providers (sidecar)
- Set `api_kind: "html_sidecar"` and env `BLOOD_BROWSER_TOKEN`/`BLOOD_BROWSER_URL` in `ProviderInfo`; `setup` enables them only when the sidecar token is present.
- Extraction scripts: add a JS body in `adapters/html_scripts.blood`. `html_page_for(slug)` returns `{url, script}`; the shared JS helper (same file, `html_shared_js()`) provides `FX`, `num`, `txt`, `qsa`, `findGpus`, `parsePrices`, `add`, `finish`. A script pushes rows via `add({gpu, gpu_count, price, currency, unit, billing, label, sku, url, ...})` and returns `finish()`.
- The script runs in a real browser via blood-browser `/v1/evaluate` wrapped in `(function(){ shared + script })()`. It must return `{offers:[...]}` with `per_gpu_usd_h` computed in USD.
- Workflow: save rendered HTML/text → develop with jsdom (`test_jsdom.mjs` style) → live-test against a local `blood-browser serve --port ...` with `POST /v1/evaluate` → verify counts/prices/details against the page → add fixture/unit tests where practical.
- Keep only GPU offers; never token/inference/storage pricing. Fractional GPU slices without a full-GPU equivalent should be excluded. Provider pages can change; keep selectors robust (prefer text/DOM structure over brittle class hashes) and verify before every release.
- `blood-browser` itself is optional; JSON providers work without it. See `docs/SELF_HOSTING.md` for enabling the `html` Compose profile.
