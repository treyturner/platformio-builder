#!/usr/bin/env bash
set -euo pipefail

docker run --rm -it \
  -v "$PWD:/work" \
  -v "$HOME/.platformio:/home/pio/.platformio" \
  -w /work \
  forgejo.treyturner.info/platformio-builder:${PIO_BUILDER_TAG:-latest} \
  "$@"
