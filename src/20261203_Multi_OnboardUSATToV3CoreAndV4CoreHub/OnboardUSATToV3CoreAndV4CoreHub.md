---
title: "Onboard USAT to Aave V3 Core Instance and Aave V4 Core Hub on Ethereum"
author: "@AaveLabs"
date: "2026-12-04"
discussions: "https://governance.aave.com/t/arfc-onboard-usat-to-aave-v3-core-instance-and-aave-v4-core-hub-on-ethereum/25817"
snapshot: "https://snapshot.org/#/s:aavedao.eth/proposal/0x025fab1017e6da146fd56affe33737bd6b8476c9ace78466090156c8ea09f7ab"
---

## Simple Summary

This proposal onboards USAT as a borrow-only asset to the Aave V3 Core Instance and to the Main Spoke of the Aave V4 Core Hub on Ethereum. A Tokenization Spoke for USAT is deployed with a 1,000,000 USAT add cap.

## Motivation

USAT (Tether America USD) is a dollar stablecoin issued by Anchorage Digital Bank, N.A., a federally chartered national trust bank supervised by the Office of the Comptroller of the Currency (OCC). USAT is subject to the GENIUS Act and is redeemable 1:1 for U.S. dollars.

Onboarding USAT is aligned with the DAO's long-term objectives in several ways:

- It broadens the range of regulated dollar assets available on Aave.
- It supports demand from institutional participants for a stablecoin issued under the federal stablecoin framework of the United States.
- It makes USAT available to Aave V3 users on Ethereum and lets the DAO and its service providers configure it separately on the Aave V4 Core Hub.

## Specification

This proposal executes two payloads on Ethereum. The Aave V3 payload lists USAT on the Core Instance as a borrow-only asset. The Aave V4 payload lists USAT on the Core Hub, deploys its Tokenization Spoke, and lists USAT on the Main Spoke as a borrow-only asset.

