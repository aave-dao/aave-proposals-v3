---
title: "Wind-Down of Deprecated Aave V3 Markets"
author: "LlamaRisk"
discussions: "https://governance.aave.com/t/direct-to-aip-wind-down-of-deprecated-aave-v3-markets/26742"
---

## Simple Summary

LlamaRisk proposes to replace every remaining Chainlink price feed on the Aave V3 Scroll, Metis, zkSync and Soneium markets with a fixed-price adapter, and to raise the reserve factor to 100% and the base borrow rate to 20% so that the remaining borrowers have an incentive to repay and suppliers have no incentive to remain in the market. [Scroll is moving its general-purpose chain to a permissioned network](https://forum.scroll.io/t/proposal-evolving-scroll-into-a-privacy-focused-application-specific-network-for-ai/1513), and the Chainlink data feeds on Scroll are scheduled for retirement in early January 2027, which makes the Scroll part of this proposal time-sensitive. The Metis, zkSync and Soneium markets have been frozen since early 2026 and are deprecated on the same terms. As of 9 December 2026 the four markets hold $1.88M of supply and $266.9k of debt.

On Aave V3 Sonic, which is frozen as well but keeps its price feeds, the proposal raises the reserve factor and interest rates in the same way to accelerate the repayment of $1.07M of debt, most of it USDC, whose suppliers can withdraw only as borrowers repay. The same proposal completes the freeze of the Aave V3 EtherFi instance on Ethereum, which holds $17.0k of supply and $2.7k of debt. Once the AIP has executed on a chain, 22 Chainlink feeds across the four markets are no longer read by Aave and will be retired.

Analysis figures are as of 9 December 2026. Fixed prices and the current prices in the tables are the onchain values of 16 December 2026.

## Motivation

A retired feed stops updating and may stop answering if the feed proxy is repointed away from the retired aggregator. The `AaveOracle` would then revert for the affected asset, and every action that needs a price would fail, including withdrawals by wallets with outstanding debt and all liquidations. Every reserve on the four markets is already frozen with caps of 1, so no new exposure can be added, but the remaining positions still depend on live prices.

The Metis, zkSync and Soneium markets no longer serve new activity. Once prices are fixed, these markets no longer need any external input, and the remaining task is to close the positions left on them through a reserve factor of 100% and interest rate curves that make holding debt costly. The Aave V3 EtherFi instance is [being deprecated](https://governance.aave.com/t/arfc-aave-instances-strategy-shift/19936) as well, but only one of its four reserves is frozen and weETH still carries a 78% LTV, so we propose to finalize the deprecation with a full freeze.

## Markets in Scope

### Aave V3 Scroll

Scroll is the largest of the four markets, with $1.17M of supply and $178.6k of debt. WETH makes up most of the supply and USDC most of the debt, and 97% of the USDC debt is backed by WETH, weETH and wstETH collateral. The Aave Collector holds $52.4k, mostly weETH and USDC.

The debt is concentrated in a few positions, and 69% of it sits with borrowers at a health factor between 1.25 and 2. The largest position holds $63.6k of USDC debt against WETH at a health factor of 1.97. The wallets below a health factor of 1 at market prices carry $5 of debt between them and are dust positions.

Of the $238.1k of USDC supplied, $97.9k can be withdrawn today, while suppliers other than the Collector hold $223.9k. The rest returns only as borrowers repay, and USDC debt still open when the chain stops serving users leaves the same amount of supply behind. A borrower who repays recovers collateral worth well above the debt, so repayment is in each active borrower's interest, and the 20% base rate and a sunset notice on the Aave interface add to that incentive. Liquidation thresholds stay unchanged, since forcing liquidations in the last days before the sunset would depend on liquidators bringing USDC to Scroll and would add threshold changes to the time-critical payload.

**Recommendation.** WETH, USDC, wstETH and weETH move to fixed-price adapters, SCR keeps its existing fixed-price adapter at $0.0335, every reserve moves to a reserve factor of 100%, and every interest rate curve other than SCR's to a base rate of 20% and a slope 2 of 40%.

### Aave V3 Metis

Metis holds $234.4k of supply and $19.8k of debt. The supply is mostly stablecoins, and the Aave Collector holds $148.8k of it, 63% of the market. Most of the debt is m.USDC.

A single wallet accounts for 60% of the market's debt at a health factor of 1.06, which places most of the debt between 1.0 and 1.1. With prices fixed, that position becomes liquidatable only through interest accrual, at prices that match the 16 December market.

The market also has a price oracle sentinel, which reads the Chainlink L2 sequencer uptime feed before every liquidation of a position with a health factor between 0.95 and 1. Borrowing is already disabled by the freeze, so the sentinel only adds a dependency on that feed, and once the feed is retired it could block those liquidations.

**Recommendation.** Every reserve moves to a fixed-price adapter and a reserve factor of 100%, every reserve other than METIS to a base rate of 20% and a slope 2 of 40%, and the price oracle sentinel is removed.

### Aave V3 zkSync

zkSync holds $416.5k of supply and $57.0k of debt. WETH, ZK and USDC make up most of the supply, while USDC and USDT make up most of the debt, almost all of it backed by WETH. weETH, sUSDe and wrsETH hold $235 together and still carry reserve factors of 45%, 20% and 10% with a base rate of 0%. USDC carries a deficit of $14.0k, bad debt that was written off and has not been covered, which reduces the USDC that suppliers can withdraw today to $48.2k.

The largest position holds $13.6k at a health factor of 1.20, and the top five hold 50% of the debt.

**Recommendation.** Every reserve moves to a fixed-price adapter and a reserve factor of 100%, and every reserve other than ZK to a base rate of 20% and a slope 2 of 40%.

### Aave V3 Soneium

Soneium is the smallest market, with $63.4k of supply and $11.5k of debt, most of it USDC.e borrowed against WETH. Like Metis, the market has a price oracle sentinel on the L2 sequencer uptime feed.

The 14 wallets with more than $100 of debt hold 72% of it, and the remaining borrowers carry dust balances.

**Recommendation.** Every reserve moves to a fixed-price adapter, a reserve factor of 100%, a base rate of 20% and a slope 2 of 40%, and the price oracle sentinel is removed.

### Aave V3 Sonic

Sonic holds $3.51M of supply and $1.07M of debt, more than the four markets above combined. Every reserve is frozen with caps of 1, but its Chainlink feeds remain live, so its price sources stay unchanged. USDC carries $869.6k of debt and a deficit of $96.5k, bad debt that was written off and has not been covered, which leaves no USDC liquidity in the reserve. Its interest rate curve therefore reads a utilization of 100% and charges 21.5%, and every USDC supplier, the Collector included, can withdraw only as borrowers repay.

The largest position holds $624.9k of debt at a health factor of 1.35, and wallets below a health factor of 1 carry $1.2k of debt between them, so a rate increase falls on solvent borrowers that can repay.

**Recommendation.** USDC and WETH move to a base rate of 20% and a slope 2 of 40%, and every reserve to a reserve factor of 100%. At the current utilization this raises the USDC borrow rate from 21.5% to about 66% and the WETH rate from 5.3% to about 20%. The wS curve is set by TokenLogic's [Volatile Asset Interest Rate Adjustments](https://governance.aave.com/t/direct-to-aip-volatile-asset-interest-rate-adjustments/26698), which raises its base rate from 5% to 30%.

### Aave V3 Ethereum EtherFi

The EtherFi instance holds $17.0k of supply and $2.7k of debt, and its supply has stayed below $112.2k over the past twelve months. weETH is its only collateral, supplied by 15 accounts, and backs 2,393 USDC borrowed by 3 accounts and 264 FRAX borrowed by 2. Every supply cap sits at 1, but only FRAX is frozen and weETH still carries a 78% LTV.

**Recommendation.** PYUSD, USDC and weETH are frozen, which also sets the weETH LTV to 0, and every reserve moves to a reserve factor of 100%. The weETH liquidation threshold stays at 81%, so no position becomes liquidatable. With the reserve factor at 100%, stablecoin suppliers stop earning interest, and about 6,300 USDC of liquidity can be withdrawn today. Price sources and interest rate curves are unchanged, since the instance runs on Ethereum feeds that remain live.

## Fixed Prices

Stablecoins that stayed within 3% of their peg over the trailing six months are fixed at $1.00, and a depegged stablecoin would be fixed at its current price. All stablecoins on the four markets fall in the first case. Volatile assets (WETH, METIS and ZK) are fixed at the lower of their trailing six-month average in USD and their price on 16 December. Exchange-rate assets (wstETH, weETH, wrsETH and sUSDe) are fixed at their current exchange rate multiplied by the fixed price of the underlying.

The six-month average gives a long-tail asset a value that a thin market cannot move on the day the price is set. After the sell-off of early December, however, ETH trades 31% below its six-month average of $2,087, and METIS and ZK 37% and 40% below theirs. A fixed price above the market lets a borrower withdraw collateral worth less than the position requires, and at the six-month average borrowers across the four markets could withdraw $76.0k of collateral beyond what market prices allow and leave $28.3k of debt uncovered. At the 16 December price, no position experiences a material change in health factor, withdrawal capacity or liquidation terms at execution. The prices stay fixed at that snapshot, so the market can be below them at execution, which lets borrowers withdraw more collateral than at market prices.

## Interest Rates and Reserve Factor

Most reserves carry a base rate of 5% today, which leaves little incentive to repay on markets that are being wound down. The new base rate of 20% raises, for example, the USDC borrow rate on Scroll from about 7.6% to about 22.6% at its current utilization. Slope 2 moves to 40% on every reserve, down from as much as 300% on several volatile reserves, so that borrow rates stay between 20% and about 70% a year as suppliers withdraw and utilization rises, instead of turning the remaining debt into bad debt faster than borrowers can respond. wS on Sonic, ZK on zkSync, METIS on Metis and SCR on Scroll are left out of these curves, since TokenLogic's [Volatile Asset Interest Rate Adjustments](https://governance.aave.com/t/direct-to-aip-volatile-asset-interest-rate-adjustments/26698) moves them to a base rate of 30%, a slope 1 of 5%, an optimal usage ratio of 35% and a slope 2 of 65%. The reserve factor of 100% directs all remaining interest to the Aave Collector and gives suppliers a reason to withdraw.

## Treasury Holdings

The Aave Collector holds $256.6k across the four markets, $52.4k on Scroll, $148.8k on Metis, $53.9k on zkSync, including $3.0k of accrued interest that becomes withdrawable after `Pool.mintToTreasury` is called, and $1.5k on Soneium. On Sonic the Collector holds $155.6k, $113.3k of it in USDC.

## Feeds That Can Be Retired

The table lists every Chainlink feed that Aave reads on the four markets, including the feeds behind each capped adapter and the sequencer uptime feeds read by the sentinels. Once the AIP has executed on a chain, Aave no longer reads any of the listed feeds on that chain.

| Feed                            | Instance        | Proxy                                                                                                   | Reserves                    |
| ------------------------------- | --------------- | ------------------------------------------------------------------------------------------------------- | --------------------------- |
| ETH / USD                       | Aave V3 Scroll  | [0x6bF1...774C](https://scrollscan.com/address/0x6bF14CB0A831078629D993FDeBcB182b21A8774C)              | WETH, wstETH, weETH         |
| USDC / USD                      | Aave V3 Scroll  | [0x43d1...7200](https://scrollscan.com/address/0x43d12Fb3AfCAd5347fA764EeAB105478337b7200)              | USDC                        |
| wstETH-stETH Exchange Rate      | Aave V3 Scroll  | [0xE61D...CBDC](https://scrollscan.com/address/0xE61Da4C909F7d86797a0D06Db63c34f76c9bCBDC)              | wstETH                      |
| weETH / eETH Exchange Rate      | Aave V3 Scroll  | [0x57bd...1258](https://scrollscan.com/address/0x57bd9E614f542fB3d6FeF2B744f3B813f0cc1258)              | weETH                       |
| ETH / USD                       | Aave V3 Metis   | [0x3BBe...37fE](https://andromeda-explorer.metis.io/address/0x3BBe70e2F96c87aEce7F67A2b0178052f62E37fE) | WETH                        |
| METIS / USD                     | Aave V3 Metis   | [0xD4a5...Fa6D](https://andromeda-explorer.metis.io/address/0xD4a5Bb03B5D66d9bf81507379302Ac2C2DFDFa6D) | METIS                       |
| DAI / USD                       | Aave V3 Metis   | [0xe035...1CA1](https://andromeda-explorer.metis.io/address/0xe0351cAAE70B5AdBD0107cD5331AD1D79c4c1CA1) | m.DAI                       |
| USDC / USD                      | Aave V3 Metis   | [0x6638...3a5f](https://andromeda-explorer.metis.io/address/0x663855969c85F3BE415807250414Ca9129533a5f) | m.USDC                      |
| USDT / USD                      | Aave V3 Metis   | [0x5186...3b9D](https://andromeda-explorer.metis.io/address/0x51864b8948Aa5e35aace2BaDaF901D63418A3b9D) | m.USDT                      |
| L2 Sequencer Uptime Status Feed | Aave V3 Metis   | [0x5821...A204](https://andromeda-explorer.metis.io/address/0x58218ea7422255EBE94e56b504035a784b7AA204) | all reserves                |
| ETH / USD                       | Aave V3 zkSync  | [0x6D41...8eDA](https://era.zksync.network/address/0x6D41d1dc818112880b40e26BD6FD347E41008eDA)          | WETH, wstETH, weETH, wrsETH |
| ZK / USD                        | Aave V3 zkSync  | [0xD1ce...DD13](https://era.zksync.network/address/0xD1ce60dc8AE060DDD17cA8716C96f193bC88DD13)          | ZK                          |
| USDC / USD                      | Aave V3 zkSync  | [0x1824...376E](https://era.zksync.network/address/0x1824D297C6d6D311A204495277B63e943C2D376E)          | USDC                        |
| USDT / USD                      | Aave V3 zkSync  | [0xB615...56a9](https://era.zksync.network/address/0xB615075979AE1836B476F651f1eB79f0Cd3956a9)          | USDT, sUSDe                 |
| wstETH-stETH Exchange Rate      | Aave V3 zkSync  | [0x24a0...AC28](https://era.zksync.network/address/0x24a0C9404101A8d7497676BE12F10aEa356bAC28)          | wstETH                      |
| weETH / eETH Exchange Rate      | Aave V3 zkSync  | [0x8D31...650e](https://era.zksync.network/address/0x8D3184a992f93729b249407C33F1e78abE0d650e)          | weETH                       |
| sUSDe / USDe Exchange Rate      | Aave V3 zkSync  | [0x9792...8C6A](https://era.zksync.network/address/0x97920183c36B022B46D6C14b9dA36c5f31A98C6A)          | sUSDe                       |
| rsETH / ETH Exchange Rate       | Aave V3 zkSync  | [0x7024...B690](https://era.zksync.network/address/0x7024c64Ad30Ebf224e417CfDE4438606d2b9B690)          | wrsETH                      |
| ETH / USD                       | Aave V3 Soneium | [0x291c...3525](https://soneium.blockscout.com/address/0x291cF980BA12505D65ee01BDe0882F1d5e533525)      | WETH                        |
| USDC / USD                      | Aave V3 Soneium | [0x4652...7158](https://soneium.blockscout.com/address/0x46522a7fD5bD5E7aaFF862C17E116152e07d7158)      | USDC.e                      |
| USDT / USD                      | Aave V3 Soneium | [0xE92d...5038](https://soneium.blockscout.com/address/0xE92d289831823c96C22592952C1cfA2584a65038)      | USDT                        |
| L2 Sequencer Uptime Status Feed | Aave V3 Soneium | [0xaDE1...Cdf0](https://soneium.blockscout.com/address/0xaDE1b9AbB98c6A542E4B49db2588a3Ec4bF7Cdf0)      | all reserves                |

## Specification

### Freeze

| Asset | Instance                 | Current    | Recommended |
| ----- | ------------------------ | ---------- | ----------- |
| FRAX  | Aave V3 Ethereum EtherFi | frozen     | frozen      |
| PYUSD | Aave V3 Ethereum EtherFi | not frozen | **freeze**  |
| USDC  | Aave V3 Ethereum EtherFi | not frozen | **freeze**  |
| weETH | Aave V3 Ethereum EtherFi | not frozen | **freeze**  |

Every reserve on Scroll, Metis, zkSync and Soneium is already frozen with caps of 1, which this proposal leaves unchanged.

### Stablecoin Oracle Adjustment

| Asset  | Instance        | Current Price | Recommended Fixed Price |
| ------ | --------------- | ------------- | ----------------------- |
| USDC   | Aave V3 Scroll  | $0.9998       | $1.00                   |
| m.DAI  | Aave V3 Metis   | $1.0001       | $1.00                   |
| m.USDC | Aave V3 Metis   | $0.9998       | $1.00                   |
| m.USDT | Aave V3 Metis   | $0.9990       | $1.00                   |
| USDC   | Aave V3 zkSync  | $0.9998       | $1.00                   |
| USDT   | Aave V3 zkSync  | $0.9989       | $1.00                   |
| USDC.e | Aave V3 Soneium | $0.9998       | $1.00                   |
| USDT   | Aave V3 Soneium | $0.9989       | $1.00                   |

### Volatile and Exchange-Rate Asset Oracle Adjustment

| Asset  | Instance        | Current Price | Recommended Fixed Price | Denomination |
| ------ | --------------- | ------------- | ----------------------- | ------------ |
| WETH   | Aave V3 Scroll  | $1,363.03     | $1,363.03               | USD          |
| wstETH | Aave V3 Scroll  | $1,706.44     | $1,706.44               | USD          |
| weETH  | Aave V3 Scroll  | $1,513.79     | $1,513.79               | USD          |
| METIS  | Aave V3 Metis   | $1.5440       | $1.5440                 | USD          |
| WETH   | Aave V3 Metis   | $1,367.01     | $1,367.01               | USD          |
| WETH   | Aave V3 zkSync  | $1,369.67     | $1,369.67               | USD          |
| wstETH | Aave V3 zkSync  | $1,714.76     | $1,714.76               | USD          |
| ZK     | Aave V3 zkSync  | $0.005498     | $0.005498               | USD          |
| weETH  | Aave V3 zkSync  | $1,521.15     | $1,521.15               | USD          |
| sUSDe  | Aave V3 zkSync  | $1.2622       | $1.2636                 | USD          |
| wrsETH | Aave V3 zkSync  | $1,488.48     | $1,488.48               | USD          |
| WETH   | Aave V3 Soneium | $1,368.80     | $1,368.80               | USD          |

SCR on Aave V3 Scroll keeps its existing fixed-price adapter at $0.0335.

### Reserve Factor Adjustment

| Asset  | Instance                 | Current RF | New RF |
| ------ | ------------------------ | ---------- | ------ |
| WETH   | Aave V3 Scroll           | 99%        | 100%   |
| USDC   | Aave V3 Scroll           | 99%        | 100%   |
| wstETH | Aave V3 Scroll           | 99%        | 100%   |
| weETH  | Aave V3 Scroll           | 99%        | 100%   |
| SCR    | Aave V3 Scroll           | 99%        | 100%   |
| m.DAI  | Aave V3 Metis            | 99%        | 100%   |
| METIS  | Aave V3 Metis            | 99%        | 100%   |
| m.USDC | Aave V3 Metis            | 99%        | 100%   |
| m.USDT | Aave V3 Metis            | 99%        | 100%   |
| WETH   | Aave V3 Metis            | 99%        | 100%   |
| USDC   | Aave V3 zkSync           | 99%        | 100%   |
| USDT   | Aave V3 zkSync           | 99%        | 100%   |
| WETH   | Aave V3 zkSync           | 99%        | 100%   |
| wstETH | Aave V3 zkSync           | 99%        | 100%   |
| ZK     | Aave V3 zkSync           | 99%        | 100%   |
| weETH  | Aave V3 zkSync           | 45%        | 100%   |
| sUSDe  | Aave V3 zkSync           | 20%        | 100%   |
| wrsETH | Aave V3 zkSync           | 10%        | 100%   |
| WETH   | Aave V3 Soneium          | 99%        | 100%   |
| USDC.e | Aave V3 Soneium          | 99%        | 100%   |
| USDT   | Aave V3 Soneium          | 99%        | 100%   |
| WETH   | Aave V3 Sonic            | 99%        | 100%   |
| USDC   | Aave V3 Sonic            | 99%        | 100%   |
| wS     | Aave V3 Sonic            | 99%        | 100%   |
| stS    | Aave V3 Sonic            | 10%        | 100%   |
| FRAX   | Aave V3 Ethereum EtherFi | 20%        | 100%   |
| PYUSD  | Aave V3 Ethereum EtherFi | 20%        | 100%   |
| USDC   | Aave V3 Ethereum EtherFi | 10%        | 100%   |
| weETH  | Aave V3 Ethereum EtherFi | 45%        | 100%   |

### Interest Rate Model Adjustment

| Asset  | Instance        | Base (current / new) | Slope2 (current / new) |
| ------ | --------------- | -------------------- | ---------------------- |
| WETH   | Aave V3 Scroll  | 5% / **20%**         | 8% / **40%**           |
| USDC   | Aave V3 Scroll  | 5% / **20%**         | 40% / 40%              |
| wstETH | Aave V3 Scroll  | 5% / **20%**         | 85% / **40%**          |
| weETH  | Aave V3 Scroll  | 5% / **20%**         | 300% / **40%**         |
| m.DAI  | Aave V3 Metis   | 5% / **20%**         | 50% / **40%**          |
| m.USDC | Aave V3 Metis   | 5% / **20%**         | 40% / 40%              |
| m.USDT | Aave V3 Metis   | 5% / **20%**         | 40% / 40%              |
| WETH   | Aave V3 Metis   | 5% / **20%**         | 80% / **40%**          |
| USDC   | Aave V3 zkSync  | 5% / **20%**         | 40% / 40%              |
| USDT   | Aave V3 zkSync  | 5% / **20%**         | 40% / 40%              |
| WETH   | Aave V3 zkSync  | 5% / **20%**         | 80% / **40%**          |
| wstETH | Aave V3 zkSync  | 5% / **20%**         | 85% / **40%**          |
| weETH  | Aave V3 zkSync  | 0% / **20%**         | 300% / **40%**         |
| sUSDe  | Aave V3 zkSync  | 0% / **20%**         | 75% / **40%**          |
| wrsETH | Aave V3 zkSync  | 0% / **20%**         | 300% / **40%**         |
| WETH   | Aave V3 Soneium | 5% / **20%**         | 80% / **40%**          |
| USDC.e | Aave V3 Soneium | 5% / **20%**         | 40% / 40%              |
| USDT   | Aave V3 Soneium | 5% / **20%**         | 40% / 40%              |
| WETH   | Aave V3 Sonic   | 5% / **20%**         | 8% / **40%**           |
| USDC   | Aave V3 Sonic   | 5% / **20%**         | 10% / **40%**          |

The optimal usage ratio and slope 1 of every curve are unchanged. Every reserve whose slope 2 falls to 40% is utilized well below its optimal ratio, so no current borrow rate falls. The curves of SCR on Aave V3 Scroll, METIS on Aave V3 Metis, ZK on Aave V3 zkSync and wS on Aave V3 Sonic are specified in TokenLogic's [Volatile Asset Interest Rate Adjustments](https://governance.aave.com/t/direct-to-aip-volatile-asset-interest-rate-adjustments/26698), and the interest rate curves of the EtherFi instance are unchanged.

### Price Oracle Sentinel

| Instance        | Current Sentinel                                                                                        | New Sentinel |
| --------------- | ------------------------------------------------------------------------------------------------------- | ------------ |
| Aave V3 Metis   | [0x2B5E...828A](https://andromeda-explorer.metis.io/address/0x2B5EA1604BAbb7B730120950Cb13951f3525828A) | **none**     |
| Aave V3 Soneium | [0xc0Ba...dcBe](https://soneium.blockscout.com/address/0xc0Bac16A64FbAa7EE6483bD12a759e28cD13dcBe)      | **none**     |

## Disclaimer

This review was independently prepared by LlamaRisk, a DeFi risk service provider funded in part by the Aave DAO. LlamaRisk is not directly affiliated with the protocol(s) reviewed in this assessment and did not receive any compensation from the protocol(s) or their affiliated entities for this work.

## References

- Implementation: [AaveV3Scroll](https://github.com/aave-dao/aave-proposals-v3/blob/3bc50c07d2165cc3ab4c1636666412ae78e2c192/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216.sol), [AaveV3Metis](https://github.com/aave-dao/aave-proposals-v3/blob/3bc50c07d2165cc3ab4c1636666412ae78e2c192/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216.sol), [AaveV3ZkSync](https://github.com/aave-dao/aave-proposals-v3/blob/3bc50c07d2165cc3ab4c1636666412ae78e2c192/zksync/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216.sol), [AaveV3Soneium](https://github.com/aave-dao/aave-proposals-v3/blob/3bc50c07d2165cc3ab4c1636666412ae78e2c192/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216.sol), [AaveV3Sonic](https://github.com/aave-dao/aave-proposals-v3/blob/3bc50c07d2165cc3ab4c1636666412ae78e2c192/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216.sol), [AaveV3EthereumEtherFi](https://github.com/aave-dao/aave-proposals-v3/blob/3bc50c07d2165cc3ab4c1636666412ae78e2c192/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216.sol)
- Tests: [AaveV3Scroll](https://github.com/aave-dao/aave-proposals-v3/blob/3bc50c07d2165cc3ab4c1636666412ae78e2c192/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol), [AaveV3Metis](https://github.com/aave-dao/aave-proposals-v3/blob/3bc50c07d2165cc3ab4c1636666412ae78e2c192/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol), [AaveV3ZkSync](https://github.com/aave-dao/aave-proposals-v3/blob/3bc50c07d2165cc3ab4c1636666412ae78e2c192/zksync/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol), [AaveV3Soneium](https://github.com/aave-dao/aave-proposals-v3/blob/3bc50c07d2165cc3ab4c1636666412ae78e2c192/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol), [AaveV3Sonic](https://github.com/aave-dao/aave-proposals-v3/blob/3bc50c07d2165cc3ab4c1636666412ae78e2c192/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol), [AaveV3EthereumEtherFi](https://github.com/aave-dao/aave-proposals-v3/blob/3bc50c07d2165cc3ab4c1636666412ae78e2c192/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol)
- [Discussion](https://governance.aave.com/t/direct-to-aip-wind-down-of-deprecated-aave-v3-markets/26742)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
