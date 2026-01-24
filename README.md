# platformio-builder

Simple Docker image for building with [PlatformIO](https://platformio.org/).

## Usage

```bash
$ docker run --rm -it \
  -v "$PWD:/work" \
  -v "$HOME/.platformio:/home/pio/.platformio" \
  -w /work \
  forgejo.treyturner.info/treyturner/platformio-builder \
  pio --version

PlatformIO Core, version 6.1.18
```

### Using the included wrapper script

```bash
$ ./pio.sh --help

Usage: pio [OPTIONS] COMMAND [ARGS]...

Options:
  --version          Show the version and exit.
  -c, --caller TEXT  Caller ID (service)
  --no-ansi          Do not print ANSI control characters
  -h, --help         Show this message and exit.

Commands:
  access    Manage resource access
  account   Manage PlatformIO account
  boards    Board Explorer
  check     Static Code Analysis
  ci        Continuous Integration
  debug     Unified Debugger
  device    Device manager & Serial/Socket monitor
  home      GUI to manage PlatformIO
  org       Manage organizations
  pkg       Unified Package Manager
  project   Project Manager
  remote    Remote Development
  run       Run project targets (build, upload, clean, etc.)
  settings  Manage system settings
  system    Miscellaneous system commands
  team      Manage organization teams
  test      Unit Testing
  upgrade   Upgrade PlatformIO Core to the latest version
```

## Building

```bash
docker build . -t platformio-builder
```
