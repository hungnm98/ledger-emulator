#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_REPO_DIR="${ROOT_DIR}/vendor/app-bitcoin-new"
OUTPUT_DIR="${ROOT_DIR}/btc-test"
OUTPUT_FILE="${OUTPUT_DIR}/btc-test-nanox-app.elf"
BUILDER_IMAGE="ghcr.io/ledgerhq/ledger-app-builder/ledger-app-dev-tools:latest"

if ! command -v docker >/dev/null 2>&1; then
  echo "docker is required but was not found in PATH" >&2
  exit 1
fi

mkdir -p "${ROOT_DIR}/vendor" "${OUTPUT_DIR}"

if [[ ! -d "${APP_REPO_DIR}/.git" ]]; then
  git clone --depth 1 https://github.com/LedgerHQ/app-bitcoin-new.git "${APP_REPO_DIR}"
fi

if [[ -n "${APP_BITCOIN_REF:-}" ]]; then
  git -C "${APP_REPO_DIR}" fetch --depth 1 origin "${APP_BITCOIN_REF}"
  git -C "${APP_REPO_DIR}" checkout --detach FETCH_HEAD
fi

docker pull "${BUILDER_IMAGE}" >/dev/null

docker run --rm \
  --user "$(id -u):$(id -g)" \
  -v "${APP_REPO_DIR}:/app" \
  -w /app \
  -e BOLOS_SDK=/opt/nanox-secure-sdk \
  "${BUILDER_IMAGE}" \
  sh -lc 'make clean && make COIN=bitcoin_testnet'

cp "${APP_REPO_DIR}/bin/app.elf" "${OUTPUT_FILE}"

echo "Built Nano X Bitcoin testnet ELF:"
echo "  ${OUTPUT_FILE}"

