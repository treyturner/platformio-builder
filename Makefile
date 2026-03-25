PUID := $(shell id -u)
PGID := $(shell id -g)

.PHONY: \
	help \
	build

help: ## Display this help message
	@awk 'BEGIN {FS = ":.*?## "}; /^[a-zA-Z._-]+:.*?##/ {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

SHELL := $(shell command -v bash)
.ONESHELL:
.SHELLFLAGS := -euo pipefail -c

build: ## Build builder image to specified TAG (default: v<version>-dev)
	@version=$${PLATFORMIO_VERSION:-$$(curl -s https://pypi.org/pypi/platformio/json | python3 -c "import sys,json; print(json.load(sys.stdin)['info']['version'])")}
	docker build . -t ghcr.io/treyturner/platformio-builder:$${TAG:-v$${version}-dev} \
		--build-arg PUID=$(PUID) --build-arg PGID=$(PGID) \
		--build-arg PLATFORMIO_VERSION=$${version}
