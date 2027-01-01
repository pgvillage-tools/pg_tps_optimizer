# Base images are pinned to a version and digest for reproducible builds; Dependabot updates them
FROM rust:1.101-trixie@sha256:5acc77a1b13f4770295cabb9bec92ad15fea1f773af2e468a26af954b2fb31be AS builder
WORKDIR /usr/src/app

COPY . .
RUN cargo install --path .

# Same Debian release as the builder image, for a matching glibc. OpenSSL is compiled into the
# binary (vendored); ca-certificates provides the CAs of the OS for sslrootcert=system.
FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/local/cargo/bin/pg_tps_optimizer /usr/local/bin/pg_tps_optimizer

COPY README.md LICENSE .
ENTRYPOINT [ "/usr/local/bin/pg_tps_optimizer" ]
