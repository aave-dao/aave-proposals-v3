---
title: "Caps Rate Limiter Activation"
author: "LlamaRisk"
discussions: "https://governance.aave.com/t/arfc-dynamic-caps-oracle-rate-limiter/26219"
snapshot: "https://snapshot.box/#/s:aavedao.eth/proposal/0xd80bf15385e4f525108133bee1460b1907aabd1013b67821936fd52f3140793d"
---

> **DRAFT.** The parameters are Arbitrum Core's, with L_max ($15M) in tokens at Ethereum oracle prices. Still open: the forwarder address, the supply-cap-1 exclusions and the items marked TODO below.

## Simple Summary

Activates LlamaGuard Caps, the borrow rate limiter, on Aave V3 Ethereum Core. The payload registers a Raise agent and a Cut agent on the Aave-owned AgentHub, grants both and the caps borrow forwarder RISK_ADMIN, and lists every Ethereum Core reserve except GHO in the caps range validation module (TODO: other exclusions, see Exclusions).

## Motivation

A static borrow cap limits how much can be borrowed, not how fast. Its headroom is open to any borrower at any time, so an attacker holding bad collateral can draw all of it in one block. The rate limiter keeps each borrow cap one buffer above debt and refills that buffer at most once every 30 minutes. Everyday borrowing still has instant access to liquidity. A large draw has to wait for each refill, which gives the Protocol Guardian time to respond.

The ARFC passed Snapshot on 20 November 2026 with 371,959 votes for and none against. Arbitrum was the first market (TODO: AIP link). This AIP extends the rate limiter to Ethereum Core.

## Specification

The payload performs three groups of actions.

**1. Grant RISK_ADMIN.** `addRiskAdmin` on `AaveV3Ethereum.ACL_MANAGER` for `LLAMARISK_CAPS_RAISE_AGENT`, `LLAMARISK_CAPS_CUT_AGENT` and `LLAMARISK_CAPS_BORROW_FORWARDER`. The two agents are stock `AaveBorrowCapAgent` deployments. They delegatecall `AaveV3Ethereum.CONFIG_ENGINE`, and because delegatecall preserves the caller, the PoolConfigurator sees the agent when it calls `setBorrowCap`, so the role has to sit on the agent.

`LLAMARISK_CAPS_BORROW_FORWARDER` is the `CapsBorrowForwarder`. It lets the Risk Council Safe raise a borrow cap and borrow for a known large borrower in the same transaction, never above the module's hard maximum. It writes through the config engine as the agents do. Owner `GovernanceV3Ethereum.EXECUTOR_LVL_1`, caller the Risk Council Safe. Each raise adds at most 12 buffers of the asset, as on Arbitrum, at most once every 36 hours per asset, similar to the Risk Steward's borrow cap limits (at most +100% every 36 hours), though not identical: the forwarder counts in buffers of the asset, not a share of the cap. TODO: the forwarder is not deployed on Ethereum yet; the payload reverts until its address is set.

**2. Register the agents.** Both are registered on `MiscEthereum.AGENT_HUB` with `MiscEthereum.PROTOCOL_GUARDIAN` as agent admin, so either agent can be disabled without a governance cycle.

| Agent | Agent id | Reads updates from              | Update type            | Minimum delay | Expiration period |
| ----- | -------- | ------------------------------- | ---------------------- | ------------- | ----------------- |
| Raise | 7        | `LLAMARISK_CAPS_RISK_ORACLE`    | `BorrowCapUpdate_Core` | 30 minutes    | 1 minute          |
| Cut   | 8        | `LLAMARISK_CAPS_REDUCER_ORACLE` | `BorrowCapUpdate_Core` | none          | 1 minute          |

Both agents are permissioned, with `MiscEthereum.LLAMARISK_RISK_ORACLE_ROUTER` as their only sender, and read their markets from the agent (`isMarketsFromAgentEnabled`). This is the LlamaGuard Router the PT agents already use on Ethereum; the caps workflows get their own routes on it. Only a routed CRE report can execute them. A cut can't be bundled with a repay in the same transaction, and pausing the Router also stops a raise that is still pending in the RiskOracle. The short expiration limits how long a published raise stays applicable. Both settings follow from the Certora review (M-01 and L-04).

