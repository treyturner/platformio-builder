# platformio-builder

Simple Docker image for building with [PlatformIO](https://platformio.org/).

## Usage

### General

- Pass `PUID` and `PGID` at runtime (or use the wrapper) to match the host user
- Clone some source code
- Mount source inside container as `/work`
- (Optional) Persist caches: PlatformIO at `/home/pio/.platformio`, builder cache at `/home/pio/.platformio-builder`
- Run one-off `pio` builds/commands via ephemeral containers or `bash` to get an interactive shell and mess about

### Direct usage

```bash
$ git clone https://github.com/MoonModules/WLED-MM.git
$ export PIO_BUILDER_CACHE_KEY="WLED-MM"
$ docker run --rm $([ -t 0 ] && echo '-t') $([[ "$-" =~ 'i' ]] && echo '-i') \
  --pull always \
  -e PUID="$(id -u)" \
  -e PGID="$(id -g)" \
  -v "$HOME/.platformio:/home/pio/.platformio" \
  -v "$HOME/.platformio-builder/$PIO_BUILDER_CACHE_KEY:/home/pio/.platformio-builder" \
  -v "$HOME/.platformio-builder/$PIO_BUILDER_CACHE_KEY/node_modules:/work/node_modules" \
  -v "${GITHUB_WORKSPACE:-$PWD}/WLED-MM:/work" \
  -w /work \
  forgejo.treyturner.info/treyturner/platformio-builder \
  pio --version

PlatformIO Core, version 6.1.18
```

### Wrapper script

A [wrapper](with_builder.sh) with the above logic can be tweaked to your needs.

```bash
./with_builder.sh pio run
```

## Building

```bash
make build
```
