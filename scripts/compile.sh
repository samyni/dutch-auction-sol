#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${OUT_DIR:-$ROOT/build}"
SOLC="${SOLC:-solc}"

if ! command -v "$SOLC" >/dev/null 2>&1; then
  echo "solc not found: $SOLC" >&2
  exit 127
fi

mkdir -p "$OUT"
"$SOLC" --version
"$SOLC" --bin --abi --optimize -o "$OUT" "$ROOT/DutchAuction.sol"
echo "artifacts written to $OUT"
