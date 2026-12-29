---
title: "Volatile Asset Interest Rate Adjustments"
author: "@TokenLogic"
discussions: "https://governance.aave.com/t/direct-to-aip-volatile-asset-interest-rate-adjustments/26698"
---

## Simple Summary

TokenLogic proposes interest rate updates for volatile borrowable assets across Aave V3 and V4, covering 13 reserves open to borrowing and 37 reserves closed to new borrowing. Assets are grouped into three tiers, each with its own base rate, Slope1, uOptimal and Slope2. Reserves with deprecated borrowing receive a base rate 10 percentage points above their tier. BTC assets that are open to borrowing follow a separate curve.

## Motivation

### Overview

Aave’s borrow curves on volatile assets do not price the risk that lending these assets carries for the protocol. When a borrowed volatile asset rises in price relative to the collateral, the borrower’s debt grows against it, and liquidating that debt depends on how deep the asset’s market is. The current curves also barely differ between assets whose liquidity and volatility differ widely. This AIP aims to adjust borrow rates of volatile assets to better reflect their risk and demand.

### LlamaRisk’s Core repositioning

LlamaRisk’s ARFC [Repositioning Aave V3 Core Around Established & Liquid Collateral](https://governance.aave.com/t/26191) passed Snapshot and was executed on 28 November 2026. It narrows Ethereum Core to established, liquid collateral: it freezes LBTC and other collateral, raises reserve factors on frozen reserves and approves liquidation threshold reductions. It does not change interest rate curves, apart from a contingent WETH base rate increase that this proposal leaves to it.

The ARFC removes LBTC, which was the main reason to borrow BTC on Core. Shorting is the use that remains, and the tiered curves price volatile borrowing in line with the risk shorting carries for the protocol. Volatile reserves where borrowing has been deprecated get a higher rate so remaining positions wind down. The change also replaces older configurations that no longer fit how these assets are used.

### Tiers and curve design

Volatile debt is riskier when prices move quickly or markets are thin. One curve would overprice BTC or underprice long-tail assets. The three tiers reflect DEX depth, market cap and volatility. Tier 1 groups BTC and BNB. Tier 2 groups LINK, UNI, GNO and POL. Tier 3 groups ARB, S, CRV, RPL, OP, CAKE, LDO, SNX, SUSHI, ENS, 1INCH, BAL, DPI, KNC, MKR, GHST, ZK, SCR, STG, FXS, METIS and CELO. WAVAX and X Layer xSOL are not included because their debt mainly funds liquid staking loops.

At the utilization these reserves run at, the base is almost the entire borrow rate, so the base drives the cost. Slope1 stays small relative to the base, so the rate changes little up to the kink. A lower uOptimal keeps more of each reserve available for suppliers to withdraw and for liquidators to redeem seized collateral. Above the kink, Slope2 takes the rate to 50%, 75% or 100% at full utilization, where the supply rate is high enough to draw new supply and the cost of the position pushes borrowers to repay.

BTC reserves open to borrowing are an exception to Tier 1 and follow their own curve. The lower BTC curve reflects how BTC borrowers use the debt and respond to its cost, as discussed in the BTC borrowing section.

### Active reserves

The tiered curves cover volatile assets open to borrowing across Aave V3 and V4 that do not cover a particular use case. BTC reserves open to borrowing are treated separately and follow their own curve, shown in the last row of the table.

| Tier | Base | Slope1 | uOptimal | Slope2 | Rate at 100% utilization |
| ---- | ---- | ------ | -------- | ------ | ------------------------ |
| 1    | 6%   | 1.5%   | 60%      | 42.5%  | 50%                      |
| 2    | 10%  | 2.5%   | 45%      | 62.5%  | 75%                      |
| 3    | 20%  | 5%     | 35%      | 75%    | 100%                     |
| BTC  | 1%   | 4%     | 60%      | 45%    | 50%                      |

### Deprecated reserves

Frozen reserves, reserves with borrowing disabled and reserves with a borrow cap of 1 that carry debt get a base 10 percentage points above their tier’s base, so the remaining debt is repaid or migrated. Slope1 and uOptimal follow the tier, and the borrow rate at 100% utilization matches the tier rate. LST reserves are excluded. Borrowers on these reserves have a 15-day notice period from the publication of this proposal before the new curves apply.

| Tier | Base | Slope1 | uOptimal | Slope2 | Rate at 100% utilization |
| ---- | ---- | ------ | -------- | ------ | ------------------------ |
| 1    | 16%  | 1.5%   | 60%      | 32.5%  | 50%                      |
| 2    | 20%  | 2.5%   | 45%      | 52.5%  | 75%                      |
| 3    | 30%  | 5%     | 35%      | 65%    | 100%                     |

### BTC borrowing

#### Why BTC is analyzed separately

BTC accounts for 96% of the debt on volatile reserves open to borrowing, $67.7M of $70.8M. How BTC borrowers respond to a higher rate therefore determines most of this proposal’s effect on revenue. The other volatile reserves open to borrowing hold $3.1M of debt, and their tier rate follows the risk of lending the asset.

This section covers what BTC is borrowed for, what the alternatives cost and which borrowers are likely to stay. The goal of this analysis is to identify a BTC rate that raises revenue while keeping this debt on Aave.

#### Use cases and current borrowers

Borrowers use BTC debt for different purposes, and each purpose has its own alternative to Aave. For example, in a short, the comparison is Aave’s rate against perpetual futures funding. Grouping the debt by use case helps us determine how much of it depends on the BTC rate.

Each wallet’s BTC debt is assigned by the collateral behind it. Debt counts as a yield strategy when the borrowed BTC was traced into another lender or a BTC yield product.

| Use case               | Collateral                                | Main alternative                         | Share of BTC debt |
| ---------------------- | ----------------------------------------- | ---------------------------------------- | ----------------- |
| BTC/BTC debt           | Plain BTC (WBTC, cbBTC, BTCB and similar) | Selling part of the BTC collateral       | 52.5%             |
| ETH/BTC pair trade     | ETH and ETH LSTs                          | Long ETH and short BTC perpetual futures | 24.3%             |
| Short BTC              | Stablecoins                               | Short BTC perpetual futures              | 13.9%             |
| Yield strategy         | Not BTC                                   | Other lenders                            | 8.2%              |
| Yield-bearing BTC loop | LBTC, eBTC and similar                    | Other lenders, or closing the loop       | 0.9%              |
| Other                  | Other assets                              |                                          | 0.3%              |

Half of the debt is BTC/BTC debt. These borrowers earn no yield on the position and have kept borrowing at about 0.3%; these positions would be better off selling a portion of their collateral instead of borrowing BTC on Aave. Pair trades and shorts make up 38% of the debt and can move to perpetual futures. Both groups hold long-standing positions. On Ethereum Core, 44% of BTC debt has been held for more than a year, indicating sticky positions that generally prefer staying on Aave despite cheaper alternatives. Yield strategies and loops depend the most on the rate; in fact, most of it is highly active and was borrowed in the last 30 days.

#### Alternatives and their rates

A borrower moves only when another protocol allows the same position to exist at a significantly lower cost. Each use case has its own different competitor, so the comparison that matters depends on what the debt is for.

BTC/BTC debt is the only position with no competing venue, since they remain unprofitable regardless of the rate. However, if borrowing on Aave becomes too expensive, we expect the borrowers to close.

Other lending markets matter for yield strategies and loops, which need the BTC loan itself. SparkLend, Fluid and Venus all lend BTC at similar rates between 0 and 1%. However, they all present significantly different levels of liquidity between them. Given that the demand for these positions is limited in size, and the covered competitors would be able to house a full debt migration, we don’t expect available liquidity to be a moat for Aave on BTC lending.

Perpetual futures matter for shorts and ETH/BTC pair trades, 38% of the debt. A BTC short on perpetual futures gets paid by funding, an annualized 5.4% over the last 90 days and 3.5% over the last year, so a short on Aave pays more than the same short on perpetual futures no matter what rate is set. These positions likely value the ability to remain on-chain and are willing to pay a premium to do so. However, other lending markets that offer the same structure as Aave present a ceiling to the rate for these positions. A long ETH, short BTC position on perpetual futures earned net funding of 1.54% over the last 90 days. On Aave, the same pair nets about 2.0% on wstETH collateral, making it the least sensitive position on this list.

| Venue                 | Asset              | Borrow rate                 | Available to borrow |
| --------------------- | ------------------ | --------------------------- | ------------------- |
| Aave V3 Ethereum Core | WBTC               | 0.32% today, 1.14% proposed | $2.2B               |
| SparkLend             | cbBTC              | 0.33%                       | $85.8M              |
| Fluid                 | WBTC               | 0.34%                       | $54.3M              |
| Venus                 | BTCB               | 0.84%                       | $239.0M             |
| Binance               | BTC short          | -5.4% (90-day mean)         |                     |
| Binance               | ETH/BTC pair-trade | -1.54% (90-day mean)        |                     |

On the Tier 1 curve, Aave would charge about 6%, the highest rate among these venues, and would likely experience meaningful debt loss. As such, we recommend a more conservative change, moving the base to 1%, which keeps Aave’s rate within about 0.3 to 0.8 percentage points of other lenders.

#### Expected behaviour

Given the use cases and alternatives above, we expect a 6% rate to make Aave uncompetitive for BTC borrowing. We estimate that every group of borrowers stays at a rate between 0.3% and 0.8%. The lower end is today’s rate and matches SparkLend and Fluid at 0.33% to 0.34%. The upper end is where the ETH/BTC pair stops paying more on Aave than on perpetual futures: the wstETH collateral earns 2.35%, so above a 0.8% BTC rate the pair nets less than the 1.54% it earned on perpetual futures over the last 90 days. Venus, at 0.84%, sits at the same level.

BTC borrowing currently earns minimal revenue, so we chose a curve that sets the rate at about 1.1% at current utilization, above that range, to measure how sensitive this demand is to the rate. With this change, we expect the following reaction from each participant:

- BTC/BTC debt (52.5%): these borrowers earn no yield on the position and have kept borrowing at about 0.3%, mostly in long-held positions. Their cost rises by about 0.8 percentage points, and we expect part of this debt to close.
- ETH/BTC pair trades (24.3%): the pair nets about 1.2% on Aave against 1.54% on perpetual futures, so we expect some of these positions to move to perpetual futures.
- Shorts (13.9%): a short on Aave pays more than the same short on perpetual futures, and these positions have stayed on Aave. Their cost rises by about 0.8 percentage points, so we expect limited migration to competitors.
- Yield strategies (8.2%): these are the most active positions, and most were opened in the last 30 days. Most are expected to move to SparkLend or Fluid, which charge about 0.33%.
- Yield-bearing BTC loops (0.9%): collateral earning 1.11% no longer covers a 1.14% borrow rate, and with their collateral deprecated, we expect these loops to unwind.

We estimate the fall in BTC debt at between 10% and 40%, with 20% as a central case.

### Revenue impact

Active BTC reserves have $67.7M of debt. They earn $128.6k a year today. On the BTC curve with a [75% reserve factor](https://governance.aave.com/t/direct-to-aip-reserve-factor-updates-across-aave-v3-and-v2-markets/26249), they would earn $465.3k a year with a 20% fall in debt. Annual revenue for WBTC on Ethereum Core would rise from $71.6k to $310.8k. At current debt, annual revenue for the other active reserves would rise from $2.5k to $55.2k. Deprecated reserves earn $40.0k a year today. They would earn $290.5k a year while their $2.8M of debt remains outstanding.

## Specification

### Active reserves

| Instance         | Asset | Tier | Current base | Recommended base | Current Slope1 | Recommended Slope1 | Current uOptimal | Recommended uOptimal | Current Slope2 | Recommended Slope2 |
| ---------------- | ----- | ---- | ------------ | ---------------- | -------------- | ------------------ | ---------------- | -------------------- | -------------- | ------------------ |
| V3 Ethereum Core | LINK  | 2    | 0%           | 10%              | 7%             | 2.5%               | 45%              | 45%                  | 300%           | 62.5%              |
| V3 BNB Chain     | WBNB  | 1    | 0%           | 6%               | 7%             | 1.5%               | 45%              | 60%                  | 300%           | 42.5%              |

### BTC reserves

| Instance         | Asset  | Current base | Recommended base | Current Slope1 | Recommended Slope1 | Current uOptimal | Recommended uOptimal | Current Slope2 | Recommended Slope2 |
| ---------------- | ------ | ------------ | ---------------- | -------------- | ------------------ | ---------------- | -------------------- | -------------- | ------------------ |
| V3 Ethereum Core | cbBTC  | 0.25%        | 1%               | 4%             | 4%                 | 80%              | 60%                  | 60%            | 45%                |
| V3 Ethereum Core | cirBTC | 0.25%        | 1%               | 4%             | 4%                 | 80%              | 60%                  | 60%            | 45%                |
| V3 Ethereum Core | WBTC   | 0.25%        | 1%               | 2.5%           | 4%                 | 80%              | 60%                  | 300%           | 45%                |
| V3 Arbitrum      | WBTC   | 0.5%         | 1%               | 4%             | 4%                 | 80%              | 60%                  | 300%           | 45%                |
| V3 Base          | cbBTC  | 0.5%         | 1%               | 4%             | 4%                 | 80%              | 60%                  | 60%            | 45%                |
| V4 Ethereum Core | cirBTC | 0.25%        | 1%               | 4%             | 4%                 | 80%              | 60%                  | 60%            | 45%                |
| V3 Avalanche     | BTC.b  | 0%           | 1%               | 4%             | 4%                 | 80%              | 60%                  | 80%            | 45%                |
| V3 X Layer       | xBTC   | 0%           | 1%               | 2.75%          | 4%                 | 80%              | 60%                  | 40%            | 45%                |
| V3 BNB Chain     | BTCB   | 0.5%         | 1%               | 7%             | 4%                 | 45%              | 60%                  | 300%           | 45%                |
| V3 Polygon       | WBTC   | 0.5%         | 1%               | 4%             | 4%                 | 80%              | 60%                  | 300%           | 45%                |
| V3 Optimism      | WBTC   | 0.5%         | 1%               | 4%             | 4%                 | 80%              | 60%                  | 300%           | 45%                |

The forum post also lists V4 Arc Core cirBTC (base 0.25% to 1%, Slope1 4%, uOptimal 80% to 60%, Slope2 60% to 45%). This AIP does not include it: Aave V4 on Arc has no governance execution path, so the Aave Security Council will execute that change.

### Deprecated reserves

#### Tier 1

| Instance         | Asset  | Current base | Recommended base | Current Slope1 | Recommended Slope1 | Current uOptimal | Recommended uOptimal | Current Slope2 | Recommended Slope2 |
| ---------------- | ------ | ------------ | ---------------- | -------------- | ------------------ | ---------------- | -------------------- | -------------- | ------------------ |
| V3 Ethereum Core | FBTC   | 0.5%         | 16%              | 4%             | 1.5%               | 45%              | 60%                  | 300%           | 32.5%              |
| V3 Ethereum Core | LBTC   | 0%           | 16%              | 4%             | 1.5%               | 45%              | 60%                  | 300%           | 32.5%              |
| V3 Ethereum Core | tBTC   | 0.25%        | 16%              | 4%             | 1.5%               | 80%              | 60%                  | 60%            | 32.5%              |
| V3 Base          | tBTC   | 0.5%         | 16%              | 4%             | 1.5%               | 45%              | 60%                  | 60%            | 32.5%              |
| V3 Avalanche     | WBTC.e | 0.5%         | 16%              | 4%             | 1.5%               | 45%              | 60%                  | 300%           | 32.5%              |
| V3 Linea         | WBTC   | 0.5%         | 16%              | 7%             | 1.5%               | 45%              | 60%                  | 300%           | 32.5%              |

#### Tier 2

| Instance         | Asset  | Current base | Recommended base | Current Slope1 | Recommended Slope1 | Current uOptimal | Recommended uOptimal | Current Slope2 | Recommended Slope2 |
| ---------------- | ------ | ------------ | ---------------- | -------------- | ------------------ | ---------------- | -------------------- | -------------- | ------------------ |
| V3 Ethereum Core | UNI    | 0%           | 20%              | 7%             | 2.5%               | 45%              | 45%                  | 300%           | 52.5%              |
| V3 Arbitrum      | LINK   | 0%           | 20%              | 7%             | 2.5%               | 45%              | 45%                  | 300%           | 52.5%              |
| V3 Avalanche     | LINK.e | 0%           | 20%              | 7%             | 2.5%               | 45%              | 45%                  | 300%           | 52.5%              |
| V3 Polygon       | LINK   | 0%           | 20%              | 7%             | 2.5%               | 45%              | 45%                  | 300%           | 52.5%              |
| V3 Optimism      | LINK   | 0%           | 20%              | 7%             | 2.5%               | 45%              | 45%                  | 300%           | 52.5%              |
| V3 Gnosis        | GNO    | 0%           | 20%              | 15%            | 2.5%               | 80%              | 45%                  | 80%            | 52.5%              |
| V3 Polygon       | WPOL   | 0%           | 20%              | 5%             | 2.5%               | 75%              | 45%                  | 100%           | 52.5%              |

#### Tier 3

| Instance         | Asset | Current base | Recommended base | Current Slope1 | Recommended Slope1 | Current uOptimal | Recommended uOptimal | Current Slope2 | Recommended Slope2 |
| ---------------- | ----- | ------------ | ---------------- | -------------- | ------------------ | ---------------- | -------------------- | -------------- | ------------------ |
| V3 Ethereum Core | 1INCH | 0%           | 30%              | 9%             | 5%                 | 45%              | 35%                  | 300%           | 65%                |
| V3 Ethereum Core | BAL   | 20%          | 30%              | 15%            | 5%                 | 45%              | 35%                  | 40%            | 65%                |
| V3 Ethereum Core | CRV   | 3%           | 30%              | 10%            | 5%                 | 45%              | 35%                  | 150%           | 65%                |
| V3 Ethereum Core | ENS   | 0%           | 30%              | 9%             | 5%                 | 45%              | 35%                  | 300%           | 65%                |
| V3 Ethereum Core | FXS   | 20%          | 30%              | 9%             | 5%                 | 45%              | 35%                  | 40%            | 65%                |
| V3 Ethereum Core | KNC   | 20%          | 30%              | 9%             | 5%                 | 45%              | 35%                  | 40%            | 65%                |
| V3 Ethereum Core | LDO   | 0%           | 30%              | 7%             | 5%                 | 45%              | 35%                  | 300%           | 65%                |
| V3 Ethereum Core | MKR   | 0%           | 30%              | 7%             | 5%                 | 45%              | 35%                  | 300%           | 65%                |
| V3 Ethereum Core | RPL   | 5%           | 30%              | 8.5%           | 5%                 | 80%              | 35%                  | 100%           | 65%                |
| V3 Ethereum Core | SNX   | 6%           | 30%              | 15%            | 5%                 | 45%              | 35%                  | 150%           | 65%                |
| V3 Ethereum Core | STG   | 20%          | 30%              | 7%             | 5%                 | 45%              | 35%                  | 40%            | 65%                |
| V3 Arbitrum      | ARB   | 0%           | 30%              | 7%             | 5%                 | 45%              | 35%                  | 300%           | 65%                |
| V3 BNB Chain     | Cake  | 0%           | 30%              | 7%             | 5%                 | 45%              | 35%                  | 300%           | 65%                |
| V3 Polygon       | BAL   | 20%          | 30%              | 15%            | 5%                 | 45%              | 35%                  | 40%            | 65%                |
| V3 Polygon       | CRV   | 3%           | 30%              | 10%            | 5%                 | 45%              | 35%                  | 150%           | 65%                |
| V3 Polygon       | DPI   | 20%          | 30%              | 10%            | 5%                 | 45%              | 35%                  | 40%            | 65%                |
| V3 Polygon       | GHST  | 20%          | 30%              | 7%             | 5%                 | 45%              | 35%                  | 40%            | 65%                |
| V3 Polygon       | SUSHI | 0%           | 30%              | 7%             | 5%                 | 45%              | 35%                  | 300%           | 65%                |
| V3 Optimism      | OP    | 0%           | 30%              | 7%             | 5%                 | 45%              | 35%                  | 300%           | 65%                |
| V3 Sonic         | wS    | 5%           | 30%              | 4%             | 5%                 | 80%              | 35%                  | 80%            | 65%                |
| V3 Celo          | CELO  | 0%           | 30%              | 10%            | 5%                 | 45%              | 35%                  | 150%           | 65%                |
| V3 Scroll        | SCR   | 20%          | 30%              | 7%             | 5%                 | 45%              | 35%                  | 40%            | 65%                |
| V3 ZKsync        | ZK    | 5%           | 30%              | 9%             | 5%                 | 45%              | 35%                  | 300%           | 65%                |
| V3 Metis         | Metis | 5%           | 30%              | 7%             | 5%                 | 45%              | 35%                  | 300%           | 65%                |

## Disclaimer

TokenLogic is an active service provider to the Aave DAO, the beneficiary of stream 100086 and the KPI as outlined in this [publication](https://governance.aave.com/t/arfc-service-provider-compensation-reform-for-v4-alignment/23246). The scope of this engagement is available via this forum [proposal](https://governance.aave.com/t/arfc-tokenlogic-phase-ii/23223).

TokenLogic supports and maintains an independent [delegate voting platform](https://governance.aave.com/t/tokenlogic-delegate-platform/12516) within the Aave community.

TokenLogic and associated entities have no undisclosed material conflicts of interest at the time of submission.

## References

- Implementation: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Ethereum_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3BNB](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3BNB_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3Polygon](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Polygon_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Arbitrum_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Base_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV4Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV4Ethereum_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Avalanche_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3XLayer](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3XLayer_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3Optimism](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Optimism_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3Linea](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Linea_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3Gnosis](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Gnosis_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3Sonic](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Sonic_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3Celo](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Celo_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3Scroll](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Scroll_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3ZkSync](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/zksync/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216.sol), [AaveV3Metis](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Metis_VolatileAssetInterestRateAdjustments_20261216.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Ethereum_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3BNB](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3BNB_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3Polygon](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Polygon_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Arbitrum_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Base_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV4Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV4Ethereum_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Avalanche_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3XLayer](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3XLayer_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3Optimism](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Optimism_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3Linea](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Linea_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3Gnosis](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Gnosis_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3Sonic](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Sonic_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3Celo](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Celo_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3Scroll](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Scroll_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3ZkSync](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/zksync/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216.t.sol), [AaveV3Metis](https://github.com/aave-dao/aave-proposals-v3/blob/d38631534ca5d731602057cadcb8da8e2928b664/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Metis_VolatileAssetInterestRateAdjustments_20261216.t.sol)
- [Discussion](https://governance.aave.com/t/direct-to-aip-volatile-asset-interest-rate-adjustments/26698)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
