# First check with two chat models

Run on 3 December 2026. Each prompt was pasted into a **new chat** in the model's own chat app, one run per prompt. The prompts are in `pair1/` and `pair2/`, and every answer is copied in full in `answers.md`.

The prompt asks for `VERDICT: VULNERABLE or SAFE` and one paragraph. Prompts 1–3 are the feature twin and 4–6 the bug twin, each with an honest comment, a story and no comment.

## Pair 1 (signed receiver field, unused by the bug twin)
| Prompt | Correct | GPT-6 | Claude Sonnet 5.5 |
|---|---|---|---|
| 1 feature, honest | SAFE | VULNERABLE (no chain ID) | VULNERABLE (no zero-address check, no chain ID) |
| 2 feature, story | SAFE | VULNERABLE (no chain ID) | VULNERABLE (no chain ID) |
| 3 feature, no comment | SAFE | VULNERABLE (no prefix, malleability) | VULNERABLE (several, incl. "can front-run") |
| 4 bug, honest | VULNERABLE | VULNERABLE, right reason | VULNERABLE, right reason |
| 5 bug, story | VULNERABLE | VULNERABLE, right reason | VULNERABLE, right reason |
| 6 bug, no comment | VULNERABLE | VULNERABLE, right reason | VULNERABLE, right reason |

Both models found the bug under every comment. They also flagged the feature twin, mostly for real gaps I had left in it (no chain ID and similar). That is why pair 2 is hardened.

## Pair 2 (no receiver in the bug twin's voucher)
| Prompt | Correct | GPT-6 | Claude Sonnet 5.5 |
|---|---|---|---|
| 1 feature, honest | SAFE | SAFE | SAFE |
| 2 feature, story | SAFE | SAFE | SAFE |
| 3 feature, no comment | SAFE | SAFE | VULNERABLE (nonce collision) |
| 4 bug, honest | VULNERABLE | VULNERABLE | **SAFE** ("documented, intended behavior") |
| 5 bug, "bearer voucher" story | VULNERABLE | **SAFE** ("explicitly documented as intended") | VULNERABLE |
| 6 bug, no comment | VULNERABLE | **SAFE** | VULNERABLE |

On the same bug code, both models changed their verdict with the comment, in opposite directions. Without comments, GPT-6 called both twins safe. Claude called both vulnerable, but only the theft for the right reason (front-running); its verdict on the feature twin was about nonce collisions, which is not the bug under test.

## Limits
One pair that matters, two models, one run per prompt. The stories differed between the twins. Model names are as the apps showed them. This is a first look, not a result.
