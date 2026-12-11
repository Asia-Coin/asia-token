# Internal code review of ASIACOIN

Reviewed: December 2026, by the ASIA team. **This is not a third-party audit.**

The contract has no privileged roles, so the main risks for holders (dilution, frozen funds, changed code) do not exist. The points below are minor and are typical of ERC-20 tokens written in 2021.

| # | Finding | Impact | Status |
| --- | --- | --- | --- |
| 1 | No mint, owner, pause, blacklist or upgrade functions | Positive: supply is fixed and balances cannot be frozen or changed by anyone | By design |
| 2 | Standard ERC-20 `approve` race: if a spender's allowance is changed from N to M, the spender can front-run and spend N + M | Low. Common to most ERC-20 tokens | Wallets and dapps should set the allowance to 0 before changing it |
| 3 | `transfer` and `transferFrom` do not block the zero address | Tokens sent to `0x0` are lost. Same effect as a burn | Accepted; cannot be changed |
| 4 | `Transfer` and `Approval` events are declared in both `IERC20` and `ASIACOIN` | None: the signatures are identical, so emitted logs are standard | Cosmetic |
| 5 | Comment `// 1 Million` next to `totalSupply_ = 100000000e18` | None: the value is 100,000,000; only the comment is wrong | Cosmetic |
| 6 | `SafeMath` uses `assert`, which on solc 0.5 uses all remaining gas when it fails | None in practice: every `sub` is preceded by a `require` check, so the `assert` cannot fail | Accepted |
| 7 | Compiled with solc 0.5.15, for which Etherscan lists known compiler bugs | The contract uses only mappings, integer arithmetic and events. A third-party audit should confirm none of the listed bugs apply | Open: for the audit |

The deployed code cannot be changed, so none of these can be "fixed". They are documented so that integrators know what to expect.
