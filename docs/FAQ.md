# FAQ

**Is GPUVista a price quote?** No. It indexes publicly listed GPU compute prices normalized to USD per GPU-hour; verify terms, tax, region and availability with the provider before buying.

**Why do some providers show no offers?** Some pages publish quote-only pricing (e.g. Impossible Cloud) or may be temporarily blocked/changed; providers with missing API keys or HTML sidecar disabled are skipped cleanly.

**How do I add a provider?** See `docs/ADAPTERS.md` and `CONTRIBUTING.md`. JSON providers are easiest; HTML providers need an extraction script verified live through blood-browser.

**Does HTML scraping violate provider terms?** Provider terms vary; see `docs/DATA_POLICY.md`. Rate limits/pacing are built in, adapters are optional, and takedown requests are honoured. You are responsible for your use of provider data.

**How fresh is the data?** Each offer shows its last checked timestamp; default cadence is 15 minutes (5 min for hot providers), configurable in settings. Planned adaptive cadence will slow stable providers based on observed price-change frequency.

**How do I back up/restore?** See `docs/SELF_HOSTING.md` (`scripts/backup-db.sh`, `scripts/restore-db.sh`) and keep off-host encrypted copies for production.

**Can I host a public instance?** Yes under Apache-2.0; see `TRADEMARK.md` for name/logo usage and `docs/DATA_POLICY.md` for provider attribution/takedown obligations.

**What is licensed how?** Code Apache-2.0; docs/compiled data CC BY 4.0; demo fixtures CC0; embedded fonts OFL-1.1; see LICENSE/NOTICE/THIRD_PARTY_NOTICES.md/licenses.
