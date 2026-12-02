---
title: "November 2026 Funding Update"
author: "TokenLogic"
discussions: "https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312"
---

## Simple Summary

This publication presents the November Funding Update, consisting of the following key activities:

- Acquire GHO to support the runway;
- Fund the Aave Labs’ Aave App milestone from assets held on Avalanche and Ethereum;
- Consolidate ETH and ETH-correlated assets on the Ahab Safe;
- Consolidate assets held on other networks onto Ethereum;
- Expand the MainnetSwapSteward;
- Deposit the ETH held by the Collector into Aave;
- Recover Merkl rewards held by the GSMs on Plasma and Monad;
- Fund incentive campaigns on Aave V4;
- Bug bounty payment; and,
- Create and update Allowances to support Operations.

## Motivation

This publication addresses near-term operational requirements, consolidates asset holdings across networks, and expands the MainnetSwapSteward to support the runway.

The MainnetSwapSteward and AFC will continue executing a rolling GHO acquisition strategy to maintain adequate runway and preserve sufficient budget to fund ongoing growth initiatives.

### Aave Labs Payment

Aave Labs has publicly launched the Aave App, which completes Milestone 1 of the Aave App growth grant under the [Aave Will Win Framework](https://governance.aave.com/t/arfc-aave-will-win-framework/24352): $5M upon public launch of the Aave App.

The payment is funded first from bridged Avalanche stablecoins (USDC.e, USDT.e and DAI.e). The AFC holds around 3.85M of them and pays this part directly. This publication creates Allowances for the AFC to pay a further 605k from those balances. The remaining 560k is paid in aEthUSDT from the Ethereum Collector.

### ETH Consolidation

This publication gathers the DAO's ETH and ETH-correlated assets on the Ahab Safe. On Ethereum, Ahab receives Allowances over the Collector's aEthWETH and liquid staking token positions, around 7,100 ETH in total. Ahab will leave enough aEthWETH on the Collector to fund Umbrella rewards.

On Base, Arbitrum, Optimism, Avalanche and Mantle, the Collectors hold around 820 ETH across WETH, LSTs and native ETH. Native ETH is wrapped into WETH, and the AFC receives Allowances to bridge these assets to Ethereum.

The MainnetSwapSteward will also convert the Collector's WBTC and cbBTC into WETH using its existing budgets.

### Asset Consolidation

The GHO held by the Collectors on Plasma, Monad, and Arbitrum, around 1.38M, will be bridged to Ethereum to support the runway. Idle assets on Mantle, Gnosis and Sonic are also to be bridged to Ethereum, where they can be managed by the PoolExposureSteward and MainnetSwapSteward.

### Expand MainnetSwapSteward

The Collector holds around 1.3M of USDtb, USDG, EURC and sUSDe that the MainnetSwapSteward cannot currently swap. Adding these tokens enables them to be converted to GHO.

### Collector ETH

The Collector holds ETH that is not earning yield. This publication wraps it into WETH and deposits it into the Core instance.

### GSM Merkl Rewards

The GHO GSMs on Plasma and Monad have accrued Merkl rewards, 613k WXPL and 1.46M WMON. Once claimed, these rewards sit on the GSM contracts and can only be moved by governance. This publication transfers them to the AFC, where they will be sold.

### Incentive Campaigns

Ahab holds around 285k USDC to fund incentives for specific campaigns supporting targeted growth. This publication tops it up with a 300k aEthUSDC Allowance.

A 100k aEthUSDT Allowance to the Incentive Budget Safe funds a USDT incentive campaign on Aave V4.

### Bug Bounty Payouts

This month's funding update includes one 1,000 USDC bug bounty payment to a security researcher and the associated 100 USDC fee payment to Immunefi.

### Update

The V4 Base USDC supply from the August/September Funding Update was funded with USDC held on the AFC and GHO borrowed on Ahab; the growth allowances were not drawn. The private credit pilots will use Ahab's existing wETH collateral, as the aEthLidoWETH allowance was cancelled. 100k USDC was bridged to the Incentive Budget Safe on Arc.

## Specification

### Ethereum

#### Runway

Use the [MainnetSwapSteward](https://governance.aave.com/t/arfc-steward-deployment-mainnetswapsteward-and-rewardssteward/23070) and the already-approved Allowances to acquire 2.7M GHO and deposit it into the Prime instance.

#### Aave Labs Payment

Asset: aEthUSDT `0x23878914EFE38d27C4D67Ab83ed1b93A74D4086a`
Amount: 560k
Spender: Aave Labs `0x4aD8bF8e4FBaf415d51Eb394a2e097fF150353c2`

#### Bug Bounty Payments

The following bug bounty payments are to be processed to the researcher and Immunefi.

Asset: USDC `0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48`
Amount: 1,000
Recipient: Researcher `0x0DDE46b923eB74F1860727914f179e82b9eE47B9`

Asset: USDC `0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48`
Amount: 100
Recipient: Immunefi `0x7119f398b6C06095c6E8964C1f58e7C1BAa79E18`

#### Deposit ETH

Wrap the ETH held by the Collector into WETH and deposit it into the Core instance on the Collector's behalf.

Asset: ETH, wrapped into WETH `0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2`
Amount: the Collector's ETH balance at execution
Destination: Aave V3 Core, aEthWETH held by the Collector

#### Expand MainnetSwapSteward

Add the following tokens to the `MainnetSwapSteward` with GHO as the acquirable asset.

| Token | Budget | Acquirable Asset |
| ----- | ------ | ---------------- |
| USDtb | 625k   | GHO              |
| USDG  | 385k   | GHO              |
| EURC  | 175k   | GHO              |
| sUSDe | 125k   | GHO              |

#### ETH Consolidation

Create the following Allowances for Ahab to consolidate the Collector's ETH and ETH-correlated assets. The aEthWETH Allowance includes the ETH deposited above. Ahab will leave enough aEthWETH on the Collector to fund Umbrella rewards.

Asset: aEthWETH `0x4d5F47FA6A74757f35C14fD3a6Ef8E3C9BC514E8`
Amount: 7,100
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: aEthwstETH `0x0B925eD163218f6662a35e0f0371Ac234f9E9371`
Amount: 45
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: aEthcbETH `0x977b6fc5dE62598B08C85AC8Cf2b745874E8b78c`
Amount: 11
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: aEthLidoezETH `0x74e5664394998f13B07aF42446380ACef637969f`
Amount: 2
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

The AFC will move the Collector's aEthLidoWETH and Aave V2 aWETH into aEthWETH, and withdraw its aEthweETH to weETH, via the PoolExposureSteward. Ahab receives them through the aEthWETH Allowance above and its existing weETH Allowance.

The MainnetSwapSteward will convert the Collector's WBTC and cbBTC into WETH within its existing budgets. Ahab receives the WETH through its existing WETH Allowance.

#### Allowances

Create the following Allowances to fund incentive campaigns.

Asset: aEthUSDC `0x98C23E9d8f34FEFb1B7BD6a91B7FF122F4e16F5c`
Amount: 300k
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: aEthUSDT `0x23878914EFE38d27C4D67Ab83ed1b93A74D4086a`
Amount: 100k
Spender: Incentive Budget Safe `0x66Ac7223048037826e12cef9a848199e31AEFabE`

Refresh the existing aEthLidoGHO Allowance to the Aave V4 audit Safe down to 250k.

Asset: aEthLidoGHO `0x18eFE565A5373f430e2F809b97De30335B3ad96A`
Amount: 250k
Spender: Aave V4 audit Safe `0xAAf400e4Bbc38B5E2136C1a36946Bf841A357307`

**Cancel the following Allowance:**

Asset: aEthGHO `0x00907f9921424583e7ffBfEdf84F92B7B2Be4977`
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

### Avalanche

Create the following Allowances for the AFC to complete the Aave Labs payment from the Collector's idle balances.

Asset: DAI.e `0xd586E7F844cEa2F87f50152665BCbc2C279D8d70`
Amount: 230k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDC.e `0xA7D7079b0FEaD91F3e65f86E8915Cb59c1a4C664`
Amount: 52k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDT.e `0xc7198437980c041c805A1EDcbA50c1Ce5db95118`
Amount: 30k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDC `0xB97EF9Ef8734C71904D8002F8b6Bc66Dd9c48a6E`
Amount: 203k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDt `0x9702230A8Ea53601f5cD2dc00fDBc13d4dF4A8c7`
Amount: 93k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Create the following Allowance for the AFC to bridge the asset to Ethereum and transfer it to Ahab.

Asset: WETH.e `0x49D5c2BdFfac6CE2BFdB6640F4F80f226bc10bAB`
Amount: 23
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Base

Wrap the ETH held by the Collector into WETH.

Asset: ETH, wrapped into WETH `0x4200000000000000000000000000000000000006`
Amount: the Collector's ETH balance at execution (121.38 at the time of writing)
Destination: WETH held by the Collector

Create the following Allowances for the AFC to bridge the assets to Ethereum and transfer them to Ahab. The AFC will process the bridge claims on Ethereum.

Asset: WETH `0x4200000000000000000000000000000000000006`
Amount: 122
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aBasWETH `0xD4a0e0b9149BCee3C920d2E00b5dE09138fd8bb7`
Amount: 303
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aBasweETH `0x7C307e128efA31F540F2E2d976C995E0B65F51F6`
Amount: 15
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aBascbETH `0xcf3D55c10DB69f28fD1A75Bd73f3D8A2d9c595ad`
Amount: 9
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aBaswstETH `0x99CBC45ea5bb7eF3a5BC08FB1B7E56bB2442Ef0D`
Amount: 5
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Optimism

Create the following Allowances for the AFC to bridge the assets to Ethereum and transfer them to Ahab. The AFC will process the bridge claims on Ethereum.

Asset: aOptWETH `0xe50fA9b3c56FfB159cB0FCA61F5c9D750e8128c8`
Amount: 29
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aOptwstETH `0xc45A479877e1e9Dfe9FcD4056c699575a1045dAA`
Amount: 15
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Plasma

Create a GHO Allowance for the AFC to bridge the GHO held on the Collector to Ethereum via CCIP.

Asset: GHO `0xb77E872A68C62CfC0dFb02C067Ecc3DA23B4bbf3`
Amount: 1.1M
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Prior to bridging, the AFC will withdraw the GHO the Collector supplies on Plasma to the Collector via the PoolExposureSteward.

On the GHO USDT0 GSM `0xd06114F714beCD6f373e5cE94E07278eF46eBF37`:

1. Grant `TOKEN_RESCUER_ROLE` to the Plasma Executor Lvl 1 `0x47aAdaAE1F05C978E6aBb7568d11B7F6e0FC4d6A`.
2. Call `rescueTokens(WXPL, AFC, amount)`, with amount equal to the GSM's WXPL balance at execution (613,220 at the time of writing). Recipient: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`.
3. Revoke `TOKEN_RESCUER_ROLE` from the Plasma Executor.

### Monad

Create a GHO Allowance for the AFC to bridge the GHO held on the Collector to Ethereum via CCIP.

Asset: GHO `0xfc421aD3C883Bf9E7C4f42dE845C4e4405799e73`
Amount: 300k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

The AFC has claimed the Merkl rewards on behalf of the GHO USDC GSM `0x3Cf3779EEf770931543ACd2C7f6ECd1b37E35caB`. On the GSM:

1. Grant `TOKEN_RESCUER_ROLE` to the Monad Executor Lvl 1 `0xa9d0EAFF48cE1DF468f9eAeb7e628c413343F6A2`.
2. Call `rescueTokens(WMON, AFC, amount)`, with WMON `0x3bd359C1119dA7Da1D913D1C4D2B7c461115433A` and amount equal to the GSM's WMON balance at execution (1,458,970 at the time of writing). Recipient: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`.
3. Revoke `TOKEN_RESCUER_ROLE` from the Monad Executor.

### Arbitrum

Create a GHO Allowance for the AFC to bridge the GHO held on the Collector to Ethereum via CCIP.

Asset: GHO `0x7dfF72693f6A4149b17e7C6314655f6A9F7c8B33`
Amount: 100k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Wrap the ETH held by the Collector into WETH.

Asset: ETH, wrapped into WETH `0x82aF49447D8a07e3bd95BD0d56f35241523fBab1`
Amount: the Collector's ETH balance at execution (134.85 at the time of writing)
Destination: WETH held by the Collector

Create the following Allowances for the AFC to bridge the assets to Ethereum and transfer them to Ahab. The AFC will process the bridge claims on Ethereum.

Asset: WETH `0x82aF49447D8a07e3bd95BD0d56f35241523fBab1`
Amount: 135
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aArbWETH `0xe50fA9b3c56FfB159cB0FCA61F5c9D750e8128c8`
Amount: 97
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aArbrETH `0x8Eb270e296023E9D92081fdF967dDd7878724424`
Amount: 3
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aArbwstETH `0x513c7E3a9c69cA3e22550eF58AC1C0088e918FFf`
Amount: 2
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Mantle

Create the following Allowances for the AFC to bridge the assets to Ethereum. The aManWETH is transferred to Ahab once on Ethereum.

Asset: aManUSDT0 `0x7053bAD224F0C021839f6AC645BdaE5F8b585b69`
Amount: 570k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aManWETH `0xeAC30Ed8609F564aE65C809C4bf42dB2fF426D2C`
Amount: 59
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Gnosis

Create the following Allowances for the AFC to bridge the assets to Ethereum. The AFC will process the bridge claims on Ethereum.

Asset: aGnoWXDAI `0xd0Dd6cEF72143E22cCED4867eb0d5F2328715533`
Amount: 305k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aGnoUSDC `0xc6B7AcA6DE8a6044E0e32d0c841a89244A10D284`
Amount: 90k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aGnoUSDCe `0xC0333cb85B59a788d8C7CAe5e1Fd6E229A3E5a65`
Amount: 41k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Sonic

Create an Allowance for the AFC to bridge the asset to Ethereum. The AFC will process the bridge claim on Ethereum.

Asset: aSonUSDC `0x578Ee1ca3a8E1b54554Da1Bf7C583506C4CD11c6`
Amount: 100k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

## References

- Implementation: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Ethereum_November2026FundingUpdate_20261118.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Plasma_November2026FundingUpdate_20261118.sol), [AaveV3Monad](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Monad_November2026FundingUpdate_20261118.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Arbitrum_November2026FundingUpdate_20261118.sol), [AaveV3Mantle](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Mantle_November2026FundingUpdate_20261118.sol), [AaveV3Gnosis](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Gnosis_November2026FundingUpdate_20261118.sol), [AaveV3Sonic](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Sonic_November2026FundingUpdate_20261118.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Avalanche_November2026FundingUpdate_20261118.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Base_November2026FundingUpdate_20261118.sol), [AaveV3Optimism](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Optimism_November2026FundingUpdate_20261118.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Ethereum_November2026FundingUpdate_20261118.t.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Plasma_November2026FundingUpdate_20261118.t.sol), [AaveV3Monad](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Monad_November2026FundingUpdate_20261118.t.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Arbitrum_November2026FundingUpdate_20261118.t.sol), [AaveV3Mantle](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Mantle_November2026FundingUpdate_20261118.t.sol), [AaveV3Gnosis](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Gnosis_November2026FundingUpdate_20261118.t.sol), [AaveV3Sonic](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Sonic_November2026FundingUpdate_20261118.t.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Avalanche_November2026FundingUpdate_20261118.t.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Base_November2026FundingUpdate_20261118.t.sol), [AaveV3Optimism](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Optimism_November2026FundingUpdate_20261118.t.sol)
- [Discussion](https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
