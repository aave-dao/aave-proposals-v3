---
title: "November 2026 Funding Update"
author: "TokenLogic"
discussions: "https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312"
---

## Simple Summary

This publication presents the November Funding Update, consisting of the following key activities:

- Lower the CEX Earn program budget to around 3M;
- Sunset the Merit program and return its balance to the Collector;
- Fund the Aave Labs’ Aave App milestone from assets held on Avalanche and Ethereum;
- Consolidate ETH, ETH-correlated assets and BTC on the Ahab Safe;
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

The payment is funded with around 720k of assets held by the Avalanche Collector and 4.28M USDT from the Ethereum Collector.

On 3 December, the AFC also transferred 3.85M of stablecoins, 244 WETH.e and 4 BTC.b to Aave Labs on Avalanche. Aave Labs converted them into around 2,812 ETH, which it will transfer to Ahab. These assets are not part of the $5M payment.

### ETH Consolidation

This publication gathers the DAO's ETH, ETH-correlated assets and BTC on the Ahab Safe. On Ethereum, the Collector holds around 8,400 ETH and 96 BTC. Ahab will leave enough aEthWETH on the Collector to fund Umbrella rewards.

On the other networks, the Collectors hold around 920 ETH and 15 BTC. Native ETH is wrapped into WETH. On Arbitrum, Optimism and Polygon, the Aave bridge adapters send the supported assets to the Ethereum Collector. The AFC receives Allowances to bridge the remaining assets, which cover the current balances and around four months of revenue.

### Asset Consolidation

The GHO held by the Collectors on Plasma, Monad, and Arbitrum, around 1.38M, will be bridged to Ethereum via the Aave GHO CCIP bridge to support the runway. Stablecoins on Base, Optimism, Monad, Polygon, Arbitrum, Mantle, Gnosis, Sonic and BNB Chain are also to be bridged to Ethereum, where they can be managed by the PoolExposureSteward and MainnetSwapSteward.

### CEX Earn Program

We are lowering the CEX Earn program budget from around 8.2M to around 3.2M. The difference, 2M of GHO and 3M of USDT, has been returned to the Collector. The returned GHO supports the runway.

### Merit Program

The last Merit rewards were funded in June. The 610k of GHO held by the Merit Safe has been returned to the Collector.

### Expand MainnetSwapSteward

The Collector holds around 1.4M of USDtb, USDG, EURC and sUSDe that the MainnetSwapSteward cannot currently swap. Adding these tokens enables them to be converted to GHO.

### Collector ETH

The Collector holds around 1,645 ETH that is not earning yield. This publication wraps it into WETH and deposits it into the Core instance.

### GSM Merkl Rewards

The GHO GSMs on Plasma and Monad have accrued Merkl rewards, 613k WXPL and 1.46M WMON. Once claimed, these rewards sit on the GSM contracts and can only be moved by governance. This publication transfers them to the AFC, where they will be sold.

### Incentive Campaigns

Ahab holds around 285k USDC to fund incentives for specific campaigns supporting targeted growth. This publication tops it up with a 300k USDC Allowance.

A 100k USDT Allowance to the Incentive Budget Safe funds a USDT incentive campaign on Aave V4.

### Bug Bounty Payouts

This month's funding update includes three 1,000 USDC bug bounty payments to security researchers and the associated 300 USDC fee payment to Immunefi.

### Update

The V4 Base USDC supply from the August/September Funding Update was funded with USDC held on the AFC and GHO borrowed on Ahab; the growth allowances were not drawn. The private credit pilots will use Ahab's existing wETH collateral, as the aEthLidoWETH allowance was cancelled. 100k USDC was bridged to the Incentive Budget Safe on Arc.

## Specification

### Ethereum

#### Aave Labs Payment

The AFC will first withdraw the USDT via the PoolExposureSteward.

Asset: USDT `0xdAC17F958D2ee523a2206206994597C13D831ec7`
Amount: 4.28M
Spender: Aave Labs `0x4aD8bF8e4FBaf415d51Eb394a2e097fF150353c2`

#### Bug Bounty Payments

The following bug bounty payments are to be processed to the researcher and Immunefi.

Asset: USDC `0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48`
Amount: 1,000
Recipient: Researcher `0x0DDE46b923eB74F1860727914f179e82b9eE47B9`

Asset: USDC `0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48`
Amount: 1,000
Recipient: Researcher `0x4992C8A2D62E72fc1aB81435dE39097491E6FD8F`

