#!/usr/bin/env bash
set -euo pipefail

PUID="${PUID:-$(id -u)}"
PGID="${PGID:-$(id -g)}"
CACHE_KEY="${PIO_BUILDER_CACHE_KEY:-$(basename "$PWD")}"

PIO_CACHE_DIR="$HOME/.platformio"
BUILDER_CACHE_DIR="$HOME/.platformio-builder/${CACHE_KEY}"
NODE_CACHE_DIR="$BUILDER_CACHE_DIR/node_modules"

mkdir -p "$PIO_CACHE_DIR" "$NODE_CACHE_DIR"

docker run --rm $([ -t 0 ] && echo '-t') $([[ "$-" =~ 'i' ]] && echo '-i') \
  --pull always \
  -e PUID="$PUID" \
  -e PGID="$PGID" \
  -e UMASK="${UMASK:-002}" \
  -v "$PIO_CACHE_DIR:/home/pio/.platformio" \
  -v "$NODE_CACHE_DIR:/work/node_modules" \
  -v "${GITHUB_WORKSPACE:-$PWD}:/work" \
  -w /work \
  forgejo.treyturner.info/treyturner/platformio-builder:${PIO_BUILDER_TAG:-latest} \
  "$@"
