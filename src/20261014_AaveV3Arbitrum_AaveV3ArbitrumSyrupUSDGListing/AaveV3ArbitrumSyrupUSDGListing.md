---
title: "Onboard syrupUSDG to Aave V3 Arbitrum"
author: "@TokenLogic"
discussions: "https://governance.aave.com/t/direct-to-aip-asset-listing-syrupusdg-arbitrum/25851"
---

## Simple Summary

TokenLogic proposes onboarding syrupUSDG to Aave V3 Arbitrum as collateral only within a new stablecoin-borrowing E-Mode. Input from the Risk and Technical Service Providers is requested.

## Motivation

Update, 1 December 2026: We updated the market and oracle parameters to reflect [LlamaRisk’s recommendations](https://governance.aave.com/t/direct-to-aip-asset-listing-syrupusdg-arbitrum/25851/2). In its [30 November addendum](https://governance.aave.com/t/direct-to-aip-asset-listing-syrupusdg-arbitrum/25851/3), LlamaRisk confirmed that Maple met both conditions and supports listing syrupUSDG once USDG is listed on Aave V3 Arbitrum. The market data and loan book figures below are as of October 2026.

## **syrupUSDG**

syrupUSDG is Maple Finance's yield-bearing USDG token. Users deposit USDG into Maple's Syrup pool on Ethereum and receive syrupUSDG. Maple lends a portion of the pooled USDG to institutional borrowers through overcollateralized loans. Interest accrues to the token's exchange rate against USDG, so the token is non-rebasing.

The token is an ERC-4626 vault on Ethereum. Chainlink CCIP bridges it to Robinhood Chain and Arbitrum: syrupUSDG is locked on Ethereum and minted on the destination chain. syrupUSDG is already deployed on Arbitrum and listed as collateral on Aave V4 Ethereum, on the Maple SyrupUSDG spoke of the Global Dollar Hub.

## Supply and Adoption

Since supply started growing in late June 2026, syrupUSDG has reached 213.3M tokens across three chains:

- Robinhood Chain: 137.9M (65%)
- Ethereum: 51.5M (24%)
- Arbitrum: 24.0M (11%)

Supply has grown steadily, from about 90M in early July to over 200M by October.

Arbitrum is the newest deployment. The token contract went live on 10 Sep 2026, but bridged supply only started in early October. It then grew from under 0.5M on 5 Oct to 24.0M by 13 Oct. Most of that Arbitrum supply is used as collateral on Morpho.

## Yield Profile

syrupUSDG's yield has been stable since it began accruing on 26 Jun 2026. The trailing 30-day APY has remained in the \~4.7%–5.4% range.

Daily APY has a mean of 5.00%, a median of 5.01% and a standard deviation of 0.39pp over 97 days.

Because the yield is predictable and stable, syrupUSDG suits a stablecoin carry trade on Aave. Users can post syrupUSDG in the E-Mode and borrow stablecoins while the borrow rate stays below syrupUSDG's yield. That creates sustained borrowing demand for Arbitrum's stablecoin reserves.

## Loan Book and Collateral

The USDG Maple loans from the syrupUSDG pool mainly go to institutional borrowers and are overcollateralized. Historically, most of the book has been BTC-backed, with $164.4M of BTC collateral. Since mid-September, Maple has also issued ETH-backed loans, now with $30.6M of ETH collateral.

As of 13 Oct 2026, the BTC- and ETH-backed loans total $105.2M of principal, secured by $195.0M in collateral. That is an average collateralization level of about 185%.

## Value Proposition

syrupUSDG's 30-day APY is \~4.9%, above the borrow rates of Arbitrum's main stablecoin markets: USDC 3.64% and USD₮0 4.31%. Users can loop that spread into a leveraged carry position. USDC is Arbitrum's deepest market, with $200.9M supplied, and offers a +1pp spread.

This listing creates stable, sticky borrowing demand for Arbitrum's stablecoin reserves, which increases utilization. It also lets Aave capture syrupUSDG carry demand that already exists on Arbitrum.

syrupUSDG also has local liquidity on Arbitrum: a syrupUSDG/USDG Uniswap v4 pool with $1M of liquidity, created on 2 Oct 2026. That makes it easier for borrowers to enter and exit positions and for liquidators to close positions.

## Specification

## **Asset Details**

| Field                        | Value                                                                                                                  |
| ---------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| Asset                        | syrupUSDG                                                                                                              |
| Network                      | Arbitrum                                                                                                               |
| syrupUSDG Address (Arbitrum) | [`0xE1B0dC5A21b10f1634fBfbE9976fBA2Ee2e1c762`](https://arbiscan.io/address/0xE1B0dC5A21b10f1634fBfbE9976fBA2Ee2e1c762) |
| Token Standard               | ERC-4626 vault on Ethereum, bridged via Chainlink CCIP                                                                 |

### **Proposed Market Configuration**

The proposed configuration follows LlamaRisk’s recommendations.

| Parameter                | Value                   |
| ------------------------ | ----------------------- |
| Asset                    | syrupUSDG               |
| Borrowable               | No                      |
| Collateral Enabled       | No                      |
| Supply Cap               | 20,000,000              |
| Borrow Cap               | 1                       |
| Debt Ceiling             | \-                      |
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
| E-Mode Category          | syrupUSDG / Stablecoins |

Borrowing of syrupUSDG is disabled, so the borrow cap, reserve factor and interest rate values have no effect.

The payload adds syrupUSDG to LlamaGuard Caps ([aave-dao/aave-proposals-v3#1267](https://github.com/aave-dao/aave-proposals-v3/pull/1267)) with a hard maximum of 1 and a $15M buffer ceiling, like the other reserves that cannot be borrowed. The payload requires LlamaGuard Caps to be active first.

### **E-Mode Configuration**

E-Mode: syrupUSDG / Stablecoins

Isolated: False

| Parameter             | syrupUSDG | USDC | USD₮0 | GHO | USDG\* |
| --------------------- | --------- | ---- | ----- | --- | ------ |
| Collateral            | Yes       | No   | No    | No  | No     |
| Borrowable            | No        | Yes  | Yes   | Yes | Yes    |
| Max LTV               | 90.00%    | \-   | \-    | \-  | \-     |
| Liquidation Threshold | 92.00%    | \-   | \-    | \-  | \-     |
| Liquidation Bonus     | 4.00%     | \-   | \-    | \-  | \-     |

\*_USDG was listed on Aave V3 Arbitrum on 16 December 2026 through the [\[Direct-to-AIP\] Asset Listing USDG Arbitrum](https://governance.aave.com/t/direct-to-aip-asset-listing-usdg-arbitrum/25811) proposal._

## Oracle

syrupUSDG will be priced through a Dynamic CAPO adapter. The adapter multiplies the syrupUSDG/USDG exchange rate by a capped USDG/USD price.

The adapter has two components, both based on Chainlink feeds already live on Arbitrum:

### **USDG/USD price**

Chainlink USDG/USD feed is live on Arbitrum at [`0xE9Bd4Ca2CDacb56cd06c9C4C5231e69c33340B3c`](https://arbiscan.io/address/0xE9Bd4Ca2CDacb56cd06c9C4C5231e69c33340B3c). Aave V3 Arbitrum prices USDG with this feed through a Capped USDG/USD adapter with a 1.04 price cap, matching other Aave instances. We propose using that adapter as the base price feed.

### **syrupUSDG/USDG exchange rate**

Chainlink syrupUSDG/USDG Exchange Rate feed is live on Arbitrum at [`0x6b1aBf37cFB16deedD27D7C23168e7dF4feD8AFF`](https://arbiscan.io/address/0x6b1aBf37cFB16deedD27D7C23168e7dF4feD8AFF). It relays the exchange rate from the syrupUSDG vault on Ethereum.

| Parameter                   | Value                                                                                                                                                           |
| --------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Oracle                      | Dynamic CAPO Adapter ([`0x1cCb178FDC1e2D4016BD423a5d48226835D2AfB6`](https://arbiscan.io/address/0x1cCb178FDC1e2D4016BD423a5d48226835D2AfB6))                   |
| Base Price Feed             | Capped USDG/USD ([`0xf6bDD632625425cE368Bb19Af5A01C3C0344EB1D`](https://arbiscan.io/address/0xf6bDD632625425cE368Bb19Af5A01C3C0344EB1D), price cap 1.04 USD)    |
| Ratio Provider              | Chainlink syrupUSDG/USDG Exchange Rate ([`0x6b1aBf37cFB16deedD27D7C23168e7dF4feD8AFF`](https://arbiscan.io/address/0x6b1aBf37cFB16deedD27D7C23168e7dF4feD8AFF)) |
| maxYearlyRatioGrowthPercent | 8.45%                                                                                                                                                           |
| MINIMUM_SNAPSHOT_DELAY      | 7 days                                                                                                                                                          |
| snapshotRatio               | 1019635407322790450                                                                                                                                             |
| snapshotTimestamp           | 1795104631                                                                                                                                                      |

## **Next Steps**

1. Gather feedback from the community.
2. Using the Direct-to-AIP process, incorporate feedback from the Risk Service Provider and the Technical Service Provider.
3. Deposit at least $150 worth of syrupUSDG into the Aave Short Executor on Arbitrum before the market goes live, as required by [Aave Governance Framework v2](https://governance.aave.com/t/arfc-governance-framework-v2/25348).
4. Escalate to the AIP Voting stage.

## Disclaimer

TokenLogic is an active service provider to the Aave DAO, the beneficiary of stream 100086 and the KPI as outlined in this [publication](https://governance.aave.com/t/arfc-service-provider-compensation-reform-for-v4-alignment/23246). The scope of this engagement is available via this forum [proposal](https://governance.aave.com/t/arfc-tokenlogic-phase-ii-extension/24846).

TokenLogic supports and maintains an independent [delegate voting platform](https://governance.aave.com/t/tokenlogic-delegate-platform/12516) within the Aave community.

TokenLogic and associated entities have no undisclosed material conflicts of interest at the time of submission.

## References

- Implementation: [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261014_AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing/AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014.sol)
- Tests: [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261014_AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing/AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014.t.sol)
- [Discussion](https://governance.aave.com/t/direct-to-aip-asset-listing-syrupusdg-arbitrum/25851)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
