#!/bin/sh
set -eu

umask "${UMASK:-002}"

if [ "$(id -u)" -ne 0 ]; then
  exec "$@"
fi

target_uid="${PUID:-$(id -u pio)}"
target_gid="${PGID:-$(id -g pio)}"

if [ "$target_uid" -eq 0 ] && [ "$target_gid" -eq 0 ]; then
  exec "$@"
fi

if [ "$(id -g pio)" != "$target_gid" ]; then
  if getent group "$target_gid" >/dev/null 2>&1; then
    usermod -g "$target_gid" pio
  else
    groupmod -g "$target_gid" pio
  fi
fi

if [ "$(id -u pio)" != "$target_uid" ]; then
  usermod -u "$target_uid" pio
fi

chown_paths="/home/pio"

if [ -n "${PLATFORMIO_CORE_DIR:-}" ]; then
  chown_paths="$chown_paths $PLATFORMIO_CORE_DIR"
fi

if [ -n "${PLATFORMIO_BUILD_CACHE_DIR:-}" ]; then
  chown_paths="$chown_paths $PLATFORMIO_BUILD_CACHE_DIR"
fi

if [ -n "${NPM_CONFIG_CACHE:-}" ]; then
  chown_paths="$chown_paths $NPM_CONFIG_CACHE"
fi

if [ -n "${CHOWN_PATHS:-}" ]; then
  chown_paths="$chown_paths $CHOWN_PATHS"
fi

for path in $chown_paths; do
  if [ -e "$path" ]; then
    current_uid="$(stat -c %u "$path")"
    current_gid="$(stat -c %g "$path")"
    if [ "$current_uid" != "$target_uid" ] || [ "$current_gid" != "$target_gid" ]; then
      chown -R "${target_uid}:${target_gid}" "$path"
    fi
  fi
done

exec gosu pio "$@"
