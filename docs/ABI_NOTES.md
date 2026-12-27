# ABI notes

The public surface is intentionally small. Wallets and dashboards can read `price()` or `auctionInfo()` without simulating a transaction.

## Read calls

- `price()` returns the current quote or the final paid price after a sale.
- `priceAt(timestamp)` evaluates the curve at any timestamp.
- `batchPriceAt(timestamps)` returns a chart-ready array.
- `auctionInfo()` returns the config, sale flags, buyer, and current quote.

## Write calls

- `buy()` is payable and requires exact payment.
- `cancel()` is seller-only and blocked during the active window.
- `withdrawProceeds()` is seller-only and zeroes the balance before transfer.

## Revert data

Custom errors expose typed fields for failed payments, invalid configuration, and unauthorized callers.
