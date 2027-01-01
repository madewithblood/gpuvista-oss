# syntax=docker/dockerfile:1
FROM debian:trixie-slim AS builder
ARG TARGETARCH
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git clang lld binutils libc6-dev \
    && rm -rf /var/lib/apt/lists/*
RUN set -eu; \
    case "${TARGETARCH}" in \
      amd64) host=x86_64 ;; \
      arm64) host=arm64 ;; \
      *) echo "unsupported TARGETARCH ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    mkdir -p /opt/blood; \
    archive="blood-0.0.28-linux-${host}.tar.gz"; \
    base="https://github.com/anomalyco/blood/releases/download/v0.0.28"; \
    curl -fsSL "$base/$archive" -o "/tmp/$archive"; \
    curl -fsSL "$base/SHA256SUMS.txt" -o /tmp/SHA256SUMS.txt; \
    (cd /tmp && grep "  $archive\$" SHA256SUMS.txt > archive.sha256 && sha256sum -c archive.sha256); \
    tar -xzf "/tmp/$archive" -C /opt/blood --strip-components=0; \
    ls /opt/blood/blood /opt/blood/std-store/sysroot.k2
ENV PATH="/opt/blood:$PATH"
WORKDIR /src
COPY . /src
RUN blood build gpuvista.app.main -o /out/gpuvista

FROM debian:trixie-slim AS runtime
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl passwd \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --system --gid 10001 gpuvista \
    && useradd --system --uid 10001 --gid gpuvista --home-dir /app --shell /usr/sbin/nologin gpuvista \
    && mkdir -p /app \
    && chown -R gpuvista:gpuvista /app
COPY --from=builder --chown=gpuvista:gpuvista /out/gpuvista /app/gpuvista
COPY --chown=gpuvista:gpuvista deploy/entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/gpuvista /app/entrypoint.sh
ENV GPUVISTA_PORT=8080
ENV HOME=/tmp
ENV TMPDIR=/tmp
USER gpuvista:gpuvista
EXPOSE 8080
HEALTHCHECK --interval=15s --timeout=5s --start-period=30s --retries=5 \
  CMD curl -fsS http://127.0.0.1:8080/health/ready || exit 1
ENTRYPOINT ["/app/entrypoint.sh"]
