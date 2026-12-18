---
title: "CAPO SnapshotRatio Update Across Aave V3: November 2026"
author: "LlamaRisk (implemented by Aave Labs)"
discussions: "https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3-november-2026/25837"
---

## Simple Summary

LlamaRisk proposes updating the `snapshotRatio` to address stale snapshots and the growing drift between the CAPO upper bound and the current ratio across Aave V3. This update addresses the risk stemming from the widening spread, where, in the event of an inflation attack, collateral could become materially overpriced, potentially resulting in undercollateralized positions and bad debt for the protocol.

This follows a previous snapshot update round conducted as part of the same monitoring process, which is [available here](https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3/24854).

## Motivation

The spread between the CAPO upper bound and the current exchange rate for yield-bearing assets on Aave has widened due to a combination of high `maxYearlyRatioGrowthPercent` values and outdated snapshots. In the event of an inflation attack, where an adversary artificially pushes the underlying exchange-rate source upward, the collateral may become overpriced. The amount of borrows that can be accumulated against this overpriced collateral is directly driven by the magnitude of the spread between the current exchange rate and the CAPO upper bound. If the spread becomes sufficiently large, the position may become undercollateralized once the exchange rate normalizes, potentially resulting in bad debt for the protocol.

The deficit trigger condition can be expressed as:

`1 / ((1 + spread) * (1 + LB)) < maxLT`

Here, LT is chosen instead of LTV to capture the worst-case scenario, where the attacker HF approaches 1. The spread is defined as:

`spread = (cap - currentRatio) / currentRatio`

Running the deficit-trigger condition over every CAPO instance across Aave V3, we’ve identified the following reserves. In addition, assets projected to meet this condition within the next 30 days, based on current APY trends, have also been selected for a snapshot ratio refresh.

| Instance       | Asset     | Current Ratio | Calculated Cap Ratio |  Spread |  maxLT |     LB | Days since last snapshot |
| -------------- | --------- | ------------: | -------------------: | ------: | -----: | -----: | -----------------------: |
| Optimism       | wstETH    |      1.250280 |             1.468918 | 17.49 % | 95.0 % | 1.00 % |                   1016 d |
| MegaETH        | wstETH    |      1.250203 |             1.326221 |  6.08 % | 96.0 % | 1.00 % |                    312 d |
| Arbitrum       | wstETH    |      1.250280 |             1.319320 |  5.52 % | 96.0 % | 1.00 % |                    283 d |
| Plasma         | sUSDe     |      1.260304 |             1.343378 |  6.59 % | 94.1 % | 1.70 % |                    228 d |
| Mantle         | sUSDe     |      1.260303 |             1.343374 |  6.59 % | 92.0 % | 4.00 % |                    228 d |
| Ethereum Prime | wstETH    |      1.250280 |             1.307965 |  4.61 % | 96.5 % | 1.00 % |                    269 d |
| Ethereum Prime | tETH      |      1.008188 |             1.069321 |  6.06 % | 94.0 % | 2.00 % |                    542 d |
| Base           | wstETH    |      1.250203 |             1.319382 |  5.53 % | 95.0 % | 1.00 % |                    283 d |
| Base           | cbETH     |      1.144960 |             1.194055 |  4.29 % | 95.0 % | 2.00 % |                    283 d |
| Avalanche      | sUSDe     |      1.260323 |             1.343458 |  6.60 % | 91.0 % | 4.00 % |                    228 d |
| Base           | weETH     |      1.109016 |             1.162295 |  4.80 % | 95.0 % | 1.25 % |                    283 d |
| Linea          | wstETH    |      1.250280 |             1.306352 |  4.48 % | 95.5 % | 1.00 % |                    229 d |
| Arbitrum       | weETH     |      1.109016 |             1.162193 |  4.79 % | 95.0 % | 1.00 % |                    283 d |
| Monad          | wstETH    |      1.250203 |             1.296369 |  3.69 % | 96.0 % | 1.00 % |                    163 d |
| Ethereum Core  | wstETH    |      1.250280 |             1.307965 |  4.61 % | 95.0 % | 1.00 % |                    269 d |
| Ethereum Core  | rETH      |      1.176508 |             1.228707 |  4.44 % | 95.0 % | 1.00 % |                    228 d |
| Ethereum Core  | sUSDe     |      1.260436 |             1.312696 |  4.15 % | 94.0 % | 2.00 % |                    228 d |
| Ethereum Core  | osETH     |      1.083835 |             1.127640 |  4.04 % | 95.0 % | 1.00 % |                    228 d |
| Ethereum Core  | weETH     |      1.109064 |             1.152185 |  3.89 % | 95.0 % | 1.00 % |                    228 d |
| Plasma         | syrupUSDT |      1.154596 |             1.201640 |  4.07 % | 92.0 % | 4.00 % |                    414 d |
| Ethereum Core  | syrupUSDT |      1.154715 |             1.200802 |  3.99 % | 92.0 % | 4.00 % |                    399 d |
| Ethereum Core  | cbETH     |      1.145032 |             1.184832 |  3.48 % | 95.0 % | 1.00 % |                    228 d |
| Linea          | ezETH     |      1.090060 |             1.149458 |  5.45 % | 93.0 % | 1.00 % |                    229 d |
| Monad          | weETH     |      1.109016 |             1.143951 |  3.15 % | 95.0 % | 1.00 % |                    163 d |
| Mantle         | syrupUSDT |      1.154595 |             1.194211 |  3.43 % | 92.0 % | 4.00 % |                    324 d |
| Avalanche      | sAVAX     |      1.296998 |             1.337391 |  3.11 % | 95.0 % | 1.00 % |                    228 d |
| Gnosis         | sDAI      |      1.268817 |             1.309674 |  3.22 % | 92.0 % | 4.00 % |                    228 d |
| Monad          | sUSDe     |      1.260340 |             1.297145 |  2.92 % | 92.0 % | 4.00 % |                    162 d |
| Gnosis         | wstETH    |      1.250203 |             1.306174 |  4.48 % | 93.0 % | 1.00 % |                    228 d |
| Polygon        | wstETH    |      1.250280 |             1.306230 |  4.47 % | 93.0 % | 1.00 % |                    228 d |

