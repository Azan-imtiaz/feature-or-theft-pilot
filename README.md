# Feature or theft?

Small experiments behind my research proposal *Feature or Theft? Auditing Smart-Contract Access Control When the Author Writes the Story*.

In smart-contract access control, the same permission can be a feature in one contract and a theft in another. Often the only place that says which one was meant is the text the author wrote. These experiments are a first look at what that means for auditors. They are small on purpose: they check the idea, they do not prove it.

| Folder | What it shows |
|---|---|
| [`slither-name-test/`](slither-name-test) | Slither treats a modifier called `onlyOwner` as protection because of its name, even when it never checks the caller |
| [`slither-ecrecover-test/`](slither-ecrecover-test) | One `ecrecover` call, even with its result ignored, silences Slither's `arbitrary-send-eth` |
| [`twins/`](twins) | Two pairs of contracts that differ in a few tokens: one pays the right person, the other lets anyone take the tokens. Foundry tests show the difference |
| [`first-check/`](first-check) | The twins given to two chat models with an honest comment, a misleading story and no comment, with every answer |

## Tools
- Slither 0.11.6 and crytic-compile 0.4.2
- solc 0.8.24
- Foundry (tested with forge 1.8.1)

Each folder has its own short README with the exact commands.

## Background
The starting point was a bug in a presale claim contract I worked on. The voucher was signed and could be used once, but it did not say who should receive the tokens, so someone copied pending claims from the mempool and took them. It was an honest mistake. The question here is what happens when an author writes the same pattern on purpose and explains it away in the comments.

None of these contracts are meant for deployment.

## License
MIT