The AgentHub holds agents 0 to 6, so these registrations take ids 7 and 8. The workflow configs name these ids. If another registration lands first, the payload reverts instead of wiring the module to the wrong agents.

**3. Configure the range validation module.** `LLAMARISK_CAPS_RANGE_VALIDATION_MODULE` is owned by `GovernanceV3Ethereum.EXECUTOR_LVL_1`. The payload calls `setAgent` for agent 7 (raise) and agent 8 (cut), `setBounds` for the Risk Council limits, and `setRateLimitConfig` once per listed reserve. `setAgent` checks that each agent points to this AgentHub, this module and the Ethereum Core Pool.

| Reserve | Buffer      | Buffer ceiling | Buffer floor | Cut band | Hard maximum            | Borrow cap today |
| ------- | ----------- | -------------- | ------------ | -------- | ----------------------- | ---------------- |
| WETH    | 10% of debt | 10,248         | 410          | 10%      | borrow cap at execution | 1,950,000        |
| wstETH  | 10% of debt | 8,188          | 328          | 10%      | borrow cap at execution | 6,000            |
| WBTC    | 10% of debt | 312            | 13           | 10%      | borrow cap at execution | 1,000            |
| USDC    | 10% of debt | 15,001,040     | 600,042      | 10%      | borrow cap at execution | 2,900,000,000    |
| DAI     | 10% of debt | 15,006,572     | 600,263      | 10%      | borrow cap at execution | 119,000,000      |
| LINK    | 10% of debt | 2,052,854      | 82,115       | 10%      | borrow cap at execution | 300,000          |
| USDT    | 10% of debt | 15,008,404     | 600,337      | 10%      | borrow cap at execution | 2,100,000,000    |
| PYUSD   | 10% of debt | 14,996,295     | 599,852      | 10%      | borrow cap at execution | 9,000,000        |
| USDe    | 10% of debt | 15,008,404     | 600,337      | 10%      | borrow cap at execution | 13,000,000       |
| cbBTC   | 10% of debt | 312            | 13           | 10%      | borrow cap at execution | 250              |
| USDS    | 10% of debt | 15,001,058     | 600,043      | 10%      | borrow cap at execution | 9,000,000        |
| RLUSD   | 10% of debt | 14,999,895     | 599,996      | 10%      | borrow cap at execution | 9,000,000        |
| USDtb   | 10% of debt | 15,000,000     | 600,000      | 10%      | borrow cap at execution | 13,500,000       |
| EURC    | 10% of debt | 13,900,979     | 556,040      | 10%      | borrow cap at execution | 30,000,000       |
| USDG    | 10% of debt | 15,000,000     | 600,000      | 10%      | borrow cap at execution | 9,000,000        |
| cirBTC  | 10% of debt | 312            | 13           | 10%      | borrow cap at execution | 20               |

Amounts are in tokens. These 16 can be borrowed today (GHO, also borrowable, is left out, see Exclusions); wstETH has borrowing disabled but can be borrowed in eModes 22 and 26. The buffer ceiling is $15M in tokens at Aave oracle prices of 10 December 2026 (Ethereum block 26,600,644), rounded down, as on Arbitrum, and the floor is a 25th of the ceiling. The hard maximum is each reserve's borrow cap when the payload executes, and it stays fixed after that. A later Risk Steward raise above it is cut back unless a Risk Council hold is active; lifting it takes the Risk Council (up to 50% per day, within the limits below) or an AIP. The reverse also holds: a Risk Steward cut below debt plus one buffer is a new starting point, so the next raise can bring the cap back up to debt plus one buffer unless the hard maximum is lowered with it.

The other 51 reserves cannot be borrowed today: they are frozen, have borrowing disabled with no eMode allowing it, or have a borrow cap of 1. They are listed so that a reserve re-enabled later is already rate limited. Their hard maximum is their borrow cap today (1 for all but mUSD) until governance raises it with the re-enabling. AAVE, sUSDe and tETH have no borrow cap (0), and a `maxCap` of 0 retires the entry, so their hard maximum is set to 1, as Arbitrum did for AAVE. Same buffer share, cut band and buffer ceiling rule.