Asset: USDC `0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48`
Amount: 1,000
Recipient: Researcher `0xD766faAde3914974B49a5D971Bb5871881d7Afa7`

Asset: USDC `0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48`
Amount: 300
Recipient: Immunefi `0x7119f398b6C06095c6E8964C1f58e7C1BAa79E18`

#### Deposit ETH

Wrap the ETH held by the Collector into WETH and deposit it into the Core instance on the Collector's behalf.

Asset: ETH, wrapped into WETH `0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2`
Amount: the Collector's ETH balance at execution (1,645.38 at the time of writing)
Destination: Aave V3 Core, aEthWETH held by the Collector

#### Expand MainnetSwapSteward

Add the following tokens to the `MainnetSwapSteward` with GHO as the acquirable asset.

| Token | Budget | Acquirable Asset |
| ----- | ------ | ---------------- |
| USDtb | 660k   | GHO              |
| USDG  | 400k   | GHO              |
| EURC  | 230k   | GHO              |
| sUSDe | 130k   | GHO              |

#### ETH Consolidation

Create the following Allowances for Ahab to consolidate the Collector's ETH and BTC holdings. The AFC will first withdraw the supplied balances via the PoolExposureSteward. Ahab receives the Collector's WETH through its existing WETH Allowance and will leave enough aEthWETH on the Collector to fund Umbrella rewards.

Asset: wstETH `0x7f39C581F595B53c5cb19bD0b3f8dA6c935E2Ca0`
Amount: 300
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: cbETH `0xBe9895146f7AF43049ca1c1AE358B0541Ea49704`
Amount: 15
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: osETH `0xf1C9acDc66974dFB6dEcB12aA385b9cD01190E38`
Amount: 10
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: ETHx `0xA35b1B31Ce002FBF2058D22F30f95D405200A15b`
Amount: 10
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: WBTC `0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599`
Amount: 130
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: cbBTC `0xcbB7C0000aB88B473b1f5aFd9ef808440eed33Bf`
Amount: 20
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: tBTC `0x18084fbA666a33d37592fA2633fD49a74DD93a88`
Amount: 3
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: LBTC `0x8236a87084f8B84306f72007F36F2618A5634494`
Amount: 0.5
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: eBTC `0x657e8C867D8B37dCC18fA4Caead9C45EB088C642`
Amount: 0.1
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Update the following existing Allowances:

Asset: weETH `0xCd5fE23C85820F7B72D0926FC9b05b43E359b7ee`
Amount: 100
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: rETH `0xae78736Cd615f374D3085123A210448E74Fc6393`
Amount: 40
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: WETH `0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2`
Amount: 30k
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Cancel the following Allowance:

Asset: aEthWBTC `0x5Ee5bf7ae06D1Be5997A1A72006FE6C607eC6DE8`
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

#### Allowances

Create the following Allowances to fund incentive campaigns. The AFC will first withdraw the assets via the PoolExposureSteward.

Asset: USDC `0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48`
Amount: 300k
Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Asset: USDT `0xdAC17F958D2ee523a2206206994597C13D831ec7`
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

#### Aave Labs Payment

Create the following Allowances for the AFC to transfer the assets, worth around 720k at the time of writing, to Aave Labs `0x4aD8bF8e4FBaf415d51Eb394a2e097fF150353c2`. The AFC will first withdraw the supplied balances via the PoolExposureSteward.

Asset: DAI.e `0xd586E7F844cEa2F87f50152665BCbc2C279D8d70`
Amount: 233k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDC.e `0xA7D7079b0FEaD91F3e65f86E8915Cb59c1a4C664`
Amount: 52k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDT.e `0xc7198437980c041c805A1EDcbA50c1Ce5db95118`
Amount: 30k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDC `0xB97EF9Ef8734C71904D8002F8b6Bc66Dd9c48a6E`
Amount: 220k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDt `0x9702230A8Ea53601f5cD2dc00fDBc13d4dF4A8c7`
Amount: 100k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: WETH.e `0x49D5c2BdFfac6CE2BFdB6640F4F80f226bc10bAB`
Amount: 25
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: WBTC.e `0x50b7545627a5162F82A992c33b87aDc75187B218`
Amount: 1.2
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: BTC.b `0x152b9d0FdC40C096757F570A51E494bd4b943E50`
Amount: 1.5
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Base