## Specification

The proposal refreshes the `snapshotRatio` and `snapshotTimestamp` for the reserves listed above, anchoring the cap to recent on-chain readings rather than year-old reference points. The new snapshot for each adapter is selected from the historical `getRatio()` series such that all validation predicates of `_setCapParameters` are respected:

- the new timestamp is strictly greater than the stored one,
- is at least `MINIMUM_SNAPSHOT_DELAY` seconds in the past,
- is no more than `MAXIMUM_SNAPSHOT_TERM` (180 days) in the past,
- the new ratio is non-zero, and `snapshotRatio <= currentRatio`.

| Instance       | Asset     | Current SnapshotRatio | New SnapshotRatio     | Current SnapshotTimestamp | New SnapshotTimestamp     |
| -------------- | --------- | --------------------- | --------------------- | ------------------------- | ------------------------- |
| Arbitrum       | weETH     | `1088393341385115561` | `1107994264294011870` | `1771345811` (2026-02-17) | `1794543473` (2026-11-13) |
| Arbitrum       | wstETH    | `1227259738293014024` | `1249055743642801344` | `1771345811` (2026-02-17) | `1794543481` (2026-11-13) |
| Avalanche      | sAVAX     | `1258004893989529449` | `1294427577102247540` | `1776080367` (2026-04-13) | `1794497185` (2026-11-12) |
| Avalanche      | sUSDe     | `1227006247957361173` | `1257748665809615287` | `1776080378` (2026-04-13) | `1794497202` (2026-11-12) |
| Base           | cbETH     | `1123263823685699828` | `1143957809660634204` | `1771307347` (2026-02-17) | `1794585495` (2026-11-13) |
| Base           | weETH     | `1088379838933126642` | `1107994252142483435` | `1771307347` (2026-02-17) | `1794585511` (2026-11-13) |
| Base           | wstETH    | `1227182231483433137` | `1249055743642801344` | `1771307347` (2026-02-17) | `1794585523` (2026-11-13) |
| Ethereum Core  | cbETH     | `1127672723490107311` | `1143957809660634204` | `1776097967` (2026-04-13) | `1794585335` (2026-11-13) |
| Ethereum Core  | osETH     | `1069243791626177773` | `1082895853418940374` | `1776100271` (2026-04-13) | `1794587567` (2026-11-13) |
| Ethereum Core  | rETH      | `1161297025018026367` | `1175671207603478936` | `1776100271` (2026-04-13) | `1794587567` (2026-11-13) |
| Ethereum Core  | sUSDe     | `1227131992751411096` | `1257886063370484119` | `1776098039` (2026-04-13) | `1794499067` (2026-11-12) |
| Ethereum Core  | syrupUSDT | `1099237959474338773` | `1152597603162979318` | `1761301343` (2025-10-24) | `1794585395` (2026-11-13) |
| Ethereum Core  | weETH     | `1092511275951548029` | `1108075171945183061` | `1776098051` (2026-04-13) | `1794585395` (2026-11-13) |
| Ethereum Core  | wstETH    | `1228282498700325540` | `1249147186214455561` | `1772535659` (2026-03-03) | `1794585407` (2026-11-13) |
| Ethereum Prime | tETH      | `1002302911335141630` | `1008036065750874415` | `1748925539` (2025-06-03) | `1794499079` (2026-11-12) |
| Ethereum Prime | wstETH    | `1228282498700325540` | `1249147186214455561` | `1772535659` (2026-03-03) | `1794585407` (2026-11-13) |
| Gnosis         | sDAI      | `1234933736953001411` | `1266494244810519454` | `1776087275` (2026-04-13) | `1794591825` (2026-11-13) |
| Gnosis         | wstETH    | `1231706743820320505` | `1249055743642801344` | `1776087290` (2026-04-13) | `1794591840` (2026-11-13) |
| Linea          | ezETH     | `1076090972297786741` | `1089063045408872681` | `1776040248` (2026-04-13) | `1794514538` (2026-11-12) |
| Linea          | wstETH    | `1231706743820320505` | `1249055743642801344` | `1776040336` (2026-04-13) | `1794514542` (2026-11-12) |
| Mantle         | sUSDe     | `1227013966208500235` | `1257728613880767476` | `1776095860` (2026-04-13) | `1794499060` (2026-11-12) |
| Mantle         | syrupUSDT | `1110788277783283832` | `1152444458210655858` | `1767755099` (2026-01-07) | `1794585472` (2026-11-13) |
| MegaETH        | wstETH    | `1224765524214769828` | `1249055743642801344` | `1768797011` (2026-01-19) | `1794590841` (2026-11-13) |
| Monad          | sUSDe     | `1235842174724291123` | `1257934299434487912` | `1781779295` (2026-06-18) | `1794588022` (2026-11-13) |
| Monad          | weETH     | `1097197043704895136` | `1107994252142483435` | `1781683096` (2026-06-17) | `1794588031` (2026-11-13) |
| Monad          | wstETH    | `1237177964998796368` | `1249055743642801344` | `1781683096` (2026-06-17) | `1794588033` (2026-11-13) |
| Optimism       | wstETH    | `1157105995453941980` | `1249147186214455561` | `1707992685` (2024-02-15) | `1794584773` (2026-11-13) |
| Plasma         | sUSDe     | `1227017473582880624` | `1257730275074529440` | `1776095930` (2026-04-13) | `1794497440` (2026-11-12) |
| Plasma         | syrupUSDT | `1096519278600264915` | `1152446129839448695` | `1760005389` (2025-10-09) | `1794583851` (2026-11-13) |
| Polygon        | wstETH    | `1231787423404290591` | `1249147186214455561` | `1776095275` (2026-04-13) | `1794584856` (2026-11-13) |

