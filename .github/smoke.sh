#!/usr/bin/env bash
set -euo pipefail
docker run --rm "$1" | grep -Fx "PlatformIO Core, version $2"
docker run --rm -i -e PUID=1234 -e PGID=1234 -e CHOWN_PATHS=/work "$1" bash -eu <<'COMPILE'
test "$(id -u):$(id -g)" = 1234:1234
mkdir src
cat > platformio.ini <<'INI'
[env:esp12e]
platform = espressif8266@4.2.1
board = esp12e
framework = arduino
INI
cat > src/main.cpp <<'CPP'
#include <Arduino.h>
void setup() { pinMode(LED_BUILTIN, OUTPUT); }
void loop() { digitalWrite(LED_BUILTIN, HIGH); }
CPP
pio run -j 2
test -s .pio/build/esp12e/firmware.bin
COMPILE
