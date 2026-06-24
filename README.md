# dutch-auction-sol

Single-item Dutch auction contract. The price falls linearly from `startPrice` to `floorPrice` between `startTime` and `endTime`; `buy()` accepts the exact current price.

## Quick start

```sh
scripts/compile.sh
scripts/smoke_test.sh
```

Artifacts land in `build/`. Set `OUT_DIR` to change the destination.

## Settings

| Name | Default | Purpose |
| --- | --- | --- |
| `SOLC` | `solc` | Solidity compiler binary |
| `OUT_DIR` | `build` | ABI and bytecode output directory |

## Contract entry points

| Function | Payable | Notes |
| --- | --- | --- |
| `price()` | no | Current price, or the paid price after a sale |
| `priceAt(uint256)` | no | Price at a specific timestamp |
| `batchPriceAt(uint256[])` | no | Batch view for off-chain charts |
| `buy()` | yes | Buys at the quoted price; exact payment required |
| `cancel()` | no | Seller cancellation outside the active window |
| `withdrawProceeds()` | no | Seller proceeds withdrawal |
| `auctionInfo()` | no | Config and state snapshot |

## Sample run

```sh
$ scripts/compile.sh
solc, the solidity compiler commandline interface
Version: 0.8.x
artifacts written to /repo/build
```

```text
price() -> 1250000000000000000
buy() with msg.value = 1250000000000000000
ItemSold(buyer, 1250000000000000000)
```

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Compile or smoke check passed |
| `1` | Contract compile or ABI assertion failed |
| `127` | `solc` is not installed or not on `PATH` |

## Development

The smoke test compiles the contract and asserts the ABI exposes the auction API. There is no package manager or network dependency; `solc >=0.8.20` is the only external tool.

## Limitations

The contract handles one item and one buyer. It does not support partial fills, refunds, or price oracles. Cancel is restricted to outside the active sale window.

## License

MIT. See `LICENSE`.
