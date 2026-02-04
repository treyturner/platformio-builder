# syntax=docker/dockerfile:1.7
FROM python:3.12-slim

RUN --mount=type=cache,target=/var/lib/apt,id=apt-lib \
  --mount=type=cache,target=/var/cache/apt,id=apt-cache \
  --mount=type=cache,target=~/.cache/pip,id=pip \
  apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates \
    git \
    gosu \
    nodejs \
    npm \
  && pip install -U platformio

ARG PUID=1000 \
  PGID=1000

RUN groupadd -g ${PGID} pio \
  && useradd -m -u ${PUID} -g ${PGID} -s /bin/bash pio

WORKDIR /work

ENV PLATFORMIO_CORE_DIR=/home/pio/.platformio \
  PLATFORMIO_BUILDER_DIR=/home/pio/.platformio-builder \
  HOME=/home/pio

# Create entrypoint
COPY --chmod=0755 src/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["pio", "--version"]
