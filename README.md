# platformio-builder

Simple Docker image for building with [PlatformIO](https://platformio.org/).

## Usage

### General

- Clone some source code
- Mount source inside container as `/work`
- (Optional) Persist the PlatformIO cache inside the container as `/home/pio/.platformio` (host mount or docker volume)
- Run one-off `pio` builds/commands via ephemeral containers or `bash` to get an interactive shell and mess about

### Direct usage

```bash
$ git clone https://github.com/MoonModules/WLED-MM.git
$ docker run --rm -it \
  -v "$PWD/WLED-MM:/work" \
  -v "$HOME/.platformio:/home/pio/.platformio" \
  -w /work \
  forgejo.treyturner.info/treyturner/platformio-builder \
  pio --version

PlatformIO Core, version 6.1.18
```

### Wrapper script

A [wrapper](with_builder.sh) with the above logic can be further tweaked to your needs.

```bash
./with_builder.sh pio run
```

## Building

```bash
docker build . -t platformio-builder
```
