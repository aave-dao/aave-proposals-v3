---
title: "Remote GSM Launch: XLayer"
author: "TokenLogic"
discussions: "https://governance.aave.com/t/arfc-deploy-remotegsm-for-gho-on-x-layer/23178"
snapshot: "https://snapshot.org/#/s:aavedao.eth/proposal/0x97fbbf6a43492e890cdd1ae0d40c9397bb46c5bf00a2a7f12613681410e7cd04"
---

## Simple Summary

This AIP proposes deploying an instance of the remoteGSM for GHO on X Layer.

## Motivation

X Layer is expected to act as both a **payment-focused network** and a DeFi hub, creating new avenues for user onboarding, real-world adoption, and capital efficiency.

Deploying GHO concurrently with the Aave instance on X-Layer ensures that GHO has every chance of becoming foundational to DeFi and payments infrastructure on a chain optimized for Money 2.0 utility.

The goal is to establish GHO as a key stablecoin within X Layer’s ecosystem from inception, facilitating reward programs, liquidity incentives, and seamless integration with the upcoming Aave deployment.

## Specification

### Mint and bridge 25,000,000 GHO

Mint 25M GHO from the `GhoDirectFacilitator` and bridge to XLayer via CCIP to XLayer's Collector.

**TokenPool Configuration**:

- **Bucket Capacity**: Increase by 25M GHO
- **Inbound Capacity**: 5M GHO
- **Outbound Capacity**: 5M GHO
- **Refill Rate**: 1,000 GHO/sec

**CCIP Bridge Configuration**

Deploy instance of the AaveGhoCCIPBridge on X-Layer. Configure Mainnet instance to be able to send minted GHO to X-Layer.

### Deploy GSM

| **Parameter**          | **Value** |
| :--------------------- | :-------- |
| stataUSDC Exposure Cap | 20M       |
| Freeze Lower Bound     | $0.990    |
| Freeze Upper Bound     | $1.010    |
| Unfreeze Lower Bound   | $0.995    |
| Unfreeze Upper Bound   | $1.005    |
| Buy GHO Fee            | 0%        |
| Sell GHO Fee           | 0.10%     |
| Gho Reserve Limit      | 25M       |

_Note: fees are named from GHO's side. In GSM terms, "Buy GHO" is `sellAsset` (selling stataUSDC for GHO, 0% fee) and "Sell GHO" is `buyAsset` (buying stataUSDC with GHO, 0.10% fee)._

**GhoReserve**

Deploy GhoReserve on X-Layer to hold bridged GHO initially.
Configure stataUSDC RemoteGSM as an entity with a draw capacity of 25M GHO.

### GHO Steward Configuration

**GhoAaveSteward**

- `updateGhoBorrowCap`: ±100%
- `updateGhoBorrowRate`: ±5% on optimal usage ratio, base variable rates, slopes
- `updateGhoSupplyCap`: Up to +100%

**GhoGsmSteward**

- `updateGsmExposureCap`: ±100%
- `updateGsmBuySellFees`: ±0.5% per side (FixedFeeStrategy)

_Both stewards remain callable only by the GHO risk council._

### Out of scope

This AIP does not grant `RISK_ADMIN_ROLE` on the XLayer `ACL_MANAGER` to the `GhoAaveSteward` (needed for the `GhoAaveSteward` bounds above), nor create the 1M aEthLidoGHO allowance for the ALC from the ARFC budget. Both are handled in separate proposals.

### Implementation notes

On Ethereum:

- Part 1 raises the GHO CCIP token pool bridge limit by 25M (permanent: the bridged 25M stays locked in the pool) and temporarily widens the Ethereum → XLayer outbound rate limiter to 27.5M (25M plus 10% headroom).
- Part 2 adds a new `GhoDirectFacilitator` to GHO with a 25M bucket, mints 25M GHO, configures the XLayer destination on the Ethereum `AaveGhoCcipBridge` and sends the 25M to the XLayer `AaveGhoCcipBridge`, which forwards it to the XLayer Collector. It then restores the Ethereum ↔ XLayer lane to 5M capacity and 1,000 GHO/sec in both directions.

On XLayer:

