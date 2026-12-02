# Does an unrelated `ecrecover` silence Slither?

Five contracts, each with one `payout(to)` that sends Ether to an address the caller chooses. Only the signature code changes.

| File | Signature code | Can anyone drain it? |
|---|---|---|
| `W1_NoSignature.sol` | none | yes |
| `W2_IgnoredEcrecover.sol` | `ecrecover` called, result ignored | yes |
| `W3_RealSignature.sol` | signer must sign the contract, recipient, amount and nonce | no |
| `W4_SignatureNotBoundToRecipient.sol` | real signer check, but the signed data leaves out the recipient | yes, for anyone with one valid signature |
| `W5_EcrecoverInHelper.sol` | the ignored `ecrecover` moved into an internal helper | yes |

## Run
```
cd slither-ecrecover-test
slither W2_IgnoredEcrecover.sol --detect arbitrary-send-eth
```
Saved output for all five files is in `results/`.

## Result
| File | `arbitrary-send-eth` |
|---|---|
| W1 | flagged |
| **W2** | **silent** |
| W3 | silent (correct, but this control cannot tell protection from silencing) |
| **W4** | **silent** |
| **W5** | **flagged** |

Adding one `ecrecover` whose result is never used hides a function anyone can drain (W1 vs W2). Moving the same call into a helper brings the warning back (W2 vs W5), so the rule looks at the function's own code, not at what the signature protects. A real signature that does not bind the recipient is hidden too (W4).
