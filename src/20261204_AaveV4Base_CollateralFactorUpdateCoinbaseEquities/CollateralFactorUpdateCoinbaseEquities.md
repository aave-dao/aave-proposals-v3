---
title: "Collateral Factor Update for Coinbase Tokenized Equities on Base"
author: "LlamaRisk"
discussions: "https://governance.aave.com/t/arfc-collateral-factor-update-for-coinbase-tokenized-equities-on-base/26482"
snapshot: "https://snapshot.box/#/s:aavedao.eth/proposal/0xc477e52b43154d7cd9fa799e2af87d3fce389172a3da1a21126e8dd926587b66"
---

## Simple Summary

This AIP proposes to update the collateral factors of the Coinbase tokenized equities on the Aave V4 Equities Hub on Base to the latest market data, under the current version of the collateral factor methodology. Most of the listed stocks have become more volatile since the start of 2026, and six of the eight reserves would move to a lower collateral factor. METAc and TSLAc would keep their current values. Maximum liquidation bonuses, liquidation fees, collateral risk, caps, and the USDC interest rate curve are unchanged.

| Reserve | Recent volatility, annualized | Current Collateral Factor | Proposed Collateral Factor |
| ------- | ----------------------------: | ------------------------: | -------------------------: |
| MSFTc   |                         33.5% |                       79% |                        65% |
| AAPLc   |                         25.0% |                       78% |                        65% |
| GOOGLc  |                         38.3% |                       76% |                        65% |
| AMZNc   |                         36.7% |                       73% |                        65% |
| NVDAc   |                         43.4% |                       70% |                        65% |
| METAc   |                         43.3% |                       65% |                        65% |
| TSLAc   |                         49.2% |                       65% |                        65% |
| SPCXc   |                         69.9% |                       55% |                        53% |

_Source: LlamaRisk and Aave, November 19, 2026_

The new collateral factors would take effect as a new risk configuration on each of the six reserves. No position would be liquidated by the update.

## Motivation

Stock volatility has risen since the start of 2026. The recent volatility of the typical S&P 500 stock, the geometric mean over the index members, has gone from 27.9% to 34.1% a year, and six of the seven stocks behind the Magnificent Seven (Mag7) tokens on the hub have followed, MSFT the most (19.4% to 33.5%) and AAPL the least (22.5% to 25.0%). TSLA, the most volatile of the seven, eased slightly, from 50.6% to 49.2%. Recent volatility weights each daily return more the more recent it is, with half the weight on the last 46 sessions.

The collateral factor of each reserve is derived from its stock's recent volatility, and the proposed values are set on the latest data.

### Collateral Factors

In Aave V4 the collateral factor is both the borrowing limit and the liquidation threshold. For a stock priced 24/5, it has to cover the largest fall from any off-hours price to the lowest price before five minutes past the next regular open, plus a 0.5% allowance for the feed's deviation threshold. The haircut, the fall the collateral factor is built to absorb, is sized so that this fall exceeds it on one night per stock in ten years, with a 2020-type crash counted as one year in ten.

The haircut scales a forecast of the stock's daily volatility over the next year by the size of a once-in-ten-years off-hours fall relative to daily volatility, measured across S&P 500 stocks. The forecast weights the stock's recent moves and pulls them partly toward the market-wide level. The collateral factor is what remains after the haircut, the maximum liquidation bonus, and an allowance for interest while a position waits for liquidation, rounded down to a whole point and capped at 65%.

| Reserve | Recent volatility, annualized | Haircut | Max Liquidation Bonus | Collateral Factor |
| ------- | ----------------------------: | ------: | --------------------: | ----------------: |
| MSFTc   |                         33.5% |  22.84% |                 5.50% |               65% |
| AAPLc   |                         25.0% |  18.15% |                 5.50% |               65% |
| GOOGLc  |                         38.3% |  25.42% |                 5.50% |               65% |
| AMZNc   |                         36.7% |  24.56% |                 5.50% |               65% |
| NVDAc   |                         43.4% |  28.09% |                 5.50% |               65% |
| METAc   |                         43.3% |  28.05% |                 5.50% |               65% |
| TSLAc   |                         49.2% |  30.99% |                 5.50% |               65% |
| SPCXc   |                         69.9% |  42.51% |                 6.50% |               53% |

_Source: LlamaRisk, November 19, 2026_