| Reserve             | Buffer ceiling | Buffer floor | Hard maximum            | Supply cap today |
| ------------------- | -------------- | ------------ | ----------------------- | ---------------- |
| AAVE                | 159,757        | 6,391        | 1 (no borrow cap today) | 1,000,000        |
| cbETH               | 8,941          | 358          | 1                       | 4,960            |
| rETH                | 8,704          | 349          | 1                       | 31,700           |
| LUSD                | 15,000,000     | 600,000      | 1                       | 1                |
| CRV                 | 114,550,493    | 4,582,020    | 1                       | 1                |
| MKR                 | 15,714         | 629          | 1                       | 1                |
| SNX                 | 126,879,347    | 5,075,174    | 1                       | 1                |
| BAL                 | 112,191,473    | 4,487,659    | 1                       | 1                |
| UNI                 | 3,898,782      | 155,952      | 1                       | 1                |
| LDO                 | 78,392,231     | 3,135,690    | 1                       | 1                |
| ENS                 | 5,271,712      | 210,869      | 1                       | 1                |
| 1INCH               | 306,537,275    | 12,261,491   | 1                       | 1                |
| FRAX                | 15,000,000     | 600,000      | 1                       | 1                |
| RPL                 | 8,651,516      | 346,061      | 1                       | 1                |
| sDAI                | 12,674,226     | 506,970      | 1                       | 1                |
| STG                 | 54,864,667     | 2,194,587    | 1                       | 1                |
| KNC                 | 107,142,857    | 4,285,715    | 1                       | 1                |
| FXS                 | 42,111,173     | 1,684,447    | 1                       | 1                |
| crvUSD              | 15,026,193     | 601,048      | 1                       | 1                |
| weETH               | 9,230          | 370          | 1                       | 1,500,000        |
| osETH               | 9,448          | 378          | 1                       | 123,000          |
| ETHx                | 9,289          | 372          | 1                       | 1                |
| sUSDe               | 11,885,813     | 475,433      | 1 (no borrow cap today) | 215,000,000      |
| tBTC                | 312            | 13           | 1                       | 1                |
| rsETH               | 9,434          | 378          | 1                       | 1                |
| LBTC                | 310            | 13           | 1                       | 2,270            |
| eBTC                | 311            | 13           | 1                       | 85               |
| PT-eUSDE-29MAY2025  | 15,008,404     | 600,337      | 1                       | 1                |
| PT-sUSDE-31JUL2025  | 15,008,404     | 600,337      | 1                       | 1                |
| PT-USDe-31JUL2025   | 15,008,404     | 600,337      | 1                       | 1                |
| PT-eUSDE-14AUG2025  | 15,008,404     | 600,337      | 1                       | 1                |
| eUSDe               | 15,008,404     | 600,337      | 1                       | 1                |
| FBTC                | 312            | 13           | 1                       | 1                |
| PT-sUSDE-25SEP2025  | 15,008,404     | 600,337      | 1                       | 1                |
| PT-USDe-25SEP2025   | 15,008,404     | 600,337      | 1                       | 1                |
| tETH                | 8,120          | 325          | 1 (no borrow cap today) | 1                |
| ezETH               | 9,391          | 376          | 1                       | 1                |
| XAUt                | 3,988          | 160          | 1                       | 20,000           |
| PT-sUSDE-27NOV2025  | 15,008,404     | 600,337      | 1                       | 1                |
| PT-USDe-27NOV2025   | 15,008,404     | 600,337      | 1                       | 1                |
| PT-USDe-5FEB2026    | 15,008,404     | 600,337      | 1                       | 1                |
| PT-sUSDE-5FEB2026   | 15,008,404     | 600,337      | 1                       | 1                |
| mUSD                | 15,000,000     | 600,000      | 900,000                 | 1,000,000        |
| syrupUSDT           | 12,976,014     | 519,041      | 1                       | 90,000,000       |
| PT-USDe-7MAY2026    | 15,008,404     | 600,337      | 1                       | 1                |
| PT-sUSDE-7MAY2026   | 15,008,404     | 600,337      | 1                       | 1                |
| PT-srUSDe-2APR2026  | 15,008,404     | 600,337      | 1                       | 1                |
| BTC.b               | 312            | 13           | 1                       | 30               |
| PT-srUSDe-25JUN2026 | 15,008,404     | 600,337      | 1                       | 1                |
| PT-USDG-28MAY2026   | 15,000,000     | 600,000      | 1                       | 1                |
| PT-srUSDe-22OCT2026 | 15,008,404     | 600,337      | 1                       | 1                |

