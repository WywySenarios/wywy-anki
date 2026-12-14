# Contributing

## Build

```sh
docker build --build-arg ANKI_VERSION="$(cat VERSION)" -t "anki-sync-server:$(cat VERSION)" .
```

## Conventions

- `VERSION` and the image tag must match.
