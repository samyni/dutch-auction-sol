# Price examples

Assume `startPrice = 2 ether`, `floorPrice = 0.5 ether`, and `duration = 24 hours`.

| Elapsed time | Price |
| --- | --- |
| 0 hours | 2 ether |
| 6 hours | 1.625 ether |
| 12 hours | 1.25 ether |
| 18 hours | 0.875 ether |
| 24 hours | 0.5 ether |

The contract rounds the discount down, so a quote may sit one wei above the exact linear value. `priceAt` clamps timestamps before `startTime` to `startPrice` and timestamps after `endTime` to `floorPrice`.