A raise sets the cap to debt plus one buffer, at most once every 30 minutes per reserve. A cut brings the cap back to debt plus one buffer once headroom exceeds the buffer by more than the band.

| Risk Council limit (`setBounds`, borrow caps)                                  | Value |
| ------------------------------------------------------------------------------ | ----- |
| Max buffer share (`alphaBpsLimit`)                                             | 20%   |
| Max cut band (`cutBandBpsLimit`)                                               | 20%   |
| Max raise of a hard maximum or buffer ceiling, per cooldown (`maxIncreaseBps`) | 50%   |
| Cooldown between two such raises                                               | 1 day |

The Risk Council can lower any parameter, retire a reserve and hold off cuts for up to 24 hours. Only governance can list a reserve or change these limits.

**Exclusions.** GHO is left out. Its supply cap on Core is 1, and the module bounds a borrow cap by the supply cap, so a raise would stop at 1 and a cut could bring the GHO borrow cap down to its debt, blocking GHO borrowing. GHO's borrow cap is also managed by the GHO Aave Steward (`GhoEthereum.GHO_AAVE_CORE_STEWARD`), which holds RISK_ADMIN under the GHO Risk Council, so it stays with the GHO Steward.

TODO (R&D): the other reserves with a supply cap of 1 are listed in this draft and are still open:

- LUSD, CRV, MKR, SNX, BAL, UNI, LDO, ENS, 1INCH, FRAX, RPL, sDAI, STG, KNC, FXS, crvUSD, ETHx, tBTC, rsETH, PT-eUSDE-29MAY2025, PT-sUSDE-31JUL2025, PT-USDe-31JUL2025, PT-eUSDE-14AUG2025, eUSDe, FBTC, PT-sUSDE-25SEP2025, PT-USDe-25SEP2025, tETH, ezETH, PT-sUSDE-27NOV2025, PT-USDe-27NOV2025, PT-USDe-5FEB2026, PT-sUSDE-5FEB2026, PT-USDe-7MAY2026, PT-sUSDE-7MAY2026, PT-srUSDe-2APR2026, PT-srUSDe-25JUN2026, PT-USDG-28MAY2026, PT-srUSDe-22OCT2026 (39). All are frozen today, so listing them changes nothing now, but re-enabling one would also need its supply cap raised before the rate limiter can raise its borrow cap. TODO: list or leave out.

Supply caps are unchanged.

### Roles

| Role         | Holder                                      | Can                                                                     |
| ------------ | ------------------------------------------- | ----------------------------------------------------------------------- |
| Owner        | `GovernanceV3Ethereum.EXECUTOR_LVL_1`       | list reserves, set the Risk Council limits, replace the Risk Council    |
| Risk Council | Risk Council Safe (Aave Labs and LlamaRisk) | tune parameters within the limits, hold cuts, retire a reserve          |
| Agent admin  | `MiscEthereum.PROTOCOL_GUARDIAN`            | disable either agent, change the delay and the permissioned senders     |
| Operator     | `LLAMARISK_RISK_ORACLE_ADMIN_SAFE`          | own the Router and the RiskOracle, set the trigger and margin per asset |

Each part can be switched off on its own. The Protocol Guardian can disable either agent and, as the Router's guardian, pause the Router, which stops both agents (and the PT agents that share it). The operator can disable the Router route or one asset in the registry, and the Risk Council can retire a reserve, which hands its cap back to the Risk Stewards. A frozen or paused reserve never gets a raise.

No reserve configuration is changed by this payload. The snapshot diff is empty by design.

### Post-AIP activation

This payload does not deploy CRE workflows or register Router routes. The order around it:

1. Before the AIP: the deployer hands the caps RiskOracle to the admin Safe, which adds the `BorrowCapUpdate_Core` update type and authorizes the Router. TODO: pending at block 26,594,313.
2. The AIP executes.
3. The admin Safe sets up the parameter registry (market and every listed reserve): trigger (`triggerBps`), margin (`marginBps`, `minMarginTokens`), as on Arbitrum: a raise is due once headroom falls to 20% of the buffer, with a margin of 1% of the buffer and at least 1 token.
4. The raise workflow is deployed and its route added, throttle off. Its first runs are checked.
5. Only then the cut keeper is deployed and its route added. Its first run cuts every cap above debt plus one buffer.

