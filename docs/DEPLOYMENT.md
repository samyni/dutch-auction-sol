# Deployment checklist

## Before deploying

- Confirm `startPrice > floorPrice`.
- Confirm `duration > 0`.
- Confirm `startTime` is in the future or intentionally immediate.
- Decide the seller address; proceeds are sent there.

## Deploy

1. Compile with `scripts/compile.sh`.
2. Deploy `DutchAuction` with seller, item label, start price, floor price, start time, and duration.
3. Record the deployed address and constructor arguments in the release notes.
4. Verify the ABI matches `build/DutchAuction.abi`.

## After deploying

- Read `auctionInfo()` and compare the config with the deployment inputs.
- Read `price()` at the start time and near the end time.
- Confirm `cancel()` reverts during the active window for the seller.
- Confirm a non-seller cannot call `cancel()` or `withdrawProceeds()`.

## Buyer flow

1. Read `price()`.
2. Send exactly that value to `buy()`.
3. Confirm `ItemSold` and `auctionInfo()`.

## Seller flow

1. Wait for a sale.
2. Call `withdrawProceeds()`.
3. Confirm `ProceedsWithdrawn`.

## Failure handling

- If deployment parameters are wrong, deploy a new instance; the constructor is immutable.
- If the item is unsold after `endTime`, the seller may cancel and reuse the listing off-chain.