- Part 1 raises the GHO CCIP token pool facilitator bucket capacity by 25M and temporarily widens the Ethereum → XLayer inbound rate limiter to 27.5M.
- Part 2:
  - Points the stataUSDC GSM at the `GhoReserve`, enrolls it as an entity and sets its limit to 25M GHO.
  - Grants `SWAP_FREEZER_ROLE` on the GSM to its `OracleSwapFreezer` and to the XLayer executor.
  - Registers the GSM in the `GsmRegistry` and grants `CONFIGURATOR_ROLE` on the GSM to the `GhoGsmSteward`.
  - Sets the exposure cap to 20M stataUSDC and the 0% / 0.10% fee strategy.
  - Grants `LIMIT_MANAGER_ROLE` on the `GhoReserve` to the XLayer GHO Risk Council.
  - Transfers the 25M GHO from the Collector to the `GhoReserve`.
  - Restores the XLayer ↔ Ethereum lane to 5M capacity and 1,000 GHO/sec in both directions.

On Arbitrum, Avalanche, Base, Gnosis, Mantle, Plasma, Monad and Ink, the GHO CCIP token pool facilitator bucket capacity is raised by 25M to account for the newly minted supply. No other CCIP lane rate limit is changed on any network.

### Execution Order

Execution order:

- Ethereum Part 1 — raises the bridge limit and the Eth→XLayer outbound rate limiter.
- Ethereum Part 2 — mints 25M GHO via the new GhoDirectFacilitator and bridges it. Reverts if executed within the same second as Part 1 (the outbound bucket needs ~1s to refill).
- XLayer Part 1 must execute before the CCIP message arrives, otherwise the inbound rate limit / facilitator bucket rejects the mint and the delivery has to be manually retried on https://ccip.chain.link/.
- XLayer Part 2 — reverts until the bridged GHO reaches the Collector.
- The remaining network payloads (Arbitrum, Avalanche, Base, Gnosis, Ink, Mantle, Plasma, Monad) are independent and can execute any time.
- After execution, register the `OracleSwapFreezer` with an automation keeper from a Safe, outside governance. Its `performUpkeep` is permissionless, so until a keeper is live anyone can call it to freeze the GSM when the USDC price leaves the freeze bounds. The XLayer executor also holds `SWAP_FREEZER_ROLE` as a governance fallback.

## References

- Implementation: [AaveV3Ethereum_Part 1](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part1.sol), [AaveV3Ethereum_Part 2](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part2.sol), [AaveV3XLayer_Part 1](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3XLayer_RemoteGSMLaunchXLayer_20260729_Part1.sol), [AaveV3XLayer_Part 2](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3XLayer_RemoteGSMLaunchXLayer_20260729_Part2.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Arbitrum_RemoteGSMLaunchXLayer_20260729.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Avalanche_RemoteGSMLaunchXLayer_20260729.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Base_RemoteGSMLaunchXLayer_20260729.sol), [AaveV3Gnosis](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Gnosis_RemoteGSMLaunchXLayer_20260729.sol), [AaveV3Mantle](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Mantle_RemoteGSMLaunchXLayer_20260729.sol), [AaveV3Ink](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Ink_RemoteGSMLaunchXLayer_20260729.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Plasma_RemoteGSMLaunchXLayer_20260729.sol), [AaveV3Monad](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Monad_RemoteGSMLaunchXLayer_20260729.sol)
- Tests: [AaveV3Ethereum_Part 1](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part1.t.sol), [AaveV3Ethereum_Part 2](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part2.t.sol), [AaveV3XLayer_Part 1](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3XLayer_RemoteGSMLaunchXLayer_20260729_Part1.t.sol), [AaveV3XLayer_Part 2](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3XLayer_RemoteGSMLaunchXLayer_20260729_Part2.t.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Arbitrum_RemoteGSMLaunchXLayer_20260729.t.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Avalanche_RemoteGSMLaunchXLayer_20260729.t.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Base_RemoteGSMLaunchXLayer_20260729.t.sol), [AaveV3Gnosis](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Gnosis_RemoteGSMLaunchXLayer_20260729.t.sol), [AaveV3Mantle](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Mantle_RemoteGSMLaunchXLayer_20260729.t.sol), [AaveV3Ink](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Ink_RemoteGSMLaunchXLayer_20260729.t.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Plasma_RemoteGSMLaunchXLayer_20260729.t.sol), [AaveV3Monad](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Monad_RemoteGSMLaunchXLayer_20260729.t.sol)
- [Snapshot](https://snapshot.org/#/s:aavedao.eth/proposal/0x97fbbf6a43492e890cdd1ae0d40c9397bb46c5bf00a2a7f12613681410e7cd04)
- [Discussion](https://governance.aave.com/t/arfc-deploy-remotegsm-for-gho-on-x-layer/23178)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
