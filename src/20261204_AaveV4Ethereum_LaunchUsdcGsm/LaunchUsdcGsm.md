---
title: "Launch USDC GSM on Aave V4"
author: "TokenLogic"
discussions: "https://governance.aave.com/t/arfc-launch-usdc-gsm-on-aave-v4-ethereum-core-hub/26735"
snapshot: "https://snapshot.org/#/s:aavedao.eth/proposal/0xe928120e03d540efa13cad5a04a0c0f70bc7b89f35238d3af3260c382ff7235e"
---

## Simple Summary

This proposal launches a new USDC GSM on the Aave V4 Ethereum Core Hub. The new GSM holds shares of the Core Hub USDC TokenizationSpoke (waCoreUSDC) as backing, so the USDC behind GHO earns the Core Hub supply rate and adds liquidity to the Aave V4 Core Hub.

## Motivation

**The Aave V4 Core Hub Can Now Support a GSM**

Aave V4 launched on Ethereum on 30 March 2026. Since then, USDC on the Core Hub has grown from $9.8M of supply on 11 August to $127.5M today, with $102.2M borrowed (80.2% utilization). Supply has doubled in the past month alone, from $63.7M on 10 November.

The Aave V3 USDC GSM now holds about 7.2M USDC of backing, roughly 5.6% of Core Hub USDC supply. Rather than moving it in one step, the intention is to run both GSMs side by side: the Aave V4 USDC GSM takes new inflows and builds its position on the Core Hub gradually, while the Aave V3 USDC GSM winds down as GHO is redeemed.

Moving the GSMs from Aave V3 to Aave V4, once V4 had grown sufficiently, was part of the scope set out in [TokenLogic Phase II - Extension](https://governance.aave.com/t/arfc-tokenlogic-phase-ii-extension/24846). This proposal is the first step for USDC.

**GSM Liquidity Strengthens the Core Hub**

USDC held by the Aave V4 USDC GSM becomes supply on the Core Hub. It deepens the liquidity available for withdrawals and new borrows.

## Specification

**Aave V4 Core Hub**

| Spoke                               | Hub      | Current Add Cap | Proposed Add Cap |
| ----------------------------------- | -------- | --------------- | ---------------- |
| Wrapped Aave Core USDC (waCoreUSDC) | Core Hub | 4M USDC         | 13M USDC         |

**Aave V4 USDC GSM**

| Parameter                    | Value                                                                                                                                     |
| ---------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| GSM Address                  | [`0x382b8431B4b141A7420F0E01229B005309246fEe`](https://etherscan.io/address/0x382b8431B4b141A7420F0E01229B005309246fEe)                   |
| GSM registry                 | [`0x167527DB01325408696326e3580cd8e55D99Dc1A`](https://etherscan.io/address/0x167527DB01325408696326e3580cd8e55D99Dc1A)                   |
| Underlying                   | waCoreUSDC (Aave V4 Core Hub USDC TokenizationSpoke)                                                                                      |
| Exposure Cap                 | 10M waCoreUSDC                                                                                                                            |
| GhoReserve Limit             | 12M GHO                                                                                                                                   |
| Mint Fee                     | 0.00%                                                                                                                                     |
| Redemption Fee               | 0.15%                                                                                                                                     |
| Freeze Lower / Upper Bound   | $0.9900 / $1.0100                                                                                                                         |
| Unfreeze Lower / Upper Bound | $0.9950 / $1.0050                                                                                                                         |
| Swap Freezer Role            | OracleSwapFreezer (`0x20621b503918Fc293ddaeb1A7CcDB93881939289`), Aave Governance Executor (`0x5300A1a15135EA4dc7aD5a167152C01EFc9b192A`) |
| Configurator Role            | GhoGsmSteward (`0xD1E856a947CdF56b4f000ee29d34F5808E0A6848`)                                                                              |

**Aave V3 USDC GSM**

| Parameter      | Current | Proposed |
| -------------- | ------- | -------- |
| Mint Fee       | 0.00%   | 0.01%    |
| Redemption Fee | 0.15%   | 0.14%    |

**Note:** this proposal does not change the Aave V3 USDC GSM fees. The Risk Council will update them through the GhoGsmSteward after this proposal is executed.

## References

- Implementation: [AaveV4Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261204_AaveV4Ethereum_LaunchUsdcGsm/AaveV4Ethereum_LaunchUsdcGsm_20261204.sol)
- Tests: [AaveV4Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261204_AaveV4Ethereum_LaunchUsdcGsm/AaveV4Ethereum_LaunchUsdcGsm_20261204.t.sol)
- [Snapshot](https://snapshot.org/#/s:aavedao.eth/proposal/0xe928120e03d540efa13cad5a04a0c0f70bc7b89f35238d3af3260c382ff7235e)
- [Discussion](https://governance.aave.com/t/arfc-launch-usdc-gsm-on-aave-v4-ethereum-core-hub/26735)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
