---
title: "Caps Rate Limiter Activation"
author: "LlamaRisk"
discussions: "https://governance.aave.com/t/arfc-dynamic-caps-oracle-rate-limiter/26219"
snapshot: "https://snapshot.box/#/s:aavedao.eth/proposal/0xd80bf15385e4f525108133bee1460b1907aabd1013b67821936fd52f3140793d"
---

## Simple Summary

Activates LlamaGuard Caps, the borrow rate limiter, on Aave V3 Arbitrum. The payload registers a Raise agent and a Cut agent on the Aave-owned AgentHub, grants both and the caps borrow forwarder RISK_ADMIN, and lists every Arbitrum reserve in the caps range validation module, plus USDG ahead of its listing.

## Motivation

A static borrow cap limits how much can be borrowed, not how fast. Its headroom is open to any borrower at any time, so an attacker holding bad collateral can draw all of it in one block. The rate limiter keeps each borrow cap one buffer above debt and refills that buffer at most once every 30 minutes. Everyday borrowing still has instant access to liquidity. A large draw has to wait for each refill, which gives the Protocol Guardian time to respond.

The ARFC passed Snapshot on 20 November 2026 with 371,959 votes for and none against, and Aave Labs agreed on Arbitrum as the first market.

## Specification

The payload performs three groups of actions.

**1. Grant RISK_ADMIN.** `addRiskAdmin` on `AaveV3Arbitrum.ACL_MANAGER` for `LLAMARISK_CAPS_RAISE_AGENT`, `LLAMARISK_CAPS_CUT_AGENT` and `LLAMARISK_CAPS_BORROW_FORWARDER`. The two agents are stock `AaveBorrowCapAgent` deployments. They delegatecall `AaveV3Arbitrum.CONFIG_ENGINE`, and because delegatecall preserves the caller, the PoolConfigurator sees the agent when it calls `setBorrowCap`, so the role has to sit on the agent.

`LLAMARISK_CAPS_BORROW_FORWARDER` is the `CapsBorrowForwarder`. It lets the Risk Council Safe raise a borrow cap and borrow for a known large borrower in the same transaction, never above the module's hard maximum. It writes through the config engine as the agents do. Owner `GovernanceV3Arbitrum.EXECUTOR_LVL_1`, caller the Risk Council Safe. Each raise adds at most 12 buffers of the asset, at most once every 36 hours per asset, similar to the Risk Steward's borrow cap limits (at most +100% every 36 hours), though not identical: the forwarder counts in buffers of the asset, not a share of the cap.

**2. Register the agents.** Both are registered on `MiscArbitrum.AGENT_HUB` with `MiscArbitrum.PROTOCOL_GUARDIAN` as agent admin, so either agent can be disabled without a governance cycle.

| Agent | Agent id | Reads updates from              | Update type            | Minimum delay | Expiration period |
| ----- | -------- | ------------------------------- | ---------------------- | ------------- | ----------------- |
| Raise | 3        | `LLAMARISK_CAPS_RISK_ORACLE`    | `BorrowCapUpdate_Core` | 30 minutes    | 1 minute          |
| Cut   | 4        | `LLAMARISK_CAPS_REDUCER_ORACLE` | `BorrowCapUpdate_Core` | none          | 1 minute          |

Both agents are permissioned, with `LLAMARISK_CAPS_RISK_ORACLE_ROUTER` as their only sender, and read their markets from the agent (`isMarketsFromAgentEnabled`). Only a routed CRE report can execute them. A cut can't be bundled with a repay in the same transaction, and pausing the Router also stops a raise that is still pending in the RiskOracle. The one-minute expiration limits how long a published raise stays applicable. Both settings follow from the Certora review (M-01 and L-04).

The AgentHub holds agents 0 to 2, so these registrations take ids 3 and 4. The workflow configs name these ids. If another registration lands first, the payload reverts instead of wiring the module to the wrong agents.

**3. Configure the range validation module.** `LLAMARISK_CAPS_RANGE_VALIDATION_MODULE` is owned by `GovernanceV3Arbitrum.EXECUTOR_LVL_1`. The payload calls `setAgent` for agent 3 (raise) and agent 4 (cut), `setBounds` for the Risk Council limits, and `setRateLimitConfig` once per reserve, plus `setOnboarding` for USDG if it is already listed. `setAgent` checks that each agent points to this AgentHub, this module and the Arbitrum Pool.