Wrap the ETH held by the Collector into WETH.

Asset: ETH, wrapped into WETH `0x4200000000000000000000000000000000000006`
Amount: the Collector's ETH balance at execution (123.88 at the time of writing)
Destination: WETH held by the Collector

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to Ethereum. ETH and BTC assets are transferred to Ahab once on Ethereum. The AFC will first withdraw the supplied balances via the PoolExposureSteward and will process the bridge claims on Ethereum.

Asset: WETH `0x4200000000000000000000000000000000000006`
Amount: 520
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`
Note: replaces the existing WETH Allowance

Asset: weETH `0x04C0599Ae5A44757c0af6F9eC3b93da8976c150A`
Amount: 20
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: cbETH `0x2Ae3F1Ec7F1F5012CFEab0185bfc7aa3cf0DEc22`
Amount: 10
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: wstETH `0xc1CBa3fCea344f92D9239c08C0568f6F2F0ee452`
Amount: 6
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: cbBTC `0xcbB7C0000aB88B473b1f5aFd9ef808440eed33Bf`
Amount: 7
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDC `0x833589fCD6eDb6E08f4c7C32D4f71b54bdA02913`
Amount: 560k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: GHO `0x6Bb7a212910682DCFdbd5BCBb3e28FB4E8da10Ee`
Amount: 96k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Cancel the following Allowance:

Asset: aBasUSDC `0x4e65fE4DbA92790696d040ac24Aa414708F5c0AB`
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Optimism

#### Programmatic Bridge

Bridge the following assets to the Ethereum Collector via the Aave Optimism bridge adapter `0xc3250A20F8a7BbDd23adE87737EE46A45Fe5543E`. The AFC will process the bridge claims on Ethereum.

Asset: WBTC `0x68f180fcCe6836688e9084f035309E29Bf0A2095`
Amount: the Collector's balance at execution (0.33 at the time of writing)

Asset: USDC.e `0x7F5c764cBc14f9669B88837ca1490cCa17c31607`
Amount: the Collector's balance at execution (32k at the time of writing)

Asset: USDT `0x94b008aA00579c1307B0EF2c499aD98a8ce58e58`
Amount: the Collector's balance at execution (32k at the time of writing)

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to Ethereum. WETH and wstETH are transferred to Ahab once on Ethereum. The AFC will first withdraw the supplied balances via the PoolExposureSteward and will process the bridge claims on Ethereum.

Asset: WETH `0x4200000000000000000000000000000000000006`
Amount: 35
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: wstETH `0x1F32b1c2345538c0c6f582fCB022739c4A194Ebb`
Amount: 16
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDC `0x0b2C639c533813f4Aa9D7837CAf62653d097Ff85`
Amount: 105k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: DAI `0xDA10009cBd5D07dd0CeCc66161FC93D7c9000da1`
Amount: 25k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Plasma

#### Programmatic Bridge

Bridge the following asset to the Ethereum Collector via the Aave GHO CCIP bridge `0x035Dec9dBE6DC0230ac05A760D9B6A70E7514243`. The bridge fee is paid in GHO.

Asset: GHO `0xb77E872A68C62CfC0dFb02C067Ecc3DA23B4bbf3`
Amount: the Collector's balance at execution (1.0M at the time of writing)

#### GSM Merkl Rewards

On the GHO USDT0 GSM `0xd06114F714beCD6f373e5cE94E07278eF46eBF37`:

1. Grant `TOKEN_RESCUER_ROLE` to the Plasma Executor Lvl 1 `0x47aAdaAE1F05C978E6aBb7568d11B7F6e0FC4d6A`.
2. Call `rescueTokens(WXPL, AFC, amount)`, with amount equal to the GSM's WXPL balance at execution (613,220 at the time of writing). Recipient: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`.
3. Revoke `TOKEN_RESCUER_ROLE` from the Plasma Executor.

### Monad

#### Programmatic Bridge

Bridge the following asset to the Ethereum Collector via the Aave GHO CCIP bridge `0x16A6D0fD02D4DAB40Fee3014faa05b39d083F4ee`. The bridge fee is paid in GHO.

Asset: GHO `0xfc421aD3C883Bf9E7C4f42dE845C4e4405799e73`
Amount: the Collector's balance at execution (299k at the time of writing)

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to Ethereum. The AFC will first withdraw the supplied balances via the PoolExposureSteward.

