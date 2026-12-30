---
title: "Enable Circle Liquidity Buffer Controller"
author: "@TokenLogic"
discussions: "https://governance.aave.com/t/arfc-enable-liquiditybuffercontroller-sweeps-via-circle-gateway-on-aave-v4-ethereum-core-hub/26469"
snapshot: "TODO"
---

## Simple Summary

This AIP authorizes the LiquidityBufferController to manage idle USDC liquidity on the Aave V4 Ethereum Core Hub. USDC above a liquid buffer can then be swept into Circle Gateway to earn yield and recalled to the Hub on demand.

## Motivation

When utilization is low, idle USDC in the Core Hub earns nothing. The LiquidityBufferController, developed by TokenLogic in close collaboration with Aave Labs, puts that idle liquidity to work. Circle Gateway is used because it redeems 1:1 almost instantly, with no slippage.

Swept USDC still counts as supplied liquidity, so utilization and borrow rates do not change. It cannot be withdrawn or borrowed until it is reclaimed. Funds only move Hub → Gateway → Hub, through the controller. Gateway adds no new credit risk beyond Circle as the USDC issuer. The remaining risks are operational.

The parameters come from a historical replay of Core Hub USDC flows. The selected 5% buffer floor and 9% liquid buffer passed the crossing test. In the replay, no withdrawal or borrow would have reverted, and the longest below-floor episode was about 21 minutes. Neither exposure cap would have bound: Gateway exposure peaked at 9.7M USDC (16.9% of supply).

## Specification

| Network  | Hub      | Hub Address                                | Asset                                             | LiquidityBufferController |
| -------- | -------- | ------------------------------------------ | ------------------------------------------------- | ------------------------- |
| Ethereum | Core Hub | 0xCca852Bc40e560adC3b1Cc58CA5b55638ce826c9 | USDC (0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48) | TODO                      |

The payload:

1. Authorizes the LiquidityBufferController on the Core Hub USDC asset, so it can sweep idle USDC to Circle Gateway and reclaim it to the Hub. The liquidity fee, fee receiver and interest rate strategy stay unchanged.
2. Grants `PAUSER_ROLE` to the Protocol Guardian.
3. Grants `KEEPER_ROLE` to the TokenLogic keeper.
4. Revokes the `KEEPER_ROLE` that `initialize` grants to the Governance Executor.

### On-chain configuration

These parameters are set when the controller is initialized. The payload does not change them, and the tests check them.

| Parameter         | Value           |
| ----------------- | --------------- |
| `liquidBufferBps` | 900 (9%)        |
| `exposureCapBps`  | 2500 (25%)      |
| `exposureCapAbs`  | 10,000,000 USDC |
| `sweepMinDelay`   | 86400 (1 day)   |
| `maxFee`          | 2 USDC          |

### Off-chain configuration (keeper)

| Parameter                | Value                                                                     |
| ------------------------ | ------------------------------------------------------------------------- |
| `BUFFER_FLOOR_BPS`       | 500 (5%). The keeper will not go below this without a new governance vote |
| `MIN_SWEEP_AMOUNT`       | 100,000 USDC                                                              |
| `MAX_REPLENISH_AMOUNT`   | 10,000,000 USDC                                                           |
| `MIN_REPLENISH_INTERVAL` | 1800 (30 minutes)                                                         |
| `MIN_REPLENISH_AMOUNT`   | 10,000 USDC                                                               |
| `CHECK_INTERVAL`         | 300 (5 minutes)                                                           |

### Roles

| Role                 | Holder                                      | Permissions                                                                                     |
| -------------------- | ------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| `DEFAULT_ADMIN_ROLE` | Aave Governance Executor                    | Set all on-chain parameters, unpause, run on-chain and dust withdrawals, grant and revoke roles |
| `PAUSER_ROLE`        | Protocol Guardian, Aave Governance Executor | Pause the controller                                                                            |
| `KEEPER_ROLE`        | TokenLogic keeper                           | Sweep excess, replenish buffer, sign burn intents                                               |
| Proxy admin owner    | Aave Governance Executor                    | Upgrade the controller implementation                                                           |

If Circle's attestation service is unavailable, the controller can be paused and funds recovered through Gateway's on-chain withdrawal path, which is subject to a 7-day delay set by Circle.

## References

- Implementation: [AaveV4Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261230_AaveV4Ethereum_EnableCircleLiquidityBufferController/AaveV4Ethereum_EnableCircleLiquidityBufferController_20261230.sol)
- Tests: [AaveV4Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261230_AaveV4Ethereum_EnableCircleLiquidityBufferController/AaveV4Ethereum_EnableCircleLiquidityBufferController_20261230.t.sol)
- [Snapshot](TODO)
- [Discussion](https://governance.aave.com/t/arfc-enable-liquiditybuffercontroller-sweeps-via-circle-gateway-on-aave-v4-ethereum-core-hub/26469)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
