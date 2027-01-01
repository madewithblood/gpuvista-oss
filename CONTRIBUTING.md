# Contributing to GPUVista

Thanks for helping make GPU pricing more transparent!

## Quick rules
- Be respectful; see `CODE_OF_CONDUCT.md`.
- All commits must be signed off under the DCO (`git commit -s`), certifying you have the right to contribute under Apache-2.0.
- By contributing code you agree it is licensed under Apache-2.0; docs/data contributions under CC BY 4.0.
- Do not add provider logos, provider API keys, or private/third-party secret data.
- Respect provider terms/robots/rate limits; new HTML adapters must include a source URL and a careful extraction script.

## Development setup
1. Install Blood 0.0.28 and PostgreSQL 16 (or use Docker).
2. `blood check` and `blood lint`.
3. For tests that touch PostgreSQL:
   ```bash
   export GPUVISTA_TEST_PG_URL='postgres://user:pass@127.0.0.1:5432/gpuvista_test'
   blood test
   ```
4. Build: `blood build gpuvista.app.main -o target/gpuvista`.

## Adding a provider (JSON API)
1. Read `docs/ADAPTERS.md`.
2. Add `adapters/<slug>.blood` with a `pub fn <slug>_fetch(ctx: FetchCtx) -> Vec<Offer>` and parse tests in `<slug>_tests.blood`.
3. Add provider metadata in `domain/providers.blood`, branch in `adapters/registry.blood`, update `implemented_count()` and the tests that assert provider counts (87 providers currently).
4. If the provider needs a key, set `api_kind: "keyed_json"` and `api_env`/`extra_env`.
5. Run `blood check`, `blood test`, `blood lint`; update README counts if the roster changes.

## Adding a provider (static HTML/SSR)
HTML providers use `api_kind: "html_sidecar"` and a JS extraction script in `adapters/html_scripts.blood` (shared helpers in the generated file). Verify the extraction offline with a saved rendered page and then against a live local blood-browser sidecar (see `docs/ADAPTERS.md`). Keep only GPU pricing rows, use USD per GPU-hour normalization from the shared helper, and never store unrelated token/inference/storage pricing.

## Reporting bugs / requesting providers
Use the issue templates. For a provider request, include the public pricing URL, whether prices are static HTML/SSR or a JSON API, and a sample GPU price. Do not claim to represent a provider unless you do.

## Documentation and data
Docs are CC BY 4.0; data exports/snapshots are CC BY 4.0 with attribution to GPUVista + source providers. Avoid committing real production dumps or secrets.
