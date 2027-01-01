# Third-party notices

GPUVista is Apache-2.0 licensed. It depends on and embeds the following third-party works:

| Component | Use | License | License text |
|---|---|---|---|
| Blood language compiler/stdlib | Build toolchain and runtime packages (`http`, `tls`, `sql.pg`, etc.) | MIT | `licenses/MIT-blood.txt` |
| blood-browser sidecar | Optional HTML/SSR provider rendering (`ghcr.io/context-dot-dev/blood-browser`) | MIT | `licenses/MIT-blood-browser.txt` |
| IBM Plex Sans / IBM Plex Mono | Embedded UI fonts (`api/fonts.blood`) | SIL OFL 1.1 | `licenses/OFL-IBM-Plex.txt` |
| Instrument Serif | Embedded UI font (`api/fonts.blood`) | SIL OFL 1.1 | `licenses/OFL-Instrument-Serif.txt` |
| PostgreSQL | Database (self-host compose) | PostgreSQL License | upstream image |
| Debian / Ubuntu base images | Container runtime | Various (see image notices) | upstream image |

The optional sidecar image is pulled separately by Docker Compose; its own NOTICE/THIRD-PARTY files are distributed with that image. If you redistribute the GPUVista container image, retain the licenses/ directory and this notice.

Provider names and pricing data referenced by the software belong to their respective providers. GPUVista does not include provider logos or claim ownership of provider pricing data; see `docs/DATA_POLICY.md`.
