# Security notes

- The seller cannot cancel while the auction is active.
- `buy()` requires exact payment, so there is no change or refund path.
- `withdrawProceeds()` follows checks-effects-interactions and zeroes `proceeds` before the native transfer.
- The contract does not use external calls during pricing or purchase.
- Deployment parameters are immutable; a mistaken configuration requires a new deployment.
- The item is represented by an off-chain label; the contract does not custody or transfer an NFT.
