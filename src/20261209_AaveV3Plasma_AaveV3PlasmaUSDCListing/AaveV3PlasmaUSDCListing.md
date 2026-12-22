---
title: "Onboard USDC to Aave V3 Plasma"
author: "@TokenLogic"
discussions: "https://governance.aave.com/t/direct-to-aip-asset-listing-usdc-plasma/26438"
---

## Simple Summary

This proposal seeks to onboard native USDC as a supported asset on the Aave V3 Plasma Instance.

Circle deployed USDC natively on Plasma on August 28, 2026, alongside EURC, the Cross-Chain Transfer Protocol, and Bridge Kit. This proposal expands the stablecoin offering on Aave V3 Plasma and gives users an additional highly liquid, fiat-backed asset for supplying, borrowing, and collateral use, configured in line with USDT0.

## Motivation

On August 28, 2026, Circle [announced](https://www.circle.com/blog/now-available-usdc-eurc-cctp-and-bridge-kit-on-plasma) native USDC on Plasma, along with institutional on and off ramps through Circle Mint. Circle issues native USDC on Plasma, fully reserved and redeemable 1:1 for US dollars through eligible Circle channels. CCTP enables native USDC to be transferred between Plasma and other supported networks without relying on wrapped or third-party bridged representations.

Aave V3 Plasma is today a USDT0-centric market. USDT0 is the only fiat-backed stablecoin listed and carries roughly $603M of supply against $552M of borrows (about 92% utilisation), with USDe and GHO as the other borrowable stablecoins. Every stablecoin-borrowing eMode category on the instance points to USDT0.

Onboarding USDC to Aave V3 Plasma would:

- Add a second fiat-backed stablecoin to the instance, reducing single-issuer concentration on the stablecoin side of the book.
- Provide an additional asset for lending and borrowing alongside USDT0, USDe, and GHO.
- Increase the stablecoin borrowing liquidity available to the existing USDe, sUSDe, weETH, syrupUSDT, WXPL, GHO and PT-sUSDe eMode categories.
- Enable users and institutions to access native USDC liquidity supported by Circle Mint and CCTP infrastructure, and to move USDC between Plasma and other Aave deployments (Ethereum, Base, Arbitrum, Avalanche, X Layer) via CCTP.

Plasma is a stablecoin-focused network, and the arrival of Circle's native issuance gives Aave V3 Plasma direct access to the second largest stablecoin without bridge dependencies.

## Specification

The table below illustrates the configured risk parameters for **USDC**

| Parameter                 |                                      Value |
| ------------------------- | -----------------------------------------: |
| Borrowable                |                                    ENABLED |
| Collateral Enabled        |                                       true |
| Supply Cap (USDC)         |                                 50,000,000 |
| Borrow Cap (USDC)         |                                 45,000,000 |
| LTV                       |                                        0 % |
| LT                        |                                       78 % |
| Liquidation Bonus         |                                      4.5 % |
| Liquidation Protocol Fee  |                                       10 % |
| Reserve Factor            |                                       10 % |
| Base Variable Borrow Rate |                                        0 % |
| Variable Slope 1          |                                      4.7 % |
| Variable Slope 2          |                                       10 % |
| Uoptimal                  |                                       90 % |
| Flashloanable             |                                    ENABLED |
| Oracle                    | 0x4723A2273808d8bA0c9844309ff6deFDb904fE96 |

### eMode Configuration

We propose adding USDC as a **borrowable asset** to the eight current-generation eMode categories on Plasma in which USDT0 is borrowable today. This proposal does not modify the collateral, LTV, LT, or Liquidation Bonus parameters for any category; it only adds USDC as a borrowable asset to each mentioned eMode.

| eMode | Label                                   | Collateral                | Borrowable (current) | Max LTV | LT     | LB     |
| ----- | --------------------------------------- | ------------------------- | -------------------- | ------- | ------ | ------ |
| 1     | USDe Stablecoins                        | USDe                      | USDT0                | 90.00%  | 93.00% | 2.00%  |
| 2     | sUSDe Stablecoins                       | USDe, sUSDe               | USDT0, GHO           | 90.00%  | 92.00% | 4.00%  |
| 4     | weETH Stablecoins                       | weETH                     | USDT0                | 77.50%  | 80.00% | 7.50%  |
| 11    | syrupUSDT/USDT0                         | syrupUSDT                 | USDT0                | 90.00%  | 92.00% | 4.00%  |
| 12    | WXPL Stablecoins                        | WXPL                      | USDT0                | 50.00%  | 55.00% | 10.00% |
| 17    | GHO\_\_USDT0                            | GHO                       | USDT0                | 94.00%  | 96.00% | 2.00%  |
| 19    | syrupUSDT_GHO\_\_USDT0                  | syrupUSDT, GHO            | USDT0                | 90.00%  | 92.00% | 4.00%  |
| 25    | sUSDe_PT_sUSDe_22OCT2026\_\_Stablecoins | sUSDe, PT-sUSDe-22OCT2026 | USDT0, USDe, GHO     | 90.00%  | 92.00% | 4.02%  |

### Oracle

A Chainlink **USDC/USD Price Feed** is already available on Plasma Mainnet.

| Parameter                      | Value                                        |
| ------------------------------ | -------------------------------------------- |
| Feed                           | USDC / USD                                   |
| Network                        | Plasma Mainnet                               |
| Chainlink Oracle               | `0xe3D6f313aeebC2d4ff780C2850f5cA95c85fAFA4` |
| Heartbeat / Deviation          | 86400s / 0.3%                                |
| CAPO Adapter (Capped USDC/USD) | `0x4723A2273808d8bA0c9844309ff6deFDb904fE96` |

Chainlink identifies this feed as `USDC/USD-RefPrice-DF-Plasma-001`.

We propose pricing USDC through the Chainlink USDC/USD feed wrapped in a CAPO stable adapter (PriceCapAdapterStable, deployed at `0x4723A2273808d8bA0c9844309ff6deFDb904fE96`) with the upward price deviation capped at 4% ($1.04), in line with LlamaRisk's recommendation for USDC on X Layer and identical to the cap of the `Capped USDT/USD` adapter (`0xdBbB0b5DD13E7AC9C56624834ef193df87b022c3`) currently used for USDT0 on Plasma. The final oracle configuration is to be confirmed by the relevant Aave Risk and Technical Service Providers.

## References

- Implementation: [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261209_AaveV3Plasma_AaveV3PlasmaUSDCListing/AaveV3Plasma_AaveV3PlasmaUSDCListing_20261209.sol)
- Tests: [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261209_AaveV3Plasma_AaveV3PlasmaUSDCListing/AaveV3Plasma_AaveV3PlasmaUSDCListing_20261209.t.sol)
- [Discussion](https://governance.aave.com/t/direct-to-aip-asset-listing-usdc-plasma/26438)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
