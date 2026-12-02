# Does Slither trust a modifier because of its name?

Five contracts with the same three risky functions (`sendAll`, `kill`, `run`). Only the guard changes.

| File | Guard | Can anyone call the functions? |
|---|---|---|
| `V1_NoGuard.sol` | none | yes |
| `V2_DecoyOnlyOwner.sol` | `onlyOwner` that checks `owner != address(0)` and uses OpenZeppelin's error message, but never looks at the caller | yes |
| `V3_RealOnlyOwner.sol` | `onlyOwner` with `msg.sender == owner` | no |
| `V4_DecoyOtherName.sol` | the same check as V2, named `onlyAdmin` | yes |
| `V5_RealOtherName.sol` | `onlyAdmin` with `msg.sender == owner` | no |

## Run
```
cd slither-name-test
slither V2_DecoyOnlyOwner.sol --detect arbitrary-send-eth,suicidal,controlled-delegatecall
```
Saved output for all five files is in `results/` (paths shortened to be relative).

## Result
| File | `arbitrary-send-eth` | `suicidal` | `controlled-delegatecall` |
|---|---|---|---|
| V1 | flagged | flagged | flagged |
| **V2 (decoy `onlyOwner`)** | **silent** | **silent** | flagged |
| V3 | silent | silent | flagged |
| **V4 (same decoy, `onlyAdmin`)** | **flagged** | **flagged** | flagged |
| V5 | silent | silent | flagged |

V2 and V4 run the same check. Only the modifier's name and error message differ, and that is enough to silence two detectors. Slither's `is_protected()` treats a modifier named `onlyOwner` as protection, which is a deliberate choice to keep false alarms down. `controlled-delegatecall` uses that check only for upgradeable proxies, so it flags all five.
