---
title: "Expand Coinbase Tokenized Equities on Base"
author: "LlamaRisk"
discussions: "https://governance.aave.com/t/arfc-expand-coinbase-tokenized-equities-on-base/26441"
snapshot: "https://snapshot.box/#/s:aavedao.eth/proposal/0xf17a31524dcdba99714f7e7283f2c05c22050257168f5f18f2fb4eb09e4fe8fd"
---

## Simple Summary

This AIP proposes to expand the Aave V4 Equities Hub on Base with seven Coinbase tokenized equities as collateral: Netflix (NFLXc), Oracle (ORCLc), Palantir Technologies (PLTRc), Advanced Micro Devices (AMDc), ServiceNow (NOWc), Strategy (MSTRc) and Anthropic (ANTc). They join the Mag-7 Spoke as collateral only, with USDC as the only borrowable asset, under the same market structure as the Magnificent Seven (Mag7) tokens and SPCXc already listed.

All seven are CB Certificates issued by Coinbase Onchain SPV Ltd on the same Base stack as the listed reserves: the B20 token standard and Coinbase's Token Supply Manager. Each is to be priced by a Chainlink feed on the 24/5 template of the existing reserves.

Following the [addendum](https://governance.aave.com/t/arfc-collateral-factor-update-for-coinbase-tokenized-equities-on-base/26482/3), the collateral factor of NFLXc moves to 60%, MSTRc moves to a 40% collateral factor with an 8% maximum liquidation bonus and a halved add cap, and the add cap of ANTc is lowered to USD 1M.

| Reserve | Collateral Factor | Max Liquidation Bonus | Collateral Risk |            Add Cap |
| ------- | ----------------: | --------------------: | --------------: | -----------------: |
| NFLXc   |               60% |                 5.50% |              0% | 79,038 (USD 5.00M) |
| ORCLc   |               58% |                 5.50% |              0% | 42,378 (USD 5.00M) |
| PLTRc   |               58% |                 5.50% |              0% | 29,617 (USD 5.00M) |
| AMDc    |               49% |                 5.50% |              0% |  9,704 (USD 5.00M) |
| NOWc    |               50% |                 5.50% |              0% | 50,195 (USD 5.00M) |
| MSTRc   |               40% |                 8.00% |             10% | 20,649 (USD 2.50M) |
| ANTc    |               45% |                 6.50% |             10% | 10,291 (USD 1.00M) |

_Source: LlamaRisk, November 26, 2026_

## Motivation

- Broaden the collateral on the hub with large US equities. The first five are S&P 500 constituents, Strategy is listed on Nasdaq outside the index, and Anthropic began trading on Nasdaq on November 19, 2026. The six with a trading history trade between USD 1.8B and 10.9B a day in their cash markets.
- Add collateral issued under the same program, token standard and price feed design as the existing reserves, so the hub's market structure, liquidation routes and oracle setup apply without change.
- Let borrowers on the pooled spoke hold more diversified collateral, with each asset keeping its own collateral factor.

## Specification

### Market Composition

NFLXc, ORCLc, PLTRc, AMDc, NOWc, MSTRc, and ANTc join the [Mag-7 Spoke](https://basescan.org/address/0x17905Db0e4A3514467539956c084180616AE7B8D), which holds the seven Magnificent Seven tokens and SPCXc as collateral, with USDC as the only borrowable asset. A user can post any combination of the fifteen tokens and borrow USDC against it, with each token counted at its own collateral factor. The equities are collateral only.

### Hub Asset Configuration

Each of the seven tokens is listed on the Equities Hub with the configuration of SPCXc, the latest collateral-only asset on the hub, read at Base block 68,130,315. No Tokenization Spoke is deployed for them. As on every listed equity, the Treasury Spoke is registered on each asset as the fee receiver, with an unlimited add cap and a draw cap of 0.

| Chain | Hub                                                                                     | Fee Receiver                                                                              | Liquidity Fee | Interest Rate Strategy                                                                                                | Optimal Usage Ratio | Base Drawn Rate | Rate Growth Before Optimal | Rate Growth After Optimal |
| ----- | --------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- | ------------: | --------------------------------------------------------------------------------------------------------------------- | ------------------: | --------------: | -------------------------: | ------------------------: |
| Base  | [Equities Hub](https://basescan.org/address/0xa4d5947Eb727A052bae69C593FfC84247EC9864E) | [Treasury Spoke](https://basescan.org/address/0x5F8d0102F5B51Fae6DE9d2F2561bda63Fb5Db674) |         0.00% | [0x3b0c5FbEff9d32fB6bB706bACc988c88b1871770](https://basescan.org/address/0x3b0c5FbEff9d32fB6bB706bACc988c88b1871770) |              99.00% |           0.00% |                      0.00% |                     0.00% |

### Spoke Parameters

The liquidation fee is 10%, as on the listed reserves. Collateral risk is 0% for NFLXc, ORCLc, PLTRc, AMDc, and NOWc and 10% for MSTRc and ANTc, the spoke's USDC reserve carries a risk premium threshold of 1,100%, and liquidators can receive collateral as shares on every reserve.

| Chain | Hub          | Spoke       | Reserve | Collateral Factor | Max Liquidation Bonus | Borrowable | Collateral Risk | Liquidation Fee | Risk Premium Threshold | Receive Shares |
| ----- | ------------ | ----------- | ------- | ----------------: | --------------------: | ---------- | --------------: | --------------: | ---------------------: | -------------- |
| Base  | Equities Hub | Mag-7 Spoke | NFLXc   |            60.00% |                 5.50% | FALSE      |           0.00% |          10.00% |                  0.00% | TRUE           |
| Base  | Equities Hub | Mag-7 Spoke | ORCLc   |            58.00% |                 5.50% | FALSE      |           0.00% |          10.00% |                  0.00% | TRUE           |
| Base  | Equities Hub | Mag-7 Spoke | PLTRc   |            58.00% |                 5.50% | FALSE      |           0.00% |          10.00% |                  0.00% | TRUE           |
| Base  | Equities Hub | Mag-7 Spoke | AMDc    |            49.00% |                 5.50% | FALSE      |           0.00% |          10.00% |                  0.00% | TRUE           |
| Base  | Equities Hub | Mag-7 Spoke | NOWc    |            50.00% |                 5.50% | FALSE      |           0.00% |          10.00% |                  0.00% | TRUE           |
| Base  | Equities Hub | Mag-7 Spoke | MSTRc   |            40.00% |                 8.00% | FALSE      |          10.00% |          10.00% |                  0.00% | TRUE           |
| Base  | Equities Hub | Mag-7 Spoke | ANTc    |            45.00% |                 6.50% | FALSE      |          10.00% |          10.00% |                  0.00% | TRUE           |

_Source: LlamaRisk, November 26, 2026_

### Dynamic Liquidation Bonus Configuration

The spoke's liquidation configuration is unchanged by the listing.

| Chain | Hub          | Spoke       | Liquidation Bonus Factor | Target Health Factor | Health Factor For Max Bonus |
| ----- | ------------ | ----------- | -----------------------: | -------------------: | --------------------------: |
| Base  | Equities Hub | Mag-7 Spoke |                   90.00% |                 1.24 |                        0.90 |

### Add and Draw Caps

| Chain | Hub          | Spoke       | Reserve | Add Cap | Draw Cap |
| ----- | ------------ | ----------- | ------- | ------: | -------: |
| Base  | Equities Hub | Mag-7 Spoke | NFLXc   |  79,038 |        0 |
| Base  | Equities Hub | Mag-7 Spoke | ORCLc   |  42,378 |        0 |
| Base  | Equities Hub | Mag-7 Spoke | PLTRc   |  29,617 |        0 |
| Base  | Equities Hub | Mag-7 Spoke | AMDc    |   9,704 |        0 |
| Base  | Equities Hub | Mag-7 Spoke | NOWc    |  50,195 |        0 |
| Base  | Equities Hub | Mag-7 Spoke | MSTRc   |  20,649 |        0 |
| Base  | Equities Hub | Mag-7 Spoke | ANTc    |  10,291 |        0 |

At the adjusted collateral factors and caps, the six reserves of the ARFC support USD 14.7M of USDC debt, and ANTc USD 0.45M, against the spoke's unchanged USDC draw cap of USD 21M.

### Interest Rate Curve

The curve is the Equities Hub's live USDC curve and is unchanged by the listing.

| Chain | Hub          | Asset | Base Drawn Rate | Rate Growth Before Optimal | Rate Growth After Optimal | Optimal Usage Ratio | Liquidity Fee |
| ----- | ------------ | ----- | --------------: | -------------------------: | ------------------------: | ------------------: | ------------: |
| Base  | Equities Hub | USDC  |           0.00% |                      4.00% |                    20.00% |              90.00% |        10.00% |

### Price Feeds

Each reserve will be priced directly by the Chainlink total return feed for its token, on the 24/5 template of the listed Coinbase reserves. All seven feeds are live. USDC is priced by the hub's [capped USDC/USD source](https://basescan.org/address/0xC7d0f8dCC1F860ca752054c59Ea82Ba2A5AaB50c) through the stable price cap adapter, with the cap set at 1.04.

| Reserve | Token                                                                                                                 | Price feed                                                                                                            |
| ------- | --------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| NFLXc   | [0xb20000000000000000000058B8c947e44011dFE6](https://basescan.org/address/0xb20000000000000000000058B8c947e44011dFE6) | [0x47B87f45bD4b579c39384BfDEc9B22aF43946E23](https://basescan.org/address/0x47B87f45bD4b579c39384BfDEc9B22aF43946E23) |
| ORCLc   | [0xb200000000000000000000347AFbA223D7B6b63C](https://basescan.org/address/0xb200000000000000000000347AFbA223D7B6b63C) | [0xA38eE6B67F266FdAcAcf7555226C792c75104687](https://basescan.org/address/0xA38eE6B67F266FdAcAcf7555226C792c75104687) |
| PLTRc   | [0xb2000000000000000000007d16372840dF4dAbbe](https://basescan.org/address/0xb2000000000000000000007d16372840dF4dAbbe) | [0xe4A7ae370fbaed5B05F9bA1af56D2B5E10c8A0a5](https://basescan.org/address/0xe4A7ae370fbaed5B05F9bA1af56D2B5E10c8A0a5) |
| AMDc    | [0xB2000000000000000000000d8Ce462E99ee7A47B](https://basescan.org/address/0xB2000000000000000000000d8Ce462E99ee7A47B) | [0xCF5fc199F6Fd382c06268Eb68205C134E533baF1](https://basescan.org/address/0xCF5fc199F6Fd382c06268Eb68205C134E533baF1) |
| NOWc    | [0xB20000000000000000000082Cd2C7801305808Df](https://basescan.org/address/0xB20000000000000000000082Cd2C7801305808Df) | [0x5DC18AD2c67B136f56B17352fFEC2B7685691269](https://basescan.org/address/0x5DC18AD2c67B136f56B17352fFEC2B7685691269) |
| MSTRc   | [0xb2000000000000000000004884b426556b92883d](https://basescan.org/address/0xb2000000000000000000004884b426556b92883d) | [0xB3cE282CD188b35DA0E38D8Bc7d58e33173D202a](https://basescan.org/address/0xB3cE282CD188b35DA0E38D8Bc7d58e33173D202a) |
| ANTc    | [0xb20000000000000000000016e38FD364d271Ba28](https://basescan.org/address/0xb20000000000000000000016e38FD364d271Ba28) | [0xeEDc7412E991a3F2BD693eb2aC7fB0F27d4660dA](https://basescan.org/address/0xeEDc7412E991a3F2BD693eb2aC7fB0F27d4660dA) |

_Source: [Basescan](https://basescan.org/) and [Chainlink](https://data.chain.link/), December 9, 2026_

Each of the seven feeds meets these requirements:

- It prices the token as the underlying share price times the issuer multiplier, as on the listed reserves.
- It publishes through the pre-market, regular, post-market and overnight sessions, from Sunday 20:00 to Friday 20:00 ET.
- It updates on a deviation threshold of at most 0.5%, the oracle allowance in the collateral factor, and a heartbeat of at most 24 hours within those sessions.

The feeds stop updating from Friday 20:00 to Sunday 20:00 ET and on US market holidays, and keep showing the last price. Positions can still be liquidated in that window, but only at that price, so a move in the stock over the weekend reaches positions when the feed restarts on Sunday evening.

## Disclaimer

This review was independently prepared by LlamaRisk, a DeFi risk service provider funded in part by the Aave DAO. LlamaRisk is not directly affiliated with the protocol(s) reviewed in this assessment and did not receive any compensation from the protocol(s) or their affiliated entities for this work.

The information provided should not be construed as legal, financial, tax, or professional advice.

## References

- Implementation: [AaveV4Base](https://github.com/aave-dao/aave-proposals-v3/blob/a9cfcd07ad6ea1ee1a34d500821f59710a2e14b2/src/20261209_AaveV4Base_ExpandCoinbaseTokenizedEquities/AaveV4Base_ExpandCoinbaseTokenizedEquities_20261209.sol)
- Tests: [AaveV4Base](https://github.com/aave-dao/aave-proposals-v3/blob/a9cfcd07ad6ea1ee1a34d500821f59710a2e14b2/src/20261209_AaveV4Base_ExpandCoinbaseTokenizedEquities/AaveV4Base_ExpandCoinbaseTokenizedEquities_20261209.t.sol)
- [Snapshot](https://snapshot.box/#/s:aavedao.eth/proposal/0xf17a31524dcdba99714f7e7283f2c05c22050257168f5f18f2fb4eb09e4fe8fd)
- [Discussion](https://governance.aave.com/t/arfc-expand-coinbase-tokenized-equities-on-base/26441)
- [Addendum: Anthropic (ANTc)](https://governance.aave.com/t/arfc-expand-coinbase-tokenized-equities-on-base/26441/3)
- [Update on NFLXc, MSTRc, and ANTc](https://governance.aave.com/t/arfc-expand-coinbase-tokenized-equities-on-base/26441/6)
- [Addendum: NFLXc, MSTRc, and ANTc](https://governance.aave.com/t/arfc-collateral-factor-update-for-coinbase-tokenized-equities-on-base/26482/3), approved in the [Snapshot](https://snapshot.box/#/s:aavedao.eth/proposal/0xc477e52b43154d7cd9fa799e2af87d3fce389172a3da1a21126e8dd926587b66) of the collateral factor update
- [Coinbase B20 Equities on Base: technical review](https://governance.aave.com/t/coinbase-b20-equities-on-base-assessments/25690/2)
- [SPCXc assessment](https://governance.aave.com/t/coinbase-b20-equities-on-base-assessments/25690/3)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