**USAT**: [`0x07041776f5007ACa2A54844F50503a18A72A8b68`](https://etherscan.io/address/0x07041776f5007ACa2A54844F50503a18A72A8b68)

### Aave V3 Core Instance

| Parameter                 |                                                                                                                   Value |
| ------------------------- | ----------------------------------------------------------------------------------------------------------------------: |
| Isolation Mode            |                                                                                                                      No |
| Borrowable                |                                                                                                                     Yes |
| Collateral Enabled        |                                                                                                                      No |
| Supply Cap                |                                                                                                              20,000,000 |
| Borrow Cap                |                                                                                                              18,000,000 |
| Debt Ceiling              |                                                                                                                       - |
| LTV                       |                                                                                                                   0.00% |
| LT                        |                                                                                                                   0.00% |
| Liquidation Bonus         |                                                                                                                   0.00% |
| Liquidation Protocol Fee  |                                                                                                                   0.00% |
| Reserve Factor            |                                                                                                                  10.00% |
| Base Variable Borrow Rate |                                                                                                                   0.00% |
| Slope 1                   |                                                                                                                   4.40% |
| Slope 2                   |                                                                                                                  20.00% |
| Optimal Utilization       |                                                                                                                  90.00% |
| E-Modes                   |                                                                                                                    None |
| Flashloanable             |                                                                                                                      No |
| Oracle                    | [`0xD9428a9151946F7CCbDBb2Cb7809955373aDDa90`](https://etherscan.io/address/0xD9428a9151946F7CCbDBb2Cb7809955373aDDa90) |

A seed amount of 100 USAT is supplied to the Aave V3 Core Instance on behalf of the Dust Bin [`0x31a0Ba3C2242a095dBF58A7C53751eCBd27dBA9b`](https://etherscan.io/address/0x31a0Ba3C2242a095dBF58A7C53751eCBd27dBA9b).

**Oracle configuration**

| Oracle                     | Address                                                                                                                 |
| -------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| Hardcoded $1 price adapter | [`0xD9428a9151946F7CCbDBb2Cb7809955373aDDa90`](https://etherscan.io/address/0xD9428a9151946F7CCbDBb2Cb7809955373aDDa90) |

The risk providers recommend listing USAT against a hardcoded $1 price adapter. A liquidator repays USAT debt that Aave values at $1 with USAT bought at market, so a premium over par comes out of the liquidation bonus, and a Curve pool with no USAT left stalls the liquidation until the market maker or an onboarded arbitrageur refills it. A discount lets the liquidator buy USAT below the $1 the debt is valued at and keep the difference on top of the bonus. Since May 9, 2026 the premium has not exceeded 1.5 bps, and the 89 bps excursion on March 12, 2026 lasted three hours. A 5M purchase from the Curve pool never cost more than 6 bps over the window, and the pool's USAT side, between 5.2M and 8.4M over that period, is the most a liquidator can buy in one transaction.

### Aave V4 Core Hub

USAT is listed on the Core Hub [`0xCca852Bc40e560adC3b1Cc58CA5b55638ce826c9`](https://etherscan.io/address/0xCca852Bc40e560adC3b1Cc58CA5b55638ce826c9) with the Core Hub's interest rate strategy [`0xAD88791B0F81D1FA242f637eB05bee0cbc53fe2f`](https://etherscan.io/address/0xAD88791B0F81D1FA242f637eB05bee0cbc53fe2f). The liquidity fee accrues to the Treasury Spoke [`0xB9B0b8616f6Bf6841972a52058132BE08d723155`](https://etherscan.io/address/0xB9B0b8616f6Bf6841972a52058132BE08d723155).

The Aave V4 payload deploys the USAT Tokenization Spoke, Wrapped Aave Core USAT (`waCoreUSAT`), and registers it on the Core Hub. Its proxy admin is owned by the Aave V4 Security Council on Ethereum [`0x187AAE17d4931310B3fc75743e7F16Bdc9eD77e9`](https://etherscan.io/address/0x187AAE17d4931310B3fc75743e7F16Bdc9eD77e9).

USAT is listed as a borrow-only reserve on the Main Spoke [`0x94e7A5dCbE816e498b89aB752661904E2F56c485`](https://etherscan.io/address/0x94e7A5dCbE816e498b89aB752661904E2F56c485).

**Spoke configuration**

| Hub  | Spoke      | Reserve | Collateral Factor | Max Liquidation Bonus | Borrowable | Collateral Risk | Liquidation Fee | Risk Premium Threshold | Receive Shares |
| ---- | ---------- | ------- | ----------------: | --------------------: | ---------- | --------------: | --------------: | ---------------------: | -------------- |
| Core | Main Spoke | USAT    |             0.00% |                     - | TRUE       |               - |               - |                     0% | TRUE           |

**Caps**

| Hub  | Spoke                        | Reserve |   Add Cap |  Draw Cap |
| ---- | ---------------------------- | ------- | --------: | --------: |
| Core | Main Spoke                   | USAT    | 5,000,000 | 4,000,000 |
| Core | Core USAT Tokenization Spoke | USAT    | 1,000,000 |         0 |

**Interest rate configuration**

| Hub  | Reserve | Optimal Usage Ratio | Base Drawn Rate | Rate Growth Before Optimal | Rate Growth After Optimal | Liquidity Fee |
| ---- | ------- | ------------------: | --------------: | -------------------------: | ------------------------: | ------------: |
| Core | USAT    |              90.00% |           0.00% |                      4.70% |                    20.00% |        10.00% |

**Oracle configuration**

USAT is priced on the Main Spoke with the same hardcoded $1 price adapter as on the Aave V3 Core Instance:

| Hub  | Spoke      | Reserve | Price Feed                                                                                                              |
| ---- | ---------- | ------- | ----------------------------------------------------------------------------------------------------------------------- |
| Core | Main Spoke | USAT    | [`0xD9428a9151946F7CCbDBb2Cb7809955373aDDa90`](https://etherscan.io/address/0xD9428a9151946F7CCbDBb2Cb7809955373aDDa90) |

The risk providers recommend the hardcoded $1 price adapter: no robust Chainlink USAT/USD aggregator is deployed, and the only meaningful on-chain venue is a single Curve pool, so a market feed would carry that pool's composition swings into the borrow side.

## Disclaimer

This proposal was prepared by Aave Labs in its capacity as a contributor to the Aave ecosystem. Aave Labs has no financial relationship with Anchorage Digital Bank, N.A., Tether, or their affiliates and has not received compensation from either party in connection with this proposal.

## References

- Implementation: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/92911b7a0baa819b034af088c19ac730c860245f/src/20261203_Multi_OnboardUSATToV3CoreAndV4CoreHub/AaveV3Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203.sol), [AaveV4Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/92911b7a0baa819b034af088c19ac730c860245f/src/20261203_Multi_OnboardUSATToV3CoreAndV4CoreHub/AaveV4Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/92911b7a0baa819b034af088c19ac730c860245f/src/20261203_Multi_OnboardUSATToV3CoreAndV4CoreHub/AaveV3Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203.t.sol), [AaveV4Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/92911b7a0baa819b034af088c19ac730c860245f/src/20261203_Multi_OnboardUSATToV3CoreAndV4CoreHub/AaveV4Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203.t.sol)
- [Snapshot](https://snapshot.org/#/s:aavedao.eth/proposal/0x025fab1017e6da146fd56affe33737bd6b8476c9ace78466090156c8ea09f7ab)
- [Discussion](https://governance.aave.com/t/arfc-onboard-usat-to-aave-v3-core-instance-and-aave-v4-core-hub-on-ethereum/25817)