### Expected caps after activation

The first keeper run cuts each cap that sits above debt plus one buffer and the band, down to debt plus one buffer. Estimates from variable debt at Ethereum block 26,600,677 (10 December 2026), in tokens; debt will have moved by execution. Where a cap stays, debt plus one buffer and the band already reach it.

| Reserve | Borrow cap today | Debt today    | Expected cap after the first cut |
| ------- | ---------------- | ------------- | -------------------------------- |
| WETH    | 1,950,000        | 1,864,976     | 1,875,224                        |
| wstETH  | 6,000            | 5,527         | 6,000 (no cut)                   |
| WBTC    | 1,000            | 705           | 775                              |
| USDC    | 2,900,000,000    | 2,496,765,110 | 2,511,766,150                    |
| DAI     | 119,000,000      | 83,631,525    | 91,994,677                       |
| LINK    | 300,000          | 233,631       | 300,000 (no cut)                 |
| USDT    | 2,100,000,000    | 1,871,822,213 | 1,886,830,617                    |
| PYUSD   | 9,000,000        | 4,232,987     | 4,832,839                        |
| USDe    | 13,000,000       | 7,398,564     | 8,138,420                        |
| cbBTC   | 250              | 98            | 111                              |
| USDS    | 9,000,000        | 474,562       | 1,074,605                        |
| RLUSD   | 9,000,000        | 1,341,757     | 1,941,753                        |
| USDtb   | 13,500,000       | 7,086,637     | 7,795,300                        |
| EURC    | 30,000,000       | 23,644,592    | 26,009,051                       |
| USDG    | 9,000,000        | 1,408,354     | 2,008,354                        |
| cirBTC  | 20               | 1             | 14                               |

## Deployed Contracts

