# Changelog

All notable changes to this project are documented here. Format follows Keep a Changelog; versions use SemVer.

## [Unreleased]
### Added
- Public open-source packaging: Apache-2.0 license, third-party notices, trademark policy, DCO, docs, self-host Docker Compose stack, demo seed mode, optional HTML sidecar profile, env-driven provider enablement.
- Phase 1 change tracking: schema v4 per-fetch change counters (`price_changes`, `availability_changes`, `new_offers`, `removed_offers`, `unchanged_offers`) and `provider_change_daily` rollup; payload/fetch-run retention settings.

## [0.1.0] - 2027-01-01
### Added
- First self-hostable public release (Phases 0–2 of the open-source roadmap): Apache-2.0 license + third-party notices + trademark policy + DCO.
- Self-host Docker Compose stack (PostgreSQL 16 + migrate + web + scheduler), optional `html` profile for the blood-browser sidecar, env-driven provider enablement, demo seed mode (`GPUVISTA_DEMO=1`), backup/restore scripts.
- Public documentation, adapter guide, API docs, data/schema docs, issue/PR templates, CI (tests, Docker smoke, self-host compose + backup/restore smoke, security scans, multi-arch amd64/arm64 image publishing).