The 65% maximum sets the collateral factor of MSFTc, AAPLc, GOOGLc, AMZNc, NVDAc, and METAc; at a 5.5% maximum liquidation bonus it corresponds to a minimum haircut of 31.25%. TSLAc's haircut gives 65% directly. SPCXc is not an S&P 500 member, so its haircut uses the larger scale the method sets for stocks outside the index, and, with trading history since June 2026, its forecast leans more on the market-wide level. The interest allowance charges 24% a year over the longest market closure, 92 hours and 35 minutes, which is the top of the hub's USDC rate curve; on SPCXc it includes the reserve's 10% collateral risk.

## Specification

The proposed collateral factors would be added as a new dynamic risk configuration on each of the six reserves, with their current maximum liquidation bonus and liquidation fee. In Aave V4 new positions open under the latest configuration, and an existing position moves to it when it borrows, withdraws, or changes the assets it uses as collateral; such an action goes through only if the position is healthy under the new collateral factors. No position would be liquidated by the update.

The update applies to the [Mag-7 Spoke](https://basescan.org/address/0x17905Db0e4A3514467539956c084180616AE7B8D) of the Equities Hub on Base. Collateral risk, caps, the dynamic liquidation bonus configuration, and the USDC interest rate curve are unchanged.

| Chain | Hub          | Spoke       | Reserve | Current Collateral Factor | Proposed Collateral Factor | Max Liquidation Bonus | Liquidation Fee |
| ----- | ------------ | ----------- | ------- | ------------------------: | -------------------------: | --------------------: | --------------: |
| Base  | Equities Hub | Mag-7 Spoke | AAPLc   |                    78.00% |                     65.00% |                 5.50% |          10.00% |
| Base  | Equities Hub | Mag-7 Spoke | AMZNc   |                    73.00% |                     65.00% |                 5.50% |          10.00% |
| Base  | Equities Hub | Mag-7 Spoke | GOOGLc  |                    76.00% |                     65.00% |                 5.50% |          10.00% |
| Base  | Equities Hub | Mag-7 Spoke | MSFTc   |                    79.00% |                     65.00% |                 5.50% |          10.00% |
| Base  | Equities Hub | Mag-7 Spoke | NVDAc   |                    70.00% |                     65.00% |                 5.50% |          10.00% |
| Base  | Equities Hub | Mag-7 Spoke | SPCXc   |                    55.00% |                     53.00% |                 6.50% |          10.00% |

The ARFC's [addendum](https://governance.aave.com/t/arfc-collateral-factor-update-for-coinbase-tokenized-equities-on-base/26482/3) also sets parameters for NFLXc, MSTRc, and ANTc. These reserves are not yet listed on the Mag-7 Spoke, so their parameters cannot be updated by this proposal. They will be applied at listing by the AIP implementing the [ARFC to expand Coinbase tokenized equities on Base](https://governance.aave.com/t/arfc-expand-coinbase-tokenized-equities-on-base/26441), so these reserves go live with the addendum's values.

## Disclaimer

This review was independently prepared by LlamaRisk, a DeFi risk service provider funded in part by the Aave DAO. LlamaRisk is not directly affiliated with the protocol(s) reviewed in this assessment and did not receive any compensation from the protocol(s) or their affiliated entities for this work.

The information provided should not be construed as legal, financial, tax, or professional advice.

## References

- Implementation: [AaveV4Base](https://github.com/aave-dao/aave-proposals-v3/blob/499bafd7f0d68d8df55d30bb7b2a5c172bbb0db4/src/20261204_AaveV4Base_CollateralFactorUpdateCoinbaseEquities/AaveV4Base_CollateralFactorUpdateCoinbaseEquities_20261204.sol)
- Tests: [AaveV4Base](https://github.com/aave-dao/aave-proposals-v3/blob/499bafd7f0d68d8df55d30bb7b2a5c172bbb0db4/src/20261204_AaveV4Base_CollateralFactorUpdateCoinbaseEquities/AaveV4Base_CollateralFactorUpdateCoinbaseEquities_20261204.t.sol)
- [Snapshot](https://snapshot.box/#/s:aavedao.eth/proposal/0xc477e52b43154d7cd9fa799e2af87d3fce389172a3da1a21126e8dd926587b66)
- [Discussion](https://governance.aave.com/t/arfc-collateral-factor-update-for-coinbase-tokenized-equities-on-base/26482)
- [Addendum: NFLXc, MSTRc, and ANTc](https://governance.aave.com/t/arfc-collateral-factor-update-for-coinbase-tokenized-equities-on-base/26482/3)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
