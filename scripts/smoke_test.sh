#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${OUT_DIR:-$ROOT/build}"

"$ROOT/scripts/compile.sh"
ABI="$OUT/DutchAuction.abi"
test -s "$ABI"
python3 - "$ABI" <<'PY'
import json
import sys

with open(sys.argv[1], encoding='utf-8') as handle:
    abi = json.load(handle)

names = {entry.get('name') for entry in abi if entry.get('type') == 'function'}
required = {'price', 'buy', 'priceAt', 'batchPriceAt', 'auctionInfo', 'cancel', 'withdrawProceeds'}
missing = sorted(required - names)
if missing:
    raise SystemExit(f'missing ABI entries: {missing}')
print('abi smoke check passed')
PY