| Reserve | Buffer      | Buffer ceiling | Buffer floor | Cut band | Hard maximum            |
| ------- | ----------- | -------------- | ------------ | -------- | ----------------------- |
| WBTC    | 10% of debt | 233            | 10           | 10%      | borrow cap at execution |
| WETH    | 10% of debt | 8,282          | 332          | 10%      | borrow cap at execution |
| USD₮0   | 10% of debt | 15,008,779     | 600,352      | 10%      | borrow cap at execution |
| USDC    | 10% of debt | 15,003,601     | 600,145      | 10%      | borrow cap at execution |
| wstETH  | 10% of debt | 6,625          | 265          | 10%      | borrow cap at execution |
| GHO     | 10% of debt | 15,000,000     | 600,000      | 10%      | borrow cap at execution |

Amounts are in tokens. These six can be borrowed today. The buffer ceiling is $15M at Aave oracle prices of 15 November 2026 (GHO at its $1 oracle price) and the floor is a 25th of the ceiling. The ARFC gave $25M and $1M as indicative values; Stage 1 starts lower, and the Risk Council can raise the ceiling within the limits below. The hard maximum is each reserve's borrow cap when the payload executes, and it stays fixed after that. A later Risk Steward raise above it is cut back unless a Risk Council hold is active; lifting it takes the Risk Council (up to 50% per day, within the limits below) or an AIP. The reverse also holds: a Risk Steward cut below debt plus one buffer is a new starting point, so the next raise can bring the cap back up to debt plus one buffer unless the hard maximum is lowered with it.

The other 14 reserves cannot be borrowed today: they are frozen, or have borrowing disabled with no eMode allowing it. They are listed so that a reserve re-enabled later is already rate limited. Their borrow cap is 1 (AAVE has none), so their hard maximum is 1 until governance raises it with the re-enabling. Same buffer share and cut band, buffer ceiling $15M at Aave oracle prices of 26 November 2026.

| Reserve | Buffer ceiling | Buffer floor | Hard maximum |
| ------- | -------------- | ------------ | ------------ |
| DAI     | 15,007,474     | 600,299      | 1            |
| LINK    | 1,636,027      | 65,442       | 1            |
| USDC.e  | 15,001,800     | 600,072      | 1            |
| AAVE    | 160,844        | 6,434        | 1            |
| EURS    | 13,668,173     | 546,727      | 1            |
| MAI     | 15,739,769     | 629,591      | 1            |
| rETH    | 7,573          | 303          | 1            |
| LUSD    | 15,000,000     | 600,000      | 1            |
| FRAX    | 15,000,000     | 600,000      | 1            |
| ARB     | 133,219,653    | 5,328,787    | 1            |
| weETH   | 8,034          | 322          | 1            |
| ezETH   | 8,173          | 327          | 1            |
| rsETH   | 8,209          | 329          | 1            |
| tBTC    | 248            | 10           | 1            |

A raise sets the cap to debt plus one buffer, at most once every 30 minutes per reserve. A cut brings the cap back to debt plus one buffer once headroom exceeds the buffer by more than the band.

| Risk Council limit (`setBounds`, borrow caps)                                  | Value |
| ------------------------------------------------------------------------------ | ----- |
| Max buffer share (`alphaBpsLimit`)                                             | 20%   |
| Max cut band (`cutBandBpsLimit`)                                               | 20%   |
| Max raise of a hard maximum or buffer ceiling, per cooldown (`maxIncreaseBps`) | 50%   |
| Cooldown between two such raises                                               | 1 day |

The Risk Council can lower any parameter, retire a reserve and hold off cuts for up to 24 hours. Only governance can list a reserve or change these limits.