Asset: USDC `0x754704Bc059F8C67012fEd69BC8A327a5aafb603`
Amount: 425k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDT0 `0xe7cd86e13AC4309349F30B3435a9d337750fC82D`
Amount: 205k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

#### GSM Merkl Rewards

The AFC has claimed the Merkl rewards on behalf of the GHO USDC GSM `0x3Cf3779EEf770931543ACd2C7f6ECd1b37E35caB`. On the GSM:

1. Grant `TOKEN_RESCUER_ROLE` to the Monad Executor Lvl 1 `0xa9d0EAFF48cE1DF468f9eAeb7e628c413343F6A2`.
2. Call `rescueTokens(WMON, AFC, amount)`, with WMON `0x3bd359C1119dA7Da1D913D1C4D2B7c461115433A` and amount equal to the GSM's WMON balance at execution (1,458,970 at the time of writing). Recipient: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`.
3. Revoke `TOKEN_RESCUER_ROLE` from the Monad Executor.

### Arbitrum

#### Programmatic Bridge

Bridge the following asset to the Ethereum Collector via the Aave GHO CCIP bridge `0x812fBcd390A3C6c01C65B767413Dea6f6e24FDD0`. The bridge fee is paid in GHO.

Asset: GHO `0x7dfF72693f6A4149b17e7C6314655f6A9F7c8B33`
Amount: the Collector's balance at execution (80k at the time of writing)

Wrap the ETH held by the Collector into WETH.

Asset: ETH, wrapped into WETH `0x82aF49447D8a07e3bd95BD0d56f35241523fBab1`
Amount: the Collector's ETH balance at execution (142.56 at the time of writing)
Destination: WETH held by the Collector

Bridge the following assets, including the wrapped ETH, to the Ethereum Collector via the Aave Arbitrum bridge adapter `0x0335ffa9af5CE05590d6C9A75B645470e07744a9`. The AFC will process the bridge claims on Ethereum.

Asset: WETH `0x82aF49447D8a07e3bd95BD0d56f35241523fBab1`
Amount: the Collector's balance at execution (243 at the time of writing)

Asset: WBTC `0x2f2a2543B76A4166549F7aaB2e75Bef0aefC5B0f`
Amount: the Collector's balance at execution (7.7 at the time of writing)

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to Ethereum. The AFC will first withdraw the supplied balances via the PoolExposureSteward and will process the bridge claims on Ethereum.

Asset: USDC `0xaf88d065e77c8cC2239327C5EDb3A432268e5831`
Amount: 475k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDT0 `0xFd086bC7CD5C481DCC9C85ebE478A1C0b69FCbb9`
Amount: 130k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Polygon

#### Programmatic Bridge

Bridge the following assets to the Ethereum Collector via the Aave Polygon bridge adapter `0x1C2BA5b8ab8e795fF44387ba6d251fa65AD20b36`. The AFC will process the bridge claims on Ethereum.

Asset: USDC.e `0x2791Bca1f2de4661ED88A30C99A7a9449Aa84174`
Amount: the Collector's balance at execution (295k at the time of writing)

Asset: DAI `0x8f3Cf7ad23Cd3CaDbD9735AFf958023239c6A063`
Amount: the Collector's balance at execution (114k at the time of writing)

Asset: WETH `0x7ceB23fD6bC0adD59E62ac25578270cFf1b9f619`
Amount: the Collector's balance at execution (14 at the time of writing)

Asset: WBTC `0x1BFD67037B42Cf73acF2047067bd4F2C47D9BfD6`
Amount: the Collector's balance at execution (1.05 at the time of writing)

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to the Ethereum Collector. The AFC will first withdraw the supplied balances via the PoolExposureSteward.

Asset: USDT0 `0xc2132D05D31c914a87C6611C10748AEb04B58e8F`
Amount: 450k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDC `0x3c499c542cEF5E3811e1192ce70d8cC03d5c3359`
Amount: 230k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Mantle

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to Ethereum. The aManWETH is transferred to Ahab once on Ethereum.

Asset: aManUSDT0 `0x7053bAD224F0C021839f6AC645BdaE5F8b585b69`
Amount: 595k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aManWETH `0xeAC30Ed8609F564aE65C809C4bf42dB2fF426D2C`
Amount: 59
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Gnosis

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to Ethereum. The WETH and wstETH are transferred to Ahab once on Ethereum. The AFC will process the bridge claims on Ethereum.

