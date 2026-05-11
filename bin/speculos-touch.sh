#!/usr/bin/env bash

set -euo pipefail

if [[ $# -lt 2 || $# -gt 4 ]]; then
  echo "Usage: $0 <api-port> <x> <y> [action]" >&2
  echo "Example: $0 5001 240 520 press-and-release" >&2
  exit 1
fi

API_PORT="$1"
X="$2"
Y="$3"
ACTION="${4:-press-and-release}"

curl -sS \
  -X POST "http://localhost:${API_PORT}/finger" \
  -H 'Content-Type: application/json' \
  -d "{\"action\":\"${ACTION}\",\"x\":${X},\"y\":${Y}}"

echo
