---
title: "Ethena E-Mode Consolidation on Aave V3"
author: "@TokenLogic"
discussions: "https://governance.aave.com/t/direct-to-aip-ethena-e-mode-consolidation-on-aave-v3/26304"
---

## Simple Summary

This AIP sets a common set of reference e-modes for Ethena collateral on Aave V3 Core, Plasma, Mantle, Monad and Avalanche: 91% LTV and 93% LT for USDe against stablecoins, and 90% LTV and 92% LT for sUSDe against stablecoins.

Legacy collateral on Core and Plasma is retired through per-asset LTV-zero flags while keeping existing LTs, except Plasma #21, whose LT returns from 93.1% to 93%, and Plasma #23, which is aligned to the sUSDe reference parameters. The AIP also retires the matured PTs on Monad and in X Layer #7 and #8, and removes USDe borrowing from Avalanche #4.

## Motivation

Several legacy Ethena PT e-modes continue to accept USDe or sUSDe after their PTs have matured. Their parameters and borrowable assets differ from the reference e-modes, so users with similar collateral can face different parameters. Across Core #10, #29 and #34 and Plasma #13 and #21, legacy USDe e-modes account for approximately $709M of collateral and $637M of debt. Most of these categories offer 91% LTV, while Plasma #21 offers 91.1%, compared with 90% in the existing USDe reference modes on both markets. A common reference configuration reduces the number of categories used for these positions.

Figures at the November 10, 2026 snapshot (Core block 26,387,055, Plasma block 37,400,956) cover all wallets with USDe or sUSDe enabled as collateral in the listed categories. Debt is those wallets' total debt, including debt supported by other collateral.

Per-asset LTV-zero flags stop legacy collateral from supporting new borrowing while each category keeps its LT, so existing health factors are unchanged, except for the Plasma #21 and #23 changes below. A position borrowing USDC, USDT or USDT0 that wants to keep borrowing moves to the reference e-mode in a single transaction; USDe and USDtb debt is not permitted there.

Plasma #23 moves from 90.1% / 92.1% to 90% / 92%, in line with the sUSDe reference mode Plasma #2. This lowers health factors by about 0.001 and liquidates no positions at the snapshot. The LT of legacy Plasma #21 returns from 93.1% to 93%, in line with the reference mode Plasma #1. The lowest resulting health factor at the snapshot is 1.008, so no position is liquidated.

The retirement list includes Core and Plasma categories that permit USDe borrowing against USDe, sUSDe or their matured PTs, with LTs of up to 96%. USDe is also removed from the borrowable assets of Avalanche #4, where about $1.4k of USDe is borrowed in total.

## Specification

### Part A: Reference E-Mode Parameters

Liquidation bonuses, collateral membership, borrowable assets, and isolation flags remain unchanged, except that USDe is removed from Avalanche #4's borrowable assets.

| Market    | E-Mode              | Current LTV / LT | Proposed LTV / LT | Liquidation Bonus | Borrowable Assets              |
| --------- | ------------------- | ---------------- | ----------------- | ----------------- | ------------------------------ |
| Core      | 11: USDe Stablecoin | 90% / 93%        | 91% / 93%         | 2%                | USDC, USDT                     |
| Plasma    | 1: USDe Stablecoins | 90% / 93%        | 91% / 93%         | 2%                | USDT0                          |
| Mantle    | 2: USDe Stablecoins | 90% / 93%        | 91% / 93%         | 2%                | USDT0, USDC, GHO               |
| Avalanche | 3: USDe/Stablecoin  | 89% / 92%        | 91% / 93%         | 2%                | USDC, USDt, GHO                |
| Avalanche | 4: sUSDe/Stablecoin | 89% / 91%        | 90% / 92%         | 4%                | USDC, USDt, GHO (USDe removed) |
| Plasma    | 21: legacy USDe     | 91.1% / 93.1%    | 91.1% / 93%       | unchanged         | unchanged                      |
| Plasma    | 23: legacy sUSDe    | 90.1% / 92.1%    | 90% / 92%         | unchanged         | unchanged                      |

Core #2, Plasma #2, Mantle #1 and Monad #2 already provide 90% LTV and 92% LT for their sUSDe reference configurations and require no parameter changes.

### New Monad USDe Reference E-Mode

| Parameter             | Configuration          |
| --------------------- | ---------------------- |
| Label                 | `USDe__Stablecoins`    |
| Collateral            | USDe                   |
| LTV                   | 91%                    |
| Liquidation Threshold | 93%                    |
| Liquidation Bonus     | 2%                     |
| Borrowable Assets     | USDT0, USDC, AUSD, GHO |
| Isolated              | No                     |

### Part B: Legacy Collateral Retirement

Each entry sets the asset's per-asset LTV-zero flag in the listed categories. Membership and isolation are unchanged, and category parameters are unchanged except for Plasma #21 and #23 (Part A).

| Market | Asset              | E-Mode Categories                                 |
| ------ | ------------------ | ------------------------------------------------- |
| Core   | USDe               | 10, 12, 19, 20, 29, 30, 34, 35                    |
| Core   | sUSDe              | 8, 17, 24, 31, 32, 36, 37, 38, 39, 44, 45, 47, 48 |
| Plasma | USDe               | 13, 14, 21, 22                                    |
| Plasma | sUSDe              | 15, 16, 23, 24, 25, 26                            |
| Plasma | PT-sUSDe-22OCT2026 | 25, 26                                            |

PT-srUSDe-22OCT2026 in Core #47 and #48 was already flagged LTV zero by the [Repositioning Aave V3 Core Around Established & Liquid Collateral](https://governance.aave.com/t/arfc-repositioning-aave-v3-core-around-established-liquid-collateral/26191) AIP, so it is not included here.