Asset: aGnoWXDAI `0xd0Dd6cEF72143E22cCED4867eb0d5F2328715533`
Amount: 305k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aGnoUSDC `0xc6B7AcA6DE8a6044E0e32d0c841a89244A10D284`
Amount: 90k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aGnoUSDCe `0xC0333cb85B59a788d8C7CAe5e1Fd6E229A3E5a65`
Amount: 43k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: aGnoWETH `0xa818F1B57c201E092C4A2017A91815034326Efd1`
Amount: 15
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Sonic

#### Manual Bridge

Create the following Allowance for the AFC to bridge the asset to Ethereum. The AFC will process the bridge claim on Ethereum.

Asset: aSonUSDC `0x578Ee1ca3a8E1b54554Da1Bf7C583506C4CD11c6`
Amount: 100k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### BNB Chain

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to Ethereum. ETH and BTCB are transferred to Ahab once on Ethereum. The AFC will first withdraw the supplied balances via the PoolExposureSteward.

Asset: ETH `0x2170Ed0880ac9A755fd29B2688956BD959F933F8`
Amount: 36
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: BTCB `0x7130d2A12B9BCbFAe4f2634d864A1Ee1Ce3Ead9c`
Amount: 3
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDT `0x55d398326f99059fF775485246999027B3197955`
Amount: 310k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Asset: USDC `0x8AC76a51cc950d9822D68b83fE1Ad97B32Cd580d`
Amount: 85k
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Scroll

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to Ethereum and transfer them to Ahab. The AFC will first withdraw the supplied balances via the PoolExposureSteward and will process the bridge claims on Ethereum.

Asset: weETH `0x01f0a31698C4d065659b9bdC21B3610292a1c506`
Amount: 18
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Linea

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to Ethereum and transfer them to Ahab. The AFC will first withdraw the supplied balances via the PoolExposureSteward and will process the bridge claims on Ethereum.

Asset: WETH `0xe5D7C2a44FfDDf6b295A15c148167daaAf5Cf34f`
Amount: 18
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

## References

- Implementation: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Ethereum_November2026FundingUpdate_20261118.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Plasma_November2026FundingUpdate_20261118.sol), [AaveV3Monad](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Monad_November2026FundingUpdate_20261118.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Arbitrum_November2026FundingUpdate_20261118.sol), [AaveV3Mantle](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Mantle_November2026FundingUpdate_20261118.sol), [AaveV3Gnosis](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Gnosis_November2026FundingUpdate_20261118.sol), [AaveV3Sonic](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Sonic_November2026FundingUpdate_20261118.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Avalanche_November2026FundingUpdate_20261118.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Base_November2026FundingUpdate_20261118.sol), [AaveV3Optimism](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Optimism_November2026FundingUpdate_20261118.sol), [AaveV3Polygon](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Polygon_November2026FundingUpdate_20261118.sol), [AaveV3BNB](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3BNB_November2026FundingUpdate_20261118.sol), [AaveV3Scroll](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Scroll_November2026FundingUpdate_20261118.sol), [AaveV3Linea](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Linea_November2026FundingUpdate_20261118.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Ethereum_November2026FundingUpdate_20261118.t.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Plasma_November2026FundingUpdate_20261118.t.sol), [AaveV3Monad](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Monad_November2026FundingUpdate_20261118.t.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Arbitrum_November2026FundingUpdate_20261118.t.sol), [AaveV3Mantle](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Mantle_November2026FundingUpdate_20261118.t.sol), [AaveV3Gnosis](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Gnosis_November2026FundingUpdate_20261118.t.sol), [AaveV3Sonic](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Sonic_November2026FundingUpdate_20261118.t.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Avalanche_November2026FundingUpdate_20261118.t.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Base_November2026FundingUpdate_20261118.t.sol), [AaveV3Optimism](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Optimism_November2026FundingUpdate_20261118.t.sol), [AaveV3Polygon](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Polygon_November2026FundingUpdate_20261118.t.sol), [AaveV3BNB](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3BNB_November2026FundingUpdate_20261118.t.sol), [AaveV3Scroll](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Scroll_November2026FundingUpdate_20261118.t.sol), [AaveV3Linea](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261118_Multi_November2026FundingUpdate/AaveV3Linea_November2026FundingUpdate_20261118.t.sol)
- [Discussion](https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
