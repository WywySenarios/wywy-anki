# wywy-anki

This repo is part of the Wywy repo line and is subject to Wywy conventions.

Builds the official Anki Rust sync server (`ankitects/anki` `anki-sync-server`) into the image deployed by `Wywy-Website-Control` as `registry.internal:5000/anki-sync-server:<version>`.

## Requirements

- Docker
- Build-time network access to `github.com` and `crates.io`

The first build compiles the server from source, so expect (somewhat) slow builds.

## Versioning

`VERSION` is the Anki release tag.

## Build

Example:

```sh
docker build \
  --build-arg ANKI_VERSION="$(cat VERSION)" \
  -t "registry.internal:5000/anki-sync-server:$(cat VERSION)" .
```

## Run

Example:

```sh
docker run --rm -p 8080:8080 \
  -e SYNC_USER1=ex-user:ex-password \
  -v anki-data:/anki_data \
  registry.internal:5000/anki-sync-server:26.08
```