- `LLAMARISK_RISK_ORACLE_ADMIN_SAFE`: [0x1a0267E9E5929a5914Ae9DbBf23Bc07B14365471](https://etherscan.io/address/0x1a0267E9E5929a5914Ae9DbBf23Bc07B14365471)
- `LLAMARISK_CAPS_RISK_ORACLE`: [0x1dc77289a6f6A03419d6773047A479b1A42dfE41](https://etherscan.io/address/0x1dc77289a6f6A03419d6773047A479b1A42dfE41)
- `LLAMARISK_RISK_ORACLE_ROUTER`: [0x1D85000D54ea1185C43E4f2b32833524d3cF3507](https://etherscan.io/address/0x1D85000D54ea1185C43E4f2b32833524d3cF3507) (the PT Router, reused)
- `LLAMARISK_CAPS_PARAMETER_REGISTRY`: [0xf2482741fD460ED5177eF252B0BD33641D721019](https://etherscan.io/address/0xf2482741fD460ED5177eF252B0BD33641D721019)
- `LLAMARISK_CAPS_RANGE_VALIDATION_MODULE`: [0x0668c12F4B50FFb124CCB0aDD2f3C0E5097fEEcE](https://etherscan.io/address/0x0668c12F4B50FFb124CCB0aDD2f3C0E5097fEEcE)
- `LLAMARISK_CAPS_REDUCER_ORACLE`: [0x4523904BC22C54468C9D5622705Bf507a8cd3420](https://etherscan.io/address/0x4523904BC22C54468C9D5622705Bf507a8cd3420)
- `LLAMARISK_CAPS_RAISE_AGENT`: [0xC85f0960d56C4634F3BE6dd3630533995210ce32](https://etherscan.io/address/0xC85f0960d56C4634F3BE6dd3630533995210ce32)
- `LLAMARISK_CAPS_CUT_AGENT`: [0x6e73d99Ff60384771e04091Eb9d16C165FD5cf17](https://etherscan.io/address/0x6e73d99Ff60384771e04091Eb9d16C165FD5cf17)
- `LLAMARISK_CAPS_BORROW_FORWARDER`: TODO (not deployed yet)
- `CHAINLINK_CRE_FORWARDER`: [0x0b93082D9b3C7C97fAcd250082899BAcf3af3885](https://etherscan.io/address/0x0b93082D9b3C7C97fAcd250082899BAcf3af3885)

The admin Safe and the Router are already in the address book as `MiscEthereum` keys. The `LLAMARISK_CAPS_*` contracts are pinned in an `EthereumLlamaGuardCaps` library in the payload under the key names they take in `MiscEthereum`. TODO: read them from `MiscEthereum` once the address book release ships, and confirm they are verified on Etherscan.

The payload references the agents, the borrow forwarder, the RiskOracle, the reducer oracle, the Router and the range validation module directly. The other contracts are listed to make the full write path easier to review.

Existing Aave contracts referenced, all from the address book:

- AgentHub: `MiscEthereum.AGENT_HUB`
- ACL manager: `AaveV3Ethereum.ACL_MANAGER`
- Config engine: `AaveV3Ethereum.CONFIG_ENGINE`
- Pool: `AaveV3Ethereum.POOL`
- Agent admin: `MiscEthereum.PROTOCOL_GUARDIAN`
- Risk Council: `AaveV3Ethereum.RISK_COUNCIL`
- Owner of the AgentHub, the range validation module, the borrow forwarder and the parameter registry: `GovernanceV3Ethereum.EXECUTOR_LVL_1`

### Contract source

The agents are stock `AaveBorrowCapAgent` deployments from [aave-dao/aave-risk-agents](https://github.com/aave-dao/aave-risk-agents). The range validation module, reducer oracle and parameter registry are from [llama-risk/llamaguard-contracts](https://github.com/llama-risk/llamaguard-contracts) at TODO (commit of the Ethereum deployment), audited by Certora. The tests check that every contract has bytecode and that its immutable AgentHub, module and Pool wiring matches what this payload registers.

## Disclaimer

This proposal was independently prepared by LlamaRisk. LlamaRisk develops and operates LlamaGuard, the product family this proposal would deploy on Aave. LlamaRisk received no compensation from Aave or from any protocol named in it for preparing this document. LlamaRisk is a DeFi risk-advisory and risk-infrastructure provider. It is not a custodian, broker, dealer, exchange, investment manager, or auditor. The information provided should not be construed as an endorsement of the proposal or of LlamaRisk by Aave Governance, the Risk Stewards, Chainlink Labs, or Chainlink.

Nothing here is legal, financial, tax, regulatory, or investment advice. Nothing is a recommendation for any reader to supply to, borrow from, use, or avoid Aave or any other protocol or asset. The analysis addresses protocol design in general; it is not tailored to any reader's circumstances. Readers should conduct their own research and consult qualified advisers before acting.

A rate limit reduces how quickly liquidity can leave a protocol. It does not prevent, detect, or fully contain an exploit, a drain, an oracle failure, or a governance attack. No configuration of borrow caps removes smart-contract, oracle, liquidity, depeg, or total-loss risk. References to audited code describe audits completed at a point in time against the versions reviewed. Audits reduce but do not eliminate risk.

To the maximum extent permitted by law, this document and the materials and outputs it describes are provided "AS IS" and "AS AVAILABLE", without warranties of any kind, express or implied, including as to accuracy, completeness, timeliness, availability, security, or fitness for a particular purpose. No LlamaRisk party is liable, to the maximum extent permitted by law, for any loss or damage, direct or consequential, arising from use of or reliance on this document, any implementation of it, or any LlamaGuard output. LlamaRisk's public LlamaGuard disclaimer at [https://www.llamarisk.com/llamaguard](https://www.llamarisk.com/llamaguard) governs the position of parties outside any signed services agreement. It prevails over anything inconsistent here.

## References

- Implementation: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261209_AaveV3Ethereum_CapsRateLimiterActivation/AaveV3Ethereum_CapsRateLimiterActivation_20261209.sol) (TODO: pin to a commit)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261209_AaveV3Ethereum_CapsRateLimiterActivation/AaveV3Ethereum_CapsRateLimiterActivation_20261209.t.sol) (TODO: pin to a commit)
- [Snapshot](https://snapshot.box/#/s:aavedao.eth/proposal/0xd80bf15385e4f525108133bee1460b1907aabd1013b67821936fd52f3140793d)
- [Discussion](https://governance.aave.com/t/arfc-dynamic-caps-oracle-rate-limiter/26219)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
