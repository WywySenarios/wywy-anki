# syntax=docker/dockerfile:1

# Official Anki Rust sync server, built from the ankitects/anki source tag.
# Keep ANKI_VERSION in sync with VERSION.

ARG ANKI_VERSION=26.08
ARG RUST_VERSION=1.92.0

FROM rust:${RUST_VERSION}-alpine3.23 AS builder

ARG ANKI_VERSION

RUN apk add --no-cache build-base protobuf

RUN cargo install \
        --git https://github.com/ankitects/anki.git \
        --tag "${ANKI_VERSION}" \
        --root /anki-server \
        --locked \
        anki-sync-server

FROM alpine:3.23

# The runtime UID/GID shall match the NFS export and the Deployment securityContext.
ARG APP_UID=3006
ARG APP_GID=3006

RUN addgroup -g "${APP_GID}" anki \
    && adduser -D -H -u "${APP_UID}" -G anki anki \
    && mkdir -p /anki_data \
    && chown "${APP_UID}:${APP_GID}" /anki_data

COPY --from=builder /anki-server/bin/anki-sync-server /usr/local/bin/anki-sync-server

ENV SYNC_BASE=/anki_data \
    SYNC_PORT=8080 \
    HOME=/tmp \
    TMPDIR=/tmp

USER ${APP_UID}:${APP_GID}

EXPOSE 8080
VOLUME ["/anki_data"]

HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD ["anki-sync-server", "--healthcheck"]

ENTRYPOINT ["anki-sync-server"]
