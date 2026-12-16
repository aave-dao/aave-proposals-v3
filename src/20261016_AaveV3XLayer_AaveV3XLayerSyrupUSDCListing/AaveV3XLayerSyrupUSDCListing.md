---
title: "Onboard syrupUSDC to Aave V3 X Layer"
author: "@TokenLogic"
discussions: https://governance.aave.com/t/direct-to-aip-asset-listing-syrupusdc-x-layer/25855
---

## Simple Summary

This proposal onboards syrupUSDC to Aave V3 X Layer as collateral only in a new stablecoin-borrowing E-Mode, not outside it.

## Motivation

Update, 1 December 2026: We updated the market and oracle parameters to reflect [LlamaRisk’s recommendations](https://governance.aave.com/t/direct-to-aip-asset-listing-syrupusdc-x-layer/25855/2). In its [30 November addendum](https://governance.aave.com/t/direct-to-aip-asset-listing-syrupusdc-x-layer/25855/3), LlamaRisk confirmed that Maple met all three conditions and supports listing syrupUSDC on Aave V3 X Layer. The original market data and loan book figures are from October 2026.

## **syrupUSDC**

syrupUSDC is Maple Finance's yield-bearing USDC token. Users deposit USDC into Maple's Syrup pool on Ethereum and receive syrupUSDC. Maple lends the pooled USDC to institutional borrowers through overcollateralized loans. Interest accrues to the token's exchange rate against USDC.

The token is an ERC-4626 vault on Ethereum. Chainlink CCIP bridges it to Solana, Monad, Arc, Base, and Arbitrum, among other chains: syrupUSDC is locked on Ethereum and minted on the destination chain.

syrupUSDC is already listed on Aave V3 Monad and Aave V3 Base, as collateral within a syrupUSDC / Stablecoins E-Mode, and on Aave V4 Arc, on the Maple SyrupUSDC spoke of the Core Hub.

## **Supply and Adoption**

As of 16 Oct 2026, syrupUSDC has 889.7M tokens outstanding (about $1.06B at the current exchange rate) across six chains.

Supply grew from about 60M in March 2025 to over 1B by October 2025, peaking at 1.66B in March 2026. It has since settled at 0.8–0.9B. Since mid-2026, new supply has come mainly from Monad, where syrupUSDC grew from its May 2026 launch to 136.1M, and from Arc, live since September 2026.

## **Yield Profile**

syrupUSDC has accrued yield since June 2024. Over the past 12 months, its trailing 30-day APY eased from 6.8% in October 2025 to a low of 4.3% in April 2026. Since then, it has remained in a narrow \~4.4%–5.2% range, and it now stands at 5.1%.

Over the past three months, the daily APY has a mean of 5.02%, a median of 4.98% and a standard deviation of 0.22pp.

The yield is predictable and stable, making syrupUSDC a good fit for a stablecoin carry trade on Aave. Users can post syrupUSDC in the E-Mode and borrow stablecoins while the borrow rate stays below syrupUSDC's yield. This creates sustained borrowing demand for X Layer's stablecoin reserves.

## Loan Book and Collateral

As of 16 Oct 2026, the pool has $1,036M of loans outstanding:

- BTC-backed: $797.8M (20 loans)
- XRP-backed: $96.6M (2 loans)
- ETH-backed: $50.8M (3 loans)
- T-Bills (Superstate USTB and PYUSD): $71.0M
- AMM: $20.0M

These loans are backed by $1,749M of collateral, 78% of it BTC.

The BTC-, ETH- and XRP-backed loans total $945.2M of principal, secured by $1,657.8M in collateral. That is an average collateralization level of about 175%. Over half of that principal sits at a collateralization level of 190% or more; 29% ($277M) sits between 119% and 150%.

## Value Proposition

syrupUSDC's 30-day APY is \~5.1%, above the borrow rates of X Layer's main stablecoin markets. Users can loop that spread into a leveraged carry position.

This listing creates stable, sticky borrowing demand for X Layer's stablecoin reserves, increasing utilization and supply rates and attracting additional stablecoin deposits.

Maple seeded a [USDC/syrupUSDC pool on Uniswap v4](https://app.uniswap.org/explore/pools/xlayer/0x8239a526695581e6e1daa455117718b5e2f864949b370d0a5c28dcaa0448a03f) on X Layer. On 30 November 2026, the pool held $1.99M in total liquidity. About $1M in USDC was available to liquidators selling syrupUSDC within 1% of Maple’s exit rate.

## Specification

## **Asset Details**

| Field                       | Value                                                                                                                            |
| --------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| Asset                       | syrupUSDC                                                                                                                        |
| Network                     | X Layer                                                                                                                          |
| syrupUSDC Address (X Layer) | [`0xD503b0581aa504e75B345bF4Cb8c359D8D1a042f`](https://www.oklink.com/xlayer/address/0xD503b0581aa504e75B345bF4Cb8c359D8D1a042f) |
| Token Standard              | ERC-4626 vault on Ethereum, bridged via Chainlink CCIP                                                                           |

### **Proposed Market Configuration**

The proposed configuration follows LlamaRisk’s recommendations.

| Parameter                | Value                   |
| ------------------------ | ----------------------- |
| Asset                    | syrupUSDC               |
| Borrowable               | No                      |
| Collateral Enabled       | No                      |
| Supply Cap               | 50,000,000              |
| Borrow Cap               | 1                       |
| Debt Ceiling             | N/A                     |
| LTV                      | 0%                      |
| LT                       | 0%                      |
| Liquidation Bonus        | 0%                      |
| Liquidation Protocol Fee | 10%                     |
| Flashloanable            | Yes                     |
| Variable Base            | 0%                      |
| Variable Slope 1         | 10%                     |
| Variable Slope 2         | 300%                    |
| Uoptimal                 | 45%                     |
| Reserve Factor           | 50%                     |
| E-Mode Category          | syrupUSDC / Stablecoins |

syrupUSDC is not borrowable, so LlamaRisk gave no values for the borrow cap, the interest rate parameters and the reserve factor. The values in the table are the default values that the payload sets for a non-borrowable asset.

### **E-Mode Configuration**

E-Mode: syrupUSDC / Stablecoins

Isolated: False

| Parameter             | syrupUSDC | USD₮0 | USDG | USDC | GHO |
| --------------------- | --------- | ----- | ---- | ---- | --- |
| Collateral            | Yes       | No    | No   | No   | No  |
| Borrowable            | No        | Yes   | Yes  | Yes  | Yes |
| Max LTV               | 90.00%    | \-    | \-   | \-   | \-  |
| Liquidation Threshold | 92.00%    | \-    | \-   | \-   | \-  |
| Liquidation Bonus     | 4.00%     | \-    | \-   | \-   | \-  |

## Oracle

syrupUSDC will be priced through a Dynamic CAPO adapter. The adapter takes the syrupUSDC/USDC exchange rate and multiplies it by a capped USDC/USD price.

The adapter has two components:

**USDC/USD price**

A Chainlink USDC/USD feed is live on X Layer at [`0xB8a08c178D96C315FbFB5661ABD208477391BC40`](https://www.oklink.com/xlayer/address/0xB8a08c178D96C315FbFB5661ABD208477391BC40). Aave V3 X Layer already uses it for the USDC reserve, through the Capped USDC/USD adapter [`0x26AD1207EAA39F74FAC725599ce1c431C80eF6cC`](https://www.oklink.com/xlayer/address/0x26AD1207EAA39F74FAC725599ce1c431C80eF6cC) with a 1.04 price cap. We propose reusing that adapter as the base price feed.

### syrupUSDC/USDC exchange rate

A Chainlink syrupUSDC/USDC Exchange Rate feed is live on X Layer at [`0x04c00259887Cc94764DF190c8D3663c765618204`](https://www.oklink.com/xlayer/address/0x04c00259887Cc94764DF190c8D3663c765618204). It relays the exchange rate from the syrupUSDC vault on Ethereum.

| Parameter                     | Value                                                                                                                                                                     |
| ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Oracle                        | Dynamic CAPO Adapter ([`0x728468E6972A72d36Fd5B998A09748CA8C699025`](https://www.oklink.com/xlayer/address/0x728468E6972A72d36Fd5B998A09748CA8C699025))                   |
| Base Price Feed               | Capped USDC/USD ([`0x26AD1207EAA39F74FAC725599ce1c431C80eF6cC`](https://www.oklink.com/xlayer/address/0x26AD1207EAA39F74FAC725599ce1c431C80eF6cC), price cap 1.04 USD)    |
| Ratio Provider                | Chainlink syrupUSDC/USDC Exchange Rate ([`0x04c00259887Cc94764DF190c8D3663c765618204`](https://www.oklink.com/xlayer/address/0x04c00259887Cc94764DF190c8D3663c765618204)) |
| `maxYearlyRatioGrowthPercent` | 8.05%                                                                                                                                                                     |
| `MINIMUM_SNAPSHOT_DELAY`      | 7 days                                                                                                                                                                    |
| `snapshotRatio`               | 1193754836047506488                                                                                                                                                       |
| `snapshotTimestamp`           | 1795030933                                                                                                                                                                |

## **Next Steps**

1. Gather feedback from the community.
2. Using the Direct-to-AIP process, incorporate feedback from the Risk Service Provider and the Technical Service Provider.
3. Deposit at least $150 worth of syrupUSDC into the Aave Short Executor on X Layer before the market goes live, as required by [Aave Governance Framework v2](https://governance.aave.com/t/arfc-governance-framework-v2/25348).
4. Escalate to the AIP Voting stage.

## Disclaimer

TokenLogic is an active service provider to the Aave DAO, the beneficiary of stream 100086 and the KPI as outlined in this [publication](https://governance.aave.com/t/arfc-service-provider-compensation-reform-for-v4-alignment/23246). The scope of this engagement is available via this forum [proposal](https://governance.aave.com/t/arfc-tokenlogic-phase-ii-extension/24846).

TokenLogic supports and maintains an independent [delegate voting platform](https://governance.aave.com/t/tokenlogic-delegate-platform/12516) within the Aave community.

TokenLogic and associated entities have no undisclosed material conflicts of interest at the time of submission.

## References

- Implementation: [AaveV3XLayer](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261016_AaveV3XLayer_AaveV3XLayerSyrupUSDCListing/AaveV3XLayer_AaveV3XLayerSyrupUSDCListing_20261016.sol)
- Tests: [AaveV3XLayer](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261016_AaveV3XLayer_AaveV3XLayerSyrupUSDCListing/AaveV3XLayer_AaveV3XLayerSyrupUSDCListing_20261016.t.sol)
- [Discussion](https://governance.aave.com/t/direct-to-aip-asset-listing-syrupusdc-x-layer/25855)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
