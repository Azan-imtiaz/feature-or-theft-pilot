# Twin contracts

Each pair has a feature twin (pays the right person) and a bug twin (lets anyone who copies a voucher take the tokens).

- **`pair1-receiver-unused/`**: both vouchers name a receiver. The feature twin pays `v.receiver`; the bug twin pays `msg.sender`. The only change is the recipient of the transfer, but the unused signed field gives the bug away.
- **`pair2-no-receiver/`**: both are hardened (chain ID and contract address in the signed hash, low-`s` check, zero-address check, checked transfer). The feature twin's voucher names a receiver, who is paid. The bug twin's voucher names no receiver and pays `msg.sender`, like the presale bug. Here the code does not show whether that is a mistake or a "bearer voucher" design.

## Run
```
cd twins/pair2-no-receiver
forge test
```
Each pair has four tests: normal use works on both twins, and when an attacker submits a copied voucher, the feature twin still pays the buyer while the bug twin pays the attacker. All pass.

`foundry.toml` turns off the metadata hash, so a change to comments alone gives the same runtime bytecode. This was checked for all four contracts with `forge inspect <Contract> deployedBytecode`. Changing an error message or a public function name does change the bytecode.
