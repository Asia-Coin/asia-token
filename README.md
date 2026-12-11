# ASIA token contract

Source code, tests and an on-chain check for **ASIA (Asia Coin)**, an ERC-20 token on Ethereum.

| | |
| --- | --- |
| Contract | [`0xf519381791c03dd7666c142d4e49fd94d3536011`](https://etherscan.io/token/0xf519381791c03dd7666c142d4e49fd94d3536011) |
| Network | Ethereum mainnet |
| Name / symbol | ASIA COIN / ASIA |
| Decimals | 18 |
| Total supply | 100,000,000 ASIA, fixed |
| Compiler | solc 0.5.15, optimizer on, 200 runs |
| Verified on Etherscan | 2021-04-20, exact match |

## What the contract can and cannot do

The contract is about 90 lines. It is a plain ERC-20 with these properties, each covered by a test in [`test/ASIACOIN.t.sol`](test/ASIACOIN.t.sol):

- The whole 100,000,000 ASIA supply was created once, in the constructor, and sent to the deployer.
- There is **no mint function**. The supply can never grow.
- There is **no owner, admin, pause, blacklist or upgrade function**. Nobody, including the team, can freeze, seize or change balances, or change the code.
- There is **no burn function**. ASIA is burned by sending it to an address nobody controls. `totalSupply()` keeps returning 100,000,000, so circulating supply has to subtract burned and team-held balances. That calculation lives in the [asia-supply](https://github.com/asia-coin/asia-supply) repo.

## Files

| Path | What it is |
| --- | --- |
| [`src/ASIACOIN.sol`](src/ASIACOIN.sol) | The source exactly as verified on Etherscan, unchanged (the header comment is Etherscan's) |
| [`test/ASIACOIN.t.sol`](test/ASIACOIN.t.sol) | Foundry tests: metadata, fixed supply, no privileged functions, transfers, allowances, burns, fuzzing |
| [`script/verify-onchain.sh`](script/verify-onchain.sh) | Compiles the source and checks it matches the bytecode running on mainnet |
| [`REVIEW.md`](REVIEW.md) | Notes from our own code review, including known limitations |
| [`DEPLOYMENTS.md`](DEPLOYMENTS.md) | Addresses on every chain, including legacy bridged copies |

## Run it yourself

Requires [Foundry](https://book.getfoundry.sh/getting-started/installation).

```sh
git clone --recurse-submodules <this repo>
cd asia-token
forge test
ETH_RPC_URL=<any Ethereum mainnet RPC> script/verify-onchain.sh
```

CI runs both on every push.

## Security and audits

ASIA has **not had a third-party security audit**. The CertiK Skynet score shown on CoinMarketCap is an automated rating, not an audit. Our own review is in [REVIEW.md](REVIEW.md). To report a security issue, see [SECURITY.md](SECURITY.md).

## Where ASIA is used

- [AsiaX](https://asiax.live): perpetuals aggregator and swap-price comparison
- [Fundex Trading](https://fundex.trading): accepts ASIA as payment for evaluations, with an extra 10% discount

## License

The tests and scripts in this repo are MIT licensed. `src/ASIACOIN.sol` is published here as deployed, for reference.
