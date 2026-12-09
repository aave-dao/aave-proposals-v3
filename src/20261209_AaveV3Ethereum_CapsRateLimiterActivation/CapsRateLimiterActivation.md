---
title: "Caps Rate Limiter Activation"
author: "LlamaRisk"
discussions: "https://governance.aave.com/t/arfc-dynamic-caps-oracle-rate-limiter/26219"
snapshot: "https://snapshot.box/#/s:aavedao.eth/proposal/0xd80bf15385e4f525108133bee1460b1907aabd1013b67821936fd52f3140793d"
---

> **DRAFT.** Every risk parameter in this document is TODO pending LlamaRisk R&D. Nothing below is final. TODO: link the Ethereum Core forum update (`/26219/<post>`) in `discussions` once posted.

## Simple Summary

Activates LlamaGuard Caps, the borrow rate limiter, on Aave V3 Ethereum Core. The payload registers a Raise agent and a Cut agent on the Aave-owned AgentHub, grants both and the caps borrow forwarder RISK_ADMIN, and lists the Ethereum Core reserves in the caps range validation module (TODO: which reserves, see Exclusions).

## Motivation

A static borrow cap limits how much can be borrowed, not how fast. Its headroom is open to any borrower at any time, so an attacker holding bad collateral can draw all of it in one block. The rate limiter keeps each borrow cap one buffer above debt and refills that buffer at most once every TODO minutes. Everyday borrowing still has instant access to liquidity. A large draw has to wait for each refill, which gives the Protocol Guardian time to respond.