### Part C: Other Legacy Collateral

| Market  | Asset             | E-Mode Categories | Treatment                                                     |
| ------- | ----------------- | ----------------- | ------------------------------------------------------------- |
| Monad   | PT-AUSD-8OCT2026  | 5                 | LTV-zero flag set; expired at 00:00 UTC on October 8, 2026.   |
| Monad   | PT-AUSD-17DEC2026 | 6                 | LTV-zero flag set; expired at 00:00 UTC on December 17, 2026. |
| X Layer | PT-USDG-29OCT2026 | 7, 8              | LTV-zero flag set; expired at 00:00 UTC on October 29, 2026.  |

X Layer #9 is left unchanged so October PT positions can roll into the February PT, and its October PT is flagged by the next USDG rollover. Together, Parts B and C set 37 per-asset LTV-zero flags.

### Future PT Rollovers

To keep this from building up again, we propose that each future PT rollover payload will also set LTV zero on every PT that has matured by the time it executes, in all e-modes where it is collateral. Once every PT in an e-mode has matured, the same payload flags the spot asset in that e-mode. Liquidation thresholds stay unchanged. PTs are flagged only after maturity, so no user has to sell a PT before it redeems at par.

## Disclaimer

TokenLogic is an active service provider to the Aave DAO, the beneficiary of stream [100086](https://aave.tokenlogic.xyz/financials/expenses) and the KPI as outlined in this [publication](https://governance.aave.com/t/arfc-service-provider-compensation-reform-for-v4-alignment/23246). The scope of this engagement is available via this forum [proposal](https://governance.aave.com/t/arfc-tokenlogic-phase-ii-extension/24846).

TokenLogic supports and maintains an independent [delegate voting platform](https://governance.aave.com/t/tokenlogic-delegate-platform/12516) within the Aave community.

TokenLogic and associated entities have no undisclosed material conflicts of interest at the time of submission.

## References

- Implementation: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/0cfc1b17fa38a7dac970a097d6282c484c386afb/src/20261111_Multi_EthenaEModeConsolidationOnAaveV3/AaveV3Ethereum_EthenaEModeConsolidationOnAaveV3_20261111.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/0cfc1b17fa38a7dac970a097d6282c484c386afb/src/20261111_Multi_EthenaEModeConsolidationOnAaveV3/AaveV3Plasma_EthenaEModeConsolidationOnAaveV3_20261111.sol), [AaveV3Mantle](https://github.com/aave-dao/aave-proposals-v3/blob/0cfc1b17fa38a7dac970a097d6282c484c386afb/src/20261111_Multi_EthenaEModeConsolidationOnAaveV3/AaveV3Mantle_EthenaEModeConsolidationOnAaveV3_20261111.sol), [AaveV3Monad](https://github.com/aave-dao/aave-proposals-v3/blob/0cfc1b17fa38a7dac970a097d6282c484c386afb/src/20261111_Multi_EthenaEModeConsolidationOnAaveV3/AaveV3Monad_EthenaEModeConsolidationOnAaveV3_20261111.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/0cfc1b17fa38a7dac970a097d6282c484c386afb/src/20261111_Multi_EthenaEModeConsolidationOnAaveV3/AaveV3Avalanche_EthenaEModeConsolidationOnAaveV3_20261111.sol), [AaveV3XLayer](https://github.com/aave-dao/aave-proposals-v3/blob/0cfc1b17fa38a7dac970a097d6282c484c386afb/src/20261111_Multi_EthenaEModeConsolidationOnAaveV3/AaveV3XLayer_EthenaEModeConsolidationOnAaveV3_20261111.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/0cfc1b17fa38a7dac970a097d6282c484c386afb/src/20261111_Multi_EthenaEModeConsolidationOnAaveV3/AaveV3Ethereum_EthenaEModeConsolidationOnAaveV3_20261111.t.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/0cfc1b17fa38a7dac970a097d6282c484c386afb/src/20261111_Multi_EthenaEModeConsolidationOnAaveV3/AaveV3Plasma_EthenaEModeConsolidationOnAaveV3_20261111.t.sol), [AaveV3Mantle](https://github.com/aave-dao/aave-proposals-v3/blob/0cfc1b17fa38a7dac970a097d6282c484c386afb/src/20261111_Multi_EthenaEModeConsolidationOnAaveV3/AaveV3Mantle_EthenaEModeConsolidationOnAaveV3_20261111.t.sol), [AaveV3Monad](https://github.com/aave-dao/aave-proposals-v3/blob/0cfc1b17fa38a7dac970a097d6282c484c386afb/src/20261111_Multi_EthenaEModeConsolidationOnAaveV3/AaveV3Monad_EthenaEModeConsolidationOnAaveV3_20261111.t.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/0cfc1b17fa38a7dac970a097d6282c484c386afb/src/20261111_Multi_EthenaEModeConsolidationOnAaveV3/AaveV3Avalanche_EthenaEModeConsolidationOnAaveV3_20261111.t.sol), [AaveV3XLayer](https://github.com/aave-dao/aave-proposals-v3/blob/0cfc1b17fa38a7dac970a097d6282c484c386afb/src/20261111_Multi_EthenaEModeConsolidationOnAaveV3/AaveV3XLayer_EthenaEModeConsolidationOnAaveV3_20261111.t.sol)
- Snapshot: Direct-to-AIP
- [Discussion](https://governance.aave.com/t/direct-to-aip-ethena-e-mode-consolidation-on-aave-v3/26304)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