**USDG.** USDG is not listed yet. [#1230](https://github.com/aave-dao/aave-proposals-v3/pull/1230) lists it with a borrow cap of 27,000,000, and either AIP can execute first, so this payload adds a USDG entry either way. Its hard maximum is 27,000,000, or the live borrow cap if USDG is already listed, and its buffer ceiling is 14,999,692 ($15M at $1.00002 on the capped USDG/USD feed of the listing), with the same buffer share and cut band. The entry has no effect until USDG is listed. If USDG is already listed when this payload executes, the payload also starts a 21-day onboarding period, during which cuts wait while the cap stays at most the listing cap. If USDG is listed after this payload, there is no onboarding period, and the first cut brings its cap to debt plus one buffer.

wstETH has borrowing disabled but can be borrowed in eModes 3 and 5. GHO's borrow cap is also written by the GHO Aave Steward (`GhoArbitrum.GHO_AAVE_CORE_STEWARD`), which holds RISK_ADMIN under the GHO Risk Council. Its writes are treated like a Risk Steward's: a raise above the hard maximum is cut back unless a hold is active, and a cut below debt plus one buffer can be raised back unless the hard maximum is lowered with it. Supply caps are unchanged.

### Roles

| Role         | Holder                                      | Can                                                                     |
| ------------ | ------------------------------------------- | ----------------------------------------------------------------------- |
| Owner        | `GovernanceV3Arbitrum.EXECUTOR_LVL_1`       | list reserves, set the Risk Council limits, replace the Risk Council    |
| Risk Council | Risk Council Safe (Aave Labs and LlamaRisk) | tune parameters within the limits, hold cuts, retire a reserve          |
| Agent admin  | `MiscArbitrum.PROTOCOL_GUARDIAN`            | disable either agent, change the delay and the permissioned senders     |
| Operator     | `LLAMARISK_RISK_ORACLE_ADMIN_SAFE`          | own the Router and the RiskOracle, set the trigger and margin per asset |

Each part can be switched off on its own. The Protocol Guardian can disable either agent and, as the Router's guardian, pause the Router, which stops both agents. The operator can disable the Router route or one asset in the registry, and the Risk Council can retire a reserve, which hands its cap back to the Risk Stewards. A frozen or paused reserve never gets a raise.

No reserve configuration is changed by this payload. The snapshot diff is empty by design.

### Expected caps after activation

The cut keeper's route is added only after the raise route is live. Its first run then cuts each cap that sits above debt plus one buffer and the band. Estimated from debt on 1 December 2026; the actual values follow debt at that time.

| Reserve | Borrow cap today | Debt today  | Expected cap after the first cut |
| ------- | ---------------- | ----------- | -------------------------------- |
| WBTC    | 250              | 118         | ~130                             |
| WETH    | 65,000           | 56,788      | ~62,500                          |
| USD₮0   | 52,400,000       | 38,811,874  | ~42,700,000                      |
| USDC    | 180,000,000      | 145,162,623 | ~159,700,000                     |
| wstETH  | 1,300            | 65          | ~331                             |
| GHO     | 8,470,000        | 449,694     | ~1,050,000                       |

AAVE stays without a borrow cap (0), and the other 13 reserves stay at their cap of 1.

## Deployed Contracts

- `LLAMARISK_RISK_ORACLE_ADMIN_SAFE`: [0x1a0267E9E5929a5914Ae9DbBf23Bc07B14365471](https://arbiscan.io/address/0x1a0267E9E5929a5914Ae9DbBf23Bc07B14365471)
- `LLAMARISK_CAPS_RISK_ORACLE`: [0x556c75E6bbf0672bf3510b839Ad229450C474f23](https://arbiscan.io/address/0x556c75E6bbf0672bf3510b839Ad229450C474f23)
- `LLAMARISK_CAPS_RISK_ORACLE_ROUTER`: [0x74d8dd6CfCC3BeED9C4Db3fd6c4e471aD721d9F0](https://arbiscan.io/address/0x74d8dd6CfCC3BeED9C4Db3fd6c4e471aD721d9F0)
- `LLAMARISK_CAPS_PARAMETER_REGISTRY`: [0x2662d3A9d07589DCAbAA10ea85F66572b51c260d](https://arbiscan.io/address/0x2662d3A9d07589DCAbAA10ea85F66572b51c260d)
- `LLAMARISK_CAPS_RANGE_VALIDATION_MODULE`: [0x039C0E59F728bA984dFAA96dFF977B977aA82Beb](https://arbiscan.io/address/0x039C0E59F728bA984dFAA96dFF977B977aA82Beb)
- `LLAMARISK_CAPS_REDUCER_ORACLE`: [0xC8D89bd6894C315Fb13bBD057357D1380771C181](https://arbiscan.io/address/0xC8D89bd6894C315Fb13bBD057357D1380771C181)
- `LLAMARISK_CAPS_RAISE_AGENT`: [0x996126C29374EbBA1A3AC91c2564C29D0E634765](https://arbiscan.io/address/0x996126C29374EbBA1A3AC91c2564C29D0E634765)
- `LLAMARISK_CAPS_CUT_AGENT`: [0x3Fe54E476007CB315B23284BC1064cCC01a1f666](https://arbiscan.io/address/0x3Fe54E476007CB315B23284BC1064cCC01a1f666)
- `LLAMARISK_CAPS_BORROW_FORWARDER`: [0x6bDBAF2B3aCdA83391D1C30b58dD137C5767eAdd](https://arbiscan.io/address/0x6bDBAF2B3aCdA83391D1C30b58dD137C5767eAdd)
- `CHAINLINK_CRE_FORWARDER`: [0xF8344CFd5c43616a4366C34E3EEE75af79a74482](https://arbiscan.io/address/0xF8344CFd5c43616a4366C34E3EEE75af79a74482)

The `LLAMARISK_*` contracts are in the address book as `MiscArbitrum` keys (aave-address-book 4.79.0), and the payload reads them from there.

The payload references the agents, the borrow forwarder, the RiskOracle, the reducer oracle, the Router and the range validation module directly. The other contracts are listed to make the full write path easier to review.

Existing Aave contracts referenced, all from the address book:

- AgentHub: `MiscArbitrum.AGENT_HUB`
- ACL manager: `AaveV3Arbitrum.ACL_MANAGER`
- Config engine: `AaveV3Arbitrum.CONFIG_ENGINE`
- Pool: `AaveV3Arbitrum.POOL`
- Agent admin: `MiscArbitrum.PROTOCOL_GUARDIAN`
- Risk Council: `AaveV3Arbitrum.RISK_COUNCIL`
- Owner of the AgentHub, the range validation module, the borrow forwarder and the parameter registry: `GovernanceV3Arbitrum.EXECUTOR_LVL_1`

### Contract source

The agents are stock `AaveBorrowCapAgent` deployments from [aave-dao/aave-risk-agents](https://github.com/aave-dao/aave-risk-agents). The range validation module, reducer oracle and parameter registry are from [llama-risk/llamaguard-contracts](https://github.com/llama-risk/llamaguard-contracts) at [`7ea2f2e`](https://github.com/llama-risk/llamaguard-contracts/commit/7ea2f2ec38acda9fc913800d57a5a6bd77a6658a), audited by Certora. The tests check that every contract has bytecode and that its immutable AgentHub, module and Pool wiring matches what this payload registers.

## Disclaimer

This proposal was independently prepared by LlamaRisk. LlamaRisk develops and operates LlamaGuard, the product family this proposal would deploy on Aave. LlamaRisk received no compensation from Aave or from any protocol named in it for preparing this document. LlamaRisk is a DeFi risk-advisory and risk-infrastructure provider. It is not a custodian, broker, dealer, exchange, investment manager, or auditor. The information provided should not be construed as an endorsement of the proposal or of LlamaRisk by Aave Governance, the Risk Stewards, Chainlink Labs, or Chainlink.

Nothing here is legal, financial, tax, regulatory, or investment advice. Nothing is a recommendation for any reader to supply to, borrow from, use, or avoid Aave or any other protocol or asset. The analysis addresses protocol design in general; it is not tailored to any reader's circumstances. Readers should conduct their own research and consult qualified advisers before acting.

A rate limit reduces how quickly liquidity can leave a protocol. It does not prevent, detect, or fully contain an exploit, a drain, an oracle failure, or a governance attack. No configuration of borrow caps removes smart-contract, oracle, liquidity, depeg, or total-loss risk. References to audited code describe audits completed at a point in time against the versions reviewed. Audits reduce but do not eliminate risk.

To the maximum extent permitted by law, this document and the materials and outputs it describes are provided "AS IS" and "AS AVAILABLE", without warranties of any kind, express or implied, including as to accuracy, completeness, timeliness, availability, security, or fitness for a particular purpose. No LlamaRisk party is liable, to the maximum extent permitted by law, for any loss or damage, direct or consequential, arising from use of or reliance on this document, any implementation of it, or any LlamaGuard output. LlamaRisk's public LlamaGuard disclaimer at [https://www.llamarisk.com/llamaguard](https://www.llamarisk.com/llamaguard) governs the position of parties outside any signed services agreement. It prevails over anything inconsistent here.

## References

- Implementation: [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/bfe3fa8dd647fb4b7f6a441f1ce61fce9fa911bd/src/20261126_AaveV3Arbitrum_CapsRateLimiterActivation/AaveV3Arbitrum_CapsRateLimiterActivation_20261126.sol)
- Tests: [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/bfe3fa8dd647fb4b7f6a441f1ce61fce9fa911bd/src/20261126_AaveV3Arbitrum_CapsRateLimiterActivation/AaveV3Arbitrum_CapsRateLimiterActivation_20261126.t.sol)
- [Snapshot](https://snapshot.box/#/s:aavedao.eth/proposal/0xd80bf15385e4f525108133bee1460b1907aabd1013b67821936fd52f3140793d)
- [Discussion](https://governance.aave.com/t/arfc-dynamic-caps-oracle-rate-limiter/26219)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