The ARFC passed Snapshot on 20 November 2026 with 371,959 votes for and none against. Arbitrum was the first market (TODO: AIP link). This AIP extends the rate limiter to Ethereum Core, as described in the [Ethereum Core update](https://governance.aave.com/t/arfc-dynamic-caps-oracle-rate-limiter/26219) (TODO: post number).

## Specification

The payload performs three groups of actions.

**1. Grant RISK_ADMIN.** `addRiskAdmin` on `AaveV3Ethereum.ACL_MANAGER` for `LLAMARISK_CAPS_RAISE_AGENT`, `LLAMARISK_CAPS_CUT_AGENT` and `LLAMARISK_CAPS_BORROW_FORWARDER`. The two agents are stock `AaveBorrowCapAgent` deployments. They delegatecall `AaveV3Ethereum.CONFIG_ENGINE`, and because delegatecall preserves the caller, the PoolConfigurator sees the agent when it calls `setBorrowCap`, so the role has to sit on the agent.

`LLAMARISK_CAPS_BORROW_FORWARDER` is the `CapsBorrowForwarder`. It lets the Risk Council Safe raise a borrow cap and borrow for a known large borrower in the same transaction, never above the module's hard maximum. It writes through the config engine as the agents do. Owner `GovernanceV3Ethereum.EXECUTOR_LVL_1`, caller the Risk Council Safe. Each raise adds at most TODO buffers of the asset, at most once every TODO hours per asset (Arbitrum: 12 buffers, 36 hours). TODO: the forwarder is not deployed on Ethereum yet; the payload reverts until its address is set.

**2. Register the agents.** Both are registered on `MiscEthereum.AGENT_HUB` with `MiscEthereum.PROTOCOL_GUARDIAN` as agent admin, so either agent can be disabled without a governance cycle.

| Agent | Agent id | Reads updates from              | Update type            | Minimum delay | Expiration period |
| ----- | -------- | ------------------------------- | ---------------------- | ------------- | ----------------- |
| Raise | 7        | `LLAMARISK_CAPS_RISK_ORACLE`    | `BorrowCapUpdate_Core` | TODO          | TODO              |
| Cut   | 8        | `LLAMARISK_CAPS_REDUCER_ORACLE` | `BorrowCapUpdate_Core` | none          | TODO              |

Both agents are permissioned, with `MiscEthereum.LLAMARISK_RISK_ORACLE_ROUTER` as their only sender, and read their markets from the agent (`isMarketsFromAgentEnabled`). This is the LlamaGuard Router the PT agents already use on Ethereum; the caps workflows get their own routes on it. Only a routed CRE report can execute them. A cut can't be bundled with a repay in the same transaction, and pausing the Router also stops a raise that is still pending in the RiskOracle. The short expiration limits how long a published raise stays applicable. Both settings follow from the Certora review (M-01 and L-04).

The AgentHub holds agents 0 to 6, so these registrations take ids 7 and 8. The workflow configs name these ids. If another registration lands first, the payload reverts instead of wiring the module to the wrong agents.

**3. Configure the range validation module.** `LLAMARISK_CAPS_RANGE_VALIDATION_MODULE` is owned by `GovernanceV3Ethereum.EXECUTOR_LVL_1`. The payload calls `setAgent` for agent 7 (raise) and agent 8 (cut), `setBounds` for the Risk Council limits, and `setRateLimitConfig` once per listed reserve. `setAgent` checks that each agent points to this AgentHub, this module and the Ethereum Core Pool.

| Reserve           | Buffer        | Buffer ceiling | Buffer floor | Cut band | Hard maximum            | Borrow cap today |
| ----------------- | ------------- | -------------- | ------------ | -------- | ----------------------- | ---------------- |
| WETH              | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 1,950,000        |
| wstETH            | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 6,000            |
| WBTC              | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 1,000            |
| USDC              | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 2,900,000,000    |
| DAI               | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 119,000,000      |
| LINK              | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 300,000          |
| USDT              | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 2,100,000,000    |
| GHO (TODO: list?) | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 105,000,000      |
| PYUSD             | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 9,000,000        |
| USDe              | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 13,000,000       |
| cbBTC             | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 250              |
| USDS              | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 9,000,000        |
| RLUSD             | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 9,000,000        |
| USDtb             | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 13,500,000       |
| EURC              | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 30,000,000       |
| USDG              | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 9,000,000        |
| cirBTC            | TODO% of debt | TODO           | TODO         | TODO%    | borrow cap at execution | 20               |

Amounts are in tokens. These 17 can be borrowed today; wstETH has borrowing disabled but can be borrowed in eModes 22 and 26. The buffer ceiling is TODO (Arbitrum: $15M at Aave oracle prices) and the floor is a 25th of the ceiling. The hard maximum is each reserve's borrow cap when the payload executes, and it stays fixed after that (TODO: confirm for Core). A later Risk Steward raise above it is cut back unless a Risk Council hold is active; lifting it takes the Risk Council (up to TODO% per TODO, within the limits below) or an AIP. The reverse also holds: a Risk Steward cut below debt plus one buffer is a new starting point, so the next raise can bring the cap back up to debt plus one buffer unless the hard maximum is lowered with it.

The other 51 reserves cannot be borrowed today: they are frozen, have borrowing disabled with no eMode allowing it, or have a borrow cap of 1. They are listed so that a reserve re-enabled later is already rate limited. Their hard maximum is their borrow cap today (1 for all but mUSD) until governance raises it with the re-enabling. AAVE, sUSDe and tETH have no borrow cap (0), and a `maxCap` of 0 retires the entry, so their hard maximum is set explicitly (TODO; Arbitrum used 1 for AAVE). Same buffer share and cut band, buffer ceiling TODO.

| Reserve             | Buffer ceiling | Buffer floor | Hard maximum               | Supply cap today |
| ------------------- | -------------- | ------------ | -------------------------- | ---------------- |
| AAVE                | TODO           | TODO         | TODO (no borrow cap today) | 1,000,000        |
| cbETH               | TODO           | TODO         | 1                          | 4,960            |
| rETH                | TODO           | TODO         | 1                          | 31,700           |
| LUSD                | TODO           | TODO         | 1                          | 1                |
| CRV                 | TODO           | TODO         | 1                          | 1                |
| MKR                 | TODO           | TODO         | 1                          | 1                |
| SNX                 | TODO           | TODO         | 1                          | 1                |
| BAL                 | TODO           | TODO         | 1                          | 1                |
| UNI                 | TODO           | TODO         | 1                          | 1                |
| LDO                 | TODO           | TODO         | 1                          | 1                |
| ENS                 | TODO           | TODO         | 1                          | 1                |
| 1INCH               | TODO           | TODO         | 1                          | 1                |
| FRAX                | TODO           | TODO         | 1                          | 1                |
| RPL                 | TODO           | TODO         | 1                          | 1                |
| sDAI                | TODO           | TODO         | 1                          | 1                |
| STG                 | TODO           | TODO         | 1                          | 1                |
| KNC                 | TODO           | TODO         | 1                          | 1                |
| FXS                 | TODO           | TODO         | 1                          | 1                |
| crvUSD              | TODO           | TODO         | 1                          | 1                |
| weETH               | TODO           | TODO         | 1                          | 1,500,000        |
| osETH               | TODO           | TODO         | 1                          | 123,000          |
| ETHx                | TODO           | TODO         | 1                          | 1                |
| sUSDe               | TODO           | TODO         | TODO (no borrow cap today) | 215,000,000      |
| tBTC                | TODO           | TODO         | 1                          | 1                |
| rsETH               | TODO           | TODO         | 1                          | 1                |
| LBTC                | TODO           | TODO         | 1                          | 2,270            |
| eBTC                | TODO           | TODO         | 1                          | 85               |
| PT-eUSDE-29MAY2025  | TODO           | TODO         | 1                          | 1                |
| PT-sUSDE-31JUL2025  | TODO           | TODO         | 1                          | 1                |
| PT-USDe-31JUL2025   | TODO           | TODO         | 1                          | 1                |
| PT-eUSDE-14AUG2025  | TODO           | TODO         | 1                          | 1                |
| eUSDe               | TODO           | TODO         | 1                          | 1                |
| FBTC                | TODO           | TODO         | 1                          | 1                |
| PT-sUSDE-25SEP2025  | TODO           | TODO         | 1                          | 1                |
| PT-USDe-25SEP2025   | TODO           | TODO         | 1                          | 1                |
| tETH                | TODO           | TODO         | TODO (no borrow cap today) | 1                |
| ezETH               | TODO           | TODO         | 1                          | 1                |
| XAUt                | TODO           | TODO         | 1                          | 20,000           |
| PT-sUSDE-27NOV2025  | TODO           | TODO         | 1                          | 1                |
| PT-USDe-27NOV2025   | TODO           | TODO         | 1                          | 1                |
| PT-USDe-5FEB2026    | TODO           | TODO         | 1                          | 1                |
| PT-sUSDE-5FEB2026   | TODO           | TODO         | 1                          | 1                |
| mUSD                | TODO           | TODO         | 900,000                    | 1,000,000        |
| syrupUSDT           | TODO           | TODO         | 1                          | 90,000,000       |
| PT-USDe-7MAY2026    | TODO           | TODO         | 1                          | 1                |
| PT-sUSDE-7MAY2026   | TODO           | TODO         | 1                          | 1                |
| PT-srUSDe-2APR2026  | TODO           | TODO         | 1                          | 1                |
| BTC.b               | TODO           | TODO         | 1                          | 30               |
| PT-srUSDe-25JUN2026 | TODO           | TODO         | 1                          | 1                |
| PT-USDG-28MAY2026   | TODO           | TODO         | 1                          | 1                |
| PT-srUSDe-22OCT2026 | TODO           | TODO         | 1                          | 1                |

A raise sets the cap to debt plus one buffer, at most once every TODO minutes per reserve. A cut brings the cap back to debt plus one buffer once headroom exceeds the buffer by more than the band.

| Risk Council limit (`setBounds`, borrow caps)                                  | Value |
| ------------------------------------------------------------------------------ | ----- |
| Max buffer share (`alphaBpsLimit`)                                             | TODO% |
| Max cut band (`cutBandBpsLimit`)                                               | TODO% |
| Max raise of a hard maximum or buffer ceiling, per cooldown (`maxIncreaseBps`) | TODO% |
| Cooldown between two such raises                                               | TODO  |

The Risk Council can lower any parameter, retire a reserve and hold off cuts for up to 24 hours. Only governance can list a reserve or change these limits.

**Exclusions (TODO, R&D).** The draft lists all 68 Core reserves. Two open questions:

- GHO. Its supply cap on Core is 1, and the module bounds a borrow cap by the supply cap, so a raise stops at 1 and a cut can bring the GHO borrow cap down to its debt. GHO's borrow cap is also written by the GHO Aave Steward (`GhoEthereum.GHO_AAVE_CORE_STEWARD`), which holds RISK_ADMIN under the GHO Risk Council. Either GHO stays with the Risk Stewards, or it is listed and the supply-cap interaction is handled. TODO.
- The other reserves with a supply cap of 1: LUSD, CRV, MKR, SNX, BAL, UNI, LDO, ENS, 1INCH, FRAX, RPL, sDAI, STG, KNC, FXS, crvUSD, ETHx, tBTC, rsETH, PT-eUSDE-29MAY2025, PT-sUSDE-31JUL2025, PT-USDe-31JUL2025, PT-eUSDE-14AUG2025, eUSDe, FBTC, PT-sUSDE-25SEP2025, PT-USDe-25SEP2025, tETH, ezETH, PT-sUSDE-27NOV2025, PT-USDe-27NOV2025, PT-USDe-5FEB2026, PT-sUSDE-5FEB2026, PT-USDe-7MAY2026, PT-sUSDE-7MAY2026, PT-srUSDe-2APR2026, PT-srUSDe-25JUN2026, PT-USDG-28MAY2026, PT-srUSDe-22OCT2026 (39). All are frozen today, so listing them changes nothing now, but re-enabling one would also need its supply cap raised before the rate limiter can raise its borrow cap. TODO: list or leave out.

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
3. The admin Safe sets up the parameter registry (market and every listed reserve): trigger (`triggerBps`), margin (`marginBps`, `minMarginTokens`). TODO(R&D): values.
4. The raise workflow is deployed and its route added, throttle off. Its first runs are checked.
5. Only then the cut keeper is deployed and its route added. Its first run cuts every cap above debt plus one buffer.

### Expected caps after activation

TODO: estimate once the buffer share and ceilings are set. The first keeper run cuts each cap that sits above debt plus one buffer and the band.

| Reserve | Borrow cap today | Debt today | Expected cap after the first cut |
| ------- | ---------------- | ---------- | -------------------------------- |
| TODO    | TODO             | TODO       | TODO                             |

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
- [Discussion](https://governance.aave.com/t/arfc-dynamic-caps-oracle-rate-limiter/26219) (TODO: Ethereum Core post number)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
