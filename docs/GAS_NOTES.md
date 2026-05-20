# Gas and storage notes

The auction keeps immutable pricing parameters in bytecode and only five mutable fields in storage.

## Storage layout

| Slot | Field | Type | Written when |
| --- | --- | --- | --- |
| 0 | `sold` | bool | `buy()` |
| 1 | `cancelled` | bool | `cancel()` |
| 2 | `buyer` | address | `buy()` |
| 3 | `paidPrice` | uint256 | `buy()` |
| 4 | `proceeds` | uint256 | `buy()`, `withdrawProceeds()` |

`item` and the pricing values are set once in the constructor. `seller` is immutable.

## Price math

`priceAt` uses one subtraction, one multiplication, one division, and one subtraction after clamping. The discount is rounded down, so the quoted price never falls below `floorPrice`.

## Custom errors

Reverts use custom errors instead of string reasons. `IncorrectPayment(uint256,uint256)` carries the sent and required values, which makes failed wallet simulations easier to diagnose.

## Batch views

`batchPriceAt` is read-only and intended for off-chain charts. Gas grows linearly with the timestamp array length; callers should keep batches small enough for their RPC provider.

## Operational notes

- `buy` requires exact payment; there is no change path.
- `withdrawProceeds` zeroes the balance before the transfer.
- `cancel` is blocked during `[startTime, endTime)`.
