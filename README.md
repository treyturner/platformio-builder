# platformio-builder

Simple Docker image for building with [PlatformIO](https://platformio.org/).

## Image tags

- `v<version>-dev` — built from `main`, e.g. `v6.1.19-dev`
- `v<version>` — promoted release, e.g. `v6.1.19`
- `latest` — most recently promoted release

## Usage

### General

- Pass `PUID` and `PGID` at runtime (or use the wrapper) to match the host user. Defaults (1001:121) align with GitHub Actions.
- Clone some source code
- Mount source inside container as `/work`
- (Optional) Persist caches through named or host-mounted volumes:
  - PlatformIO at `/home/pio/.platformio`
  - Builder (npm) cache at `/home/pio/.platformio-builder`
- Run one-off `pio` builds/commands via ephemeral containers or `bash` to get an interactive shell and mess about

### Direct usage

```bash
$ git clone https://github.com/MoonModules/WLED-MM.git
$ export PIO_BUILDER_CACHE_KEY="$(basename "$PWD")"
$ docker run --rm $([ -t 0 ] && echo '-t') $([[ "$-" =~ 'i' ]] && echo '-i') \
  --pull always \
  -e PUID="$(id -u)" \
  -e PGID="$(id -g)" \
  -v "$HOME/.platformio:/home/pio/.platformio" \
  -v "$HOME/.platformio-builder/$PIO_BUILDER_CACHE_KEY:/home/pio/.platformio-builder" \
  -v "$HOME/.platformio-builder/$PIO_BUILDER_CACHE_KEY/node_modules:/work/node_modules" \
  -v "${GITHUB_WORKSPACE:-$PWD}/WLED-MM:/work" \
  -w /work \
  ghcr.io/treyturner/platformio-builder:latest \
  pio --version

PlatformIO Core, version 6.1.19
```

### Wrapper script

A [wrapper](with_builder.sh) with the above logic can be tweaked to your needs. Set `PIO_BUILDER_TAG` to pin a specific version:

```bash
PIO_BUILDER_TAG=v6.1.19 ./with_builder.sh pio run
```

## Building

Build locally (queries PyPI for the latest PlatformIO version):

```bash
make build
```

Pin a specific PlatformIO version:

```bash
PLATFORMIO_VERSION=6.1.19 make build
```

## Publishing

[CI](.github/workflows/build-and-publish-dev.yml) selects the current PlatformIO release from PyPI on main. To rebuild a particular release, dispatch the workflow on main with `platformio_version`.

CI checks the exact installed version and compiles ESP8266 firmware as a remapped user. Both registries receive the same tested image. Stable versions publish first to `v<version>-dev` and then to `v<version>`. Minor and major aliases follow the newest stable release in their respective series. Only the current newest stable release can advance `latest`. Prereleases get an exact dev tag only. Pull requests and other branches only run qualification.
