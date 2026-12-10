---
title: "Onboard USDC to Aave V3 Plasma"
author: "@TokenLogic"
discussions: "https://governance.aave.com/t/direct-to-aip-asset-listing-usdc-plasma/26438"
---

## Simple Summary

## Motivation

## Specification

The table below illustrates the configured risk parameters for **USDC**

| Parameter                 |                                      Value |
| ------------------------- | -----------------------------------------: |
| Borrowable                |                                    ENABLED |
| Collateral Enabled        |                                       true |
| Supply Cap (USDC)         |                                 50,000,000 |
| Borrow Cap (USDC)         |                                 45,000,000 |
| LTV                       |                                       75 % |
| LT                        |                                       78 % |
| Liquidation Bonus         |                                      4.5 % |
| Liquidation Protocol Fee  |                                       10 % |
| Reserve Factor            |                                       10 % |
| Base Variable Borrow Rate |                                        0 % |
| Variable Slope 1          |                                      4.1 % |
| Variable Slope 2          |                                       10 % |
| Uoptimal                  |                                       90 % |
| Flashloanable             |                                    ENABLED |
| Oracle                    | 0x4723A2273808d8bA0c9844309ff6deFDb904fE96 |

## References

- Implementation: [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261209_AaveV3Plasma_AaveV3PlasmaUSDCListing/AaveV3Plasma_AaveV3PlasmaUSDCListing_20261209.sol)
- Tests: [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261209_AaveV3Plasma_AaveV3PlasmaUSDCListing/AaveV3Plasma_AaveV3PlasmaUSDCListing_20261209.t.sol)
- [Discussion](https://governance.aave.com/t/direct-to-aip-asset-listing-usdc-plasma/26438)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
