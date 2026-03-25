# syntax=docker/dockerfile:1.7
FROM python:3.12-slim

ARG PLATFORMIO_VERSION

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
  && pip install -U platformio${PLATFORMIO_VERSION:+==$PLATFORMIO_VERSION}

ARG PUID=1001 \
  PGID=121

RUN groupadd -g ${PGID} pio \
  && useradd -m \
    -u ${PUID} \
    -g ${PGID} \
    -d /home/pio \
    -s /bin/bash \
    pio

WORKDIR /work

# Create entrypoint
COPY --chmod=0755 src/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["pio", "--version"]