Both Ethereum Core and Ethereum Prime markets utilize the same CAPO for [wstETH](https://etherscan.io/address/0xe1D97bF61901B075E9626c8A2340a7De385861Ef), [sUSDe](https://etherscan.io/address/0x42bc86f2f08419280a99d8fbEa4672e7c30a86ec) and [tETH](https://etherscan.io/address/0x85968026294b8f8Fb86d6bF3Cda079f9376aD05A), so a single update to each adapter applies to both markets.

The Ethereum [wstETH](https://etherscan.io/address/0xe1D97bF61901B075E9626c8A2340a7De385861Ef), [weETH](https://etherscan.io/address/0x87625393534d5C102cADB66D37201dF24cc26d4C) and [sUSDe](https://etherscan.io/address/0x42bc86f2f08419280a99d8fbEa4672e7c30a86ec) CAPOs and the Avalanche [sAVAX](https://snowscan.xyz/address/0xB2B332f27e4B7305649a228C31Ed9858c5a6bAD9) CAPO are also used by Aave V4 spokes (wstETH: Main, Bluechip and Lido; weETH: Main and EtherFi; sUSDe: Ethena Correlated and Ethena Ecosystem; sAVAX: AVAX Correlated), so the updated parameters apply to those V4 reserves as well.

## Disclosure

This review was independently prepared by LlamaRisk, a DeFi risk service provider funded in part by the Aave DAO. LlamaRisk is not directly affiliated with the protocol(s) reviewed in this assessment and did not receive any compensation from the protocol(s) or their affiliated entities for this work.

The information provided should not be construed as legal, financial, tax, or professional advice.

## References

- Implementation: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol), [AaveV3EthereumLido](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol), [AaveV3Polygon](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Polygon_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Avalanche_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol), [AaveV3Optimism](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Optimism_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Arbitrum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Base_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol), [AaveV3Gnosis](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Gnosis_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol), [AaveV3Linea](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Linea_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Plasma_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol), [AaveV3Mantle](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Mantle_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol), [AaveV3MegaEth](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3MegaEth_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol), [AaveV3Monad](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Monad_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol), [AaveV3EthereumLido](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol), [AaveV3Polygon](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Polygon_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Avalanche_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol), [AaveV3Optimism](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Optimism_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Arbitrum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Base_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol), [AaveV3Gnosis](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Gnosis_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol), [AaveV3Linea](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Linea_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Plasma_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol), [AaveV3Mantle](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Mantle_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol), [AaveV3MegaEth](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3MegaEth_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol), [AaveV3Monad](https://github.com/aave-dao/aave-proposals-v3/blob/14c2b72ca80624a1207e80985c95973032012bab/src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Monad_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol)
- Snapshot: Direct-to-AIP
- [Discussion](https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3-november-2026/25837)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
