# syntax=docker/dockerfile:1.7
FROM python:3.12-slim

RUN --mount=type=cache,target=/var/lib/apt,id=apt-lib \
  --mount=type=cache,target=/var/cache/apt,id=apt-cache \
  --mount=type=cache,target=~/.cache/pip,id=pip \
  apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates \
    git \
    nodejs \
    npm \
  && pip install -U platformio

ARG PUID=1000 \
  PGID=1000

RUN groupadd -g ${PGID} pio \
  && useradd -m -u ${PUID} -g ${PGID} -s /bin/bash pio

WORKDIR /work

ENV PLATFORMIO_CORE_DIR=/home/pio/.platformio \
  HOME=/home/pio

# Create umask-savvy entrypoint
RUN printf '%s\n' \
  '#!/bin/sh' \
  'umask "${UMASK:-002}"' \
  'exec "$@"' \
  > /usr/local/bin/with-umask \
  && chmod +x /usr/local/bin/with-umask

USER pio
ENTRYPOINT ["/usr/local/bin/with-umask"]
CMD ["pio", "--version"]
