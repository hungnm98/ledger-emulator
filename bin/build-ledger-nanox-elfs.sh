#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENDOR_DIR="${ROOT_DIR}/vendor"
BUILDER_IMAGE="ghcr.io/ledgerhq/ledger-app-builder/ledger-app-dev-tools:latest"

clone_if_missing() {
  local repo_url="$1"
  local repo_dir="$2"

  if [[ ! -d "${repo_dir}/.git" ]]; then
    git clone --depth 1 "${repo_url}" "${repo_dir}"
  fi
}

build_repo() {
  local repo_dir="$1"
  local make_cmd="$2"

  docker run --rm \
    --user "$(id -u):$(id -g)" \
    -v "${repo_dir}:/app" \
    -w /app \
    -e BOLOS_SDK=/opt/nanox-secure-sdk \
    "${BUILDER_IMAGE}" \
    sh -lc "${make_cmd}"
}

if ! command -v docker >/dev/null 2>&1; then
  echo "docker is required but was not found in PATH" >&2
  exit 1
fi

mkdir -p "${VENDOR_DIR}" "${ROOT_DIR}/btc" "${ROOT_DIR}/btc-test" "${ROOT_DIR}/trx" "${ROOT_DIR}/eth" "${ROOT_DIR}/sol"

clone_if_missing "https://github.com/LedgerHQ/app-bitcoin-new.git" "${VENDOR_DIR}/app-bitcoin-new"
clone_if_missing "https://github.com/LedgerHQ/app-tron.git" "${VENDOR_DIR}/app-tron"
clone_if_missing "https://github.com/LedgerHQ/app-ethereum.git" "${VENDOR_DIR}/app-ethereum"
clone_if_missing "https://github.com/LedgerHQ/app-solana.git" "${VENDOR_DIR}/app-solana"

git -C "${VENDOR_DIR}/app-ethereum" submodule update --init --recursive

docker pull "${BUILDER_IMAGE}" >/dev/null

build_repo "${VENDOR_DIR}/app-bitcoin-new" "make clean && make COIN=bitcoin"
cp "${VENDOR_DIR}/app-bitcoin-new/bin/app.elf" "${ROOT_DIR}/btc/btc-nanox-app.elf"

build_repo "${VENDOR_DIR}/app-bitcoin-new" "make clean && make COIN=bitcoin_testnet"
cp "${VENDOR_DIR}/app-bitcoin-new/bin/app.elf" "${ROOT_DIR}/btc-test/btc-test-nanox-app.elf"

build_repo "${VENDOR_DIR}/app-tron" "make clean && make"
cp "${VENDOR_DIR}/app-tron/bin/app.elf" "${ROOT_DIR}/trx/trx-nanox-app.elf"

build_repo "${VENDOR_DIR}/app-ethereum" "make clean && make CHAIN=ethereum"
cp "${VENDOR_DIR}/app-ethereum/bin/app.elf" "${ROOT_DIR}/eth/eth-nanox-app.elf"

build_repo "${VENDOR_DIR}/app-solana" "make clean && make"
cp "${VENDOR_DIR}/app-solana/bin/app.elf" "${ROOT_DIR}/sol/sol-nanox-app.elf"

echo "Built Nano X ELF files:"
echo "  ${ROOT_DIR}/btc/btc-nanox-app.elf"
echo "  ${ROOT_DIR}/btc-test/btc-test-nanox-app.elf"
echo "  ${ROOT_DIR}/trx/trx-nanox-app.elf"
echo "  ${ROOT_DIR}/eth/eth-nanox-app.elf"
echo "  ${ROOT_DIR}/sol/sol-nanox-app.elf"
