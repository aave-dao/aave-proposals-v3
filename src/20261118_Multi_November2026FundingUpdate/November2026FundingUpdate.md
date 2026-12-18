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

The payment is funded with 791,130 USD of assets held by the Avalanche Collector and 4,208,870 USD of USDC and USDT from the Ethereum Collector.

On 3 December, the AFC also transferred 3.85M of stablecoins, 244 WETH.e and 4 BTC.b to Aave Labs on Avalanche. Aave Labs converted them into around 2,812 ETH and transferred it to Ahab. These assets are not part of the $5M payment.

### ETH Consolidation

This publication gathers the DAO's ETH, ETH-correlated assets and BTC on the Ahab Safe. On Ethereum, the Collector holds around 15,800 ETH and 128 BTC. Ahab receives the around 42 BTC supplied on Aave; the 77 WBTC and 6 cbBTC held idle are sold for WETH through the MainnetSwapSteward. Ahab will leave enough aEthWETH on the Collector to fund Umbrella rewards.

On the other networks, the Collectors hold around 920 ETH and 15 BTC. Native ETH is wrapped into WETH. On Arbitrum, Optimism and Polygon, the Aave bridge adapters send the supported assets to the Ethereum Collector. The AFC receives Allowances to bridge the remaining assets.

### Asset Consolidation

The GHO held by the Collectors on Plasma, Monad, Base and Arbitrum, around 1.47M, will be bridged to Ethereum via the Aave GHO CCIP bridge to support the runway. This publication enables the new Aave GHO CCIP bridge on Base. Stablecoins on Base, Optimism, Monad, Polygon, Arbitrum, Mantle, Gnosis, Sonic and BNB Chain are bridged to Ethereum through the Aave bridge adapters where available, and otherwise by the AFC. Once on Ethereum, they can be deployed with the PoolExposureSteward and swapped to GHO with the MainnetSwapSteward.

### CEX Earn Program

We are lowering the CEX Earn program budget from around 8.2M to around 3.2M. The difference, 2M of GHO and 3M of USDT, has been returned to the Collector. The returned GHO supports the runway.

### Merit Program

The last Merit rewards were funded in June. The 610k of GHO held by the Merit Safe has been returned to the Collector.

### Expand MainnetSwapSteward

The Collector holds around 1.4M of USDtb, USDG, EURC and sUSDe that the MainnetSwapSteward cannot currently swap. Adding these tokens enables them to be converted to GHO.

### Collector ETH

The Collector holds around 3,645 ETH that is not earning yield. This publication wraps it into WETH and deposits it into the Core instance.

### GSM Merkl Rewards

The GHO GSMs on Plasma and Monad have accrued Merkl rewards, 613k WXPL and 1.46M WMON. Once claimed, these rewards sit on the GSM contracts and can only be moved by governance. This publication transfers them to the AFC, where they will be sold.

### Incentive Campaigns

Ahab holds around 285k USDC to fund incentives for specific campaigns supporting targeted growth. This publication tops it up with a 300k USDC Allowance.

A 100k USDT Allowance to the Incentive Budget Safe funds a USDT incentive campaign on Aave V4.

### Bug Bounty Payouts

This month's funding update includes 8,800 USDC of bug bounty payments for the October and November requests: 8,000 USDC to four security researchers and 800 USDC of fees to Immunefi.

### Update

The V4 Base USDC supply from the August/September Funding Update was funded with USDC held on the AFC and GHO borrowed on Ahab; the growth allowances were not drawn. The private credit pilots will use Ahab's existing wETH collateral, as the aEthLidoWETH allowance was cancelled. 100k USDC was bridged to the Incentive Budget Safe on Arc.

## Specification

### Ethereum

#### Deposit ETH

Wrap the ETH held by the Collector into WETH and deposit it into the Core instance on the Collector's behalf.

Asset: ETH (~3,645.38)
Convert: WETH `0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2`
Amount: All ETH held on Collector at time of Execution

Deposit WETH into Aave V3 Core to receive aEthWETH.

#### Aave Labs Payment

To facilitate the Aave Will Win Milestone 1 payment of $5M, create the following allowances. Of the $5M, Aave Labs will draw 4,208,870 USD from the Ethereum Collector.

Asset: aEthUSDC `0x98C23E9d8f34FEFb1B7BD6a91B7FF122F4e16F5c`
Amount: 2,104,435
Spender: Aave Labs `0x4aD8bF8e4FBaf415d51Eb394a2e097fF150353c2`

Asset: aEthUSDT `0x23878914EFE38d27C4D67Ab83ed1b93A74D4086a`
Amount: 2,104,435
Spender: Aave Labs `0x4aD8bF8e4FBaf415d51Eb394a2e097fF150353c2`

#### Bug Bounty Payments

The following bug bounty payments are to be processed to the researchers and Immunefi.

Asset: USDC `0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48`
Amount: 5,000
Recipient: Researcher `0xf648b13390BBfC37924CdAFCa4DED0893587BF39`

Asset: USDC `0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48`
Amount: 800 (500 from October and 300 from November)
Recipient: Immunefi `0x7119f398b6C06095c6E8964C1f58e7C1BAa79E18`

Asset: USDC `0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48`
Amount: 1,000
Recipient: Researcher `0x0DDE46b923eB74F1860727914f179e82b9eE47B9`

Asset: USDC `0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48`
Amount: 1,000
Recipient: Researcher `0x4992C8A2D62E72fc1aB81435dE39097491E6FD8F`

Asset: USDC `0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48`
Amount: 1,000
Recipient: Researcher `0xD766faAde3914974B49a5D971Bb5871881d7Afa7`

Forum posts, [October](https://governance.aave.com/t/aave-labs-request-for-bounty-payout-october-2026/25804) and [November](https://governance.aave.com/t/aave-labs-request-for-bounty-payout-november-2026/26313).

#### Expand MainnetSwapSteward

Add the following swappable token pairs on the `MainnetSwapSteward` with GHO as the acquirable asset.

| Token | Budget | Acquirable Asset |
| ----- | ------ | ---------------- |
| USDtb | 660k   | GHO              |
| USDG  | 400k   | GHO              |
| EURC  | 230k   | GHO              |
| sUSDe | 130k   | GHO              |

#### ETH Consolidation

Create the following Allowances for Ahab to consolidate the Collector's ETH and BTC holdings. The AFC will first withdraw the supplied balances via the PoolExposureSteward. Ahab receives the Collector's WETH through its existing WETH Allowance, updated below, and will leave enough aEthWETH on the Collector to fund Umbrella rewards.

| Token  | Amount | Address                                      |
| ------ | ------ | -------------------------------------------- |
| wstETH | 300    | `0x7f39C581F595B53c5cb19bD0b3f8dA6c935E2Ca0` |
| cbETH  | 15     | `0xBe9895146f7AF43049ca1c1AE358B0541Ea49704` |
| osETH  | 10     | `0xf1C9acDc66974dFB6dEcB12aA385b9cD01190E38` |
| ETHx   | 10     | `0xA35b1B31Ce002FBF2058D22F30f95D405200A15b` |
| tBTC   | 3      | `0x18084fbA666a33d37592fA2633fD49a74DD93a88` |
| LBTC   | 0.5    | `0x8236a87084f8B84306f72007F36F2618A5634494` |
| eBTC   | 0.1    | `0x657e8C867D8B37dCC18fA4Caead9C45EB088C642` |
| WBTC   | 45     | `0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599` |
| cbBTC  | 10     | `0xcbB7C0000aB88B473b1f5aFd9ef808440eed33Bf` |

Spender: Ahab `0xAA2461f0f0A3dE5fEAF3273eAe16DEF861cf594e`

Update the following existing Allowances:

| Token | Amount | Address                                      |
| ----- | ------ | -------------------------------------------- |
| weETH | 100    | `0xCd5fE23C85820F7B72D0926FC9b05b43E359b7ee` |
| rETH  | 40     | `0xae78736Cd615f374D3085123A210448E74Fc6393` |
| WETH  | 30,000 | `0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2` |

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

#### Base GHO CCIP Bridge

Set Base as a destination on the Ethereum Aave GHO CCIP bridge `0x7F2f96fcdC3A29Be75938d2aC3D92E7006919fe6`, so that it accepts the GHO bridged from the Base Collector.

Call `setDestinationChain` with chain selector `15971525489660198786` (Base), remote bridge `0x8B220a1bDd6A0f0f275DB7a10f4a37afE81bF8C2` and a gas limit of 450,000, in line with the existing destinations.

### Avalanche

#### Consolidate Assets

**Withdraw** the following assets from Aave V2 and V3 on Avalanche using the Pool Exposure Steward `0x0d68D50DB848dfE6012456781c1D79A11eD12a2e`.

| Token             | Amount           | Withdraw to Underlying Asset                 |
| ----------------- | ---------------- | -------------------------------------------- |
| avDAI             | All (~5,589.60)  | `0xd586E7F844cEa2F87f50152665BCbc2C279D8d70` |
| aAvaDAI           | All (~332.49)    | `0xd586E7F844cEa2F87f50152665BCbc2C279D8d70` |
| avUSDC (Bridged)  | All (~318.12)    | `0xA7D7079b0FEaD91F3e65f86E8915Cb59c1a4C664` |
| aAvaUSDC (Native) | All (~5,206.92)  | `0xB97EF9Ef8734C71904D8002F8b6Bc66Dd9c48a6E` |
| avUSDT            | All (~602.59)    | `0xc7198437980c041c805A1EDcbA50c1Ce5db95118` |
| aAvaUSDT          | All (~2,269.59)  | `0x9702230A8Ea53601f5cD2dc00fDBc13d4dF4A8c7` |
| aAvaWETH          | All (~2.93)      | `0x49D5c2BdFfac6CE2BFdB6640F4F80f226bc10bAB` |
| aAvaBTC.b         | All (~0.715)     | `0x152b9d0FdC40C096757F570A51E494bd4b943E50` |
| aAvaGHO           | All (~39,242.52) | `0xfc421aD3C883Bf9E7C4f42dE845C4e4405799e73` |

#### Aave Labs Payment

Create the following Allowances to Aave Labs to support partial payment of Milestone #1 of the Aave Will Win proposal.

| Token            | Amount  | Address                                      |
| ---------------- | ------- | -------------------------------------------- |
| DAI.e            | 235,500 | `0xd586E7F844cEa2F87f50152665BCbc2C279D8d70` |
| USDC.e (Bridged) | 51,300  | `0xA7D7079b0FEaD91F3e65f86E8915Cb59c1a4C664` |
| USDC (Native)    | 208,500 | `0xB97EF9Ef8734C71904D8002F8b6Bc66Dd9c48a6E` |
| USDT.e (Bridged) | 29,800  | `0xc7198437980c041c805A1EDcbA50c1Ce5db95118` |
| USDT (Native)    | 95,250  | `0x9702230A8Ea53601f5cD2dc00fDBc13d4dF4A8c7` |
| WETH.e           | 20.90   | `0x49D5c2BdFfac6CE2BFdB6640F4F80f226bc10bAB` |
| WBTC.e           | 1.11    | `0x50b7545627a5162F82A992c33b87aDc75187B218` |
| BTC.b            | 1.02    | `0x152b9d0FdC40C096757F570A51E494bd4b943E50` |
| GHO              | 39,300  | `0xfc421aD3C883Bf9E7C4f42dE845C4e4405799e73` |

Spender: Aave Labs `0x4aD8bF8e4FBaf415d51Eb394a2e097fF150353c2`

Value of assets: 659,650 USD in stablecoins, 30,305 USD in WETH, and 101,175 USD in BTC, totalling 791,130 USD at the time of writing.

### Base

#### Wrap ETH

Wrap the ETH held by the Collector into WETH.

Asset: ETH (~123.88)
Convert: WETH `0x4200000000000000000000000000000000000006`
Amount: All ETH held on Collector at the time of Execution

#### Consolidate Assets

**Withdraw** the following assets from Aave V3 on Base using the Pool Exposure Steward `0x4f1F3E32f20847a4c9F002882eB607aD750b6115`.

| Token               | Amount            | Withdraw to Underlying Asset                 |
| ------------------- | ----------------- | -------------------------------------------- |
| aBasWETH            | All (~327.06)     | `0x4200000000000000000000000000000000000006` |
| aBasUSDbC (Bridged) | All (~18,081.19)  | `0xd9aAEc86B65D86f6A7B5B1b0c42FFA531710b6CA` |
| aBasUSDC (Native)   | All (~212,042.96) | `0x833589fCD6eDb6E08f4c7C32D4f71b54bdA02913` |
| aBasweETH           | All (~16.06)      | `0x04C0599Ae5A44757c0af6F9eC3b93da8976c150A` |
| aBascbETH           | All (~9.35)       | `0x2Ae3F1Ec7F1F5012CFEab0185bfc7aa3cf0DEc22` |
| aBaswstETH          | All (~5.40)       | `0xc1CBa3fCea344f92D9239c08C0568f6F2F0ee452` |
| aBascbBTC           | All (~5.45)       | `0xcbB7C0000aB88B473b1f5aFd9ef808440eed33Bf` |
| aBasGHO             | All (~90,877.50)  | `0x6Bb7a212910682DCFdbd5BCBb3e28FB4E8da10Ee` |

#### Programmatic Bridge

Bridge the following asset to the Ethereum Collector via the Aave GHO CCIP bridge `0x8B220a1bDd6A0f0f275DB7a10f4a37afE81bF8C2`. The bridge fee is paid in GHO.

Note: the Ethereum bridge only accepts messages from Base once the Base destination is set (see Ethereum, Base GHO CCIP Bridge). The Ethereum payload must execute before the Base payload, or within 10 minutes of it, and execution is to be monitored. If this is not respected, the message will fail and the bridged GHO will remain on the Ethereum bridge until its owner, the Ethereum Executor, recovers it to the Collector via `recoverFailedMessageTokens`.

| Token | Amount           | Address                                      |
| ----- | ---------------- | -------------------------------------------- |
| GHO   | All (~90,877.50) | `0x6Bb7a212910682DCFdbd5BCBb3e28FB4E8da10Ee` |

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to Ethereum. ETH and BTC assets are transferred to Ahab once on Ethereum. The AFC will first withdraw the supplied balances via the PoolExposureSteward and will process the bridge claims on Ethereum.

| Token           | Amount  | Address                                      |
| --------------- | ------- | -------------------------------------------- |
| WETH            | 700     | `0x4200000000000000000000000000000000000006` |
| USDbC (Bridged) | 18,000  | `0xd9aAEc86B65D86f6A7B5B1b0c42FFA531710b6CA` |
| USDC (Native)   | 212,100 | `0x833589fCD6eDb6E08f4c7C32D4f71b54bdA02913` |
| weETH           | 16.00   | `0x04C0599Ae5A44757c0af6F9eC3b93da8976c150A` |
| cbETH           | 9.35    | `0x2Ae3F1Ec7F1F5012CFEab0185bfc7aa3cf0DEc22` |
| wstETH          | 5.56    | `0xc1CBa3fCea344f92D9239c08C0568f6F2F0ee452` |
| cbBTC           | 5.45    | `0xcbB7C0000aB88B473b1f5aFd9ef808440eed33Bf` |

Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Cancel the following Allowance:

Asset: aBasUSDC `0x4e65fE4DbA92790696d040ac24Aa414708F5c0AB`
Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Optimism

#### Consolidate Assets

**Withdraw** the following assets from Aave V3 on Optimism using the Pool Exposure Steward `0x4684b645386525057526EB85854045914Fe389d6`.

| Token      | Amount           | Withdraw to Underlying Asset                 |
| ---------- | ---------------- | -------------------------------------------- |
| aOptWETH   | All (~30.10)     | `0x4200000000000000000000000000000000000006` |
| aOptwstETH | All (~15.60)     | `0x1F32b1c2345538c0c6f582fCB022739c4A194Ebb` |
| aOptWBTC   | All (~0.082)     | `0x68f180fcCe6836688e9084f035309E29Bf0A2095` |
| aOptDAI    | All (~20,442.05) | `0xDA10009cBd5D07dd0CeCc66161FC93D7c9000da1` |
| aOptUSDCn  | All (~85,942.31) | `0x0b2C639c533813f4Aa9D7837CAf62653d097Ff85` |

#### Programmatic Bridge

Bridge the following assets to the Ethereum Collector via the Aave Optimism bridge adapter `0xc3250A20F8a7BbDd23adE87737EE46A45Fe5543E`.

| Token            | Amount          | Address                                      |
| ---------------- | --------------- | -------------------------------------------- |
| WBTC             | All (0.415)     | `0x68f180fcCe6836688e9084f035309E29Bf0A2095` |
| USDC.e (Bridged) | All (31,852.15) | `0x7F5c764cBc14f9669B88837ca1490cCa17c31607` |
| USDT             | All (32,390.58) | `0x94b008aA00579c1307B0EF2c499aD98a8ce58e58` |

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to the Ethereum Collector.

| Token         | Amount | Address                                      |
| ------------- | ------ | -------------------------------------------- |
| WETH          | 31     | `0x4200000000000000000000000000000000000006` |
| wstETH        | 16     | `0x1F32b1c2345538c0c6f582fCB022739c4A194Ebb` |
| USDC (Native) | 86,500 | `0x0b2C639c533813f4Aa9D7837CAf62653d097Ff85` |
| DAI           | 20,500 | `0xDA10009cBd5D07dd0CeCc66161FC93D7c9000da1` |

Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Plasma

#### Consolidate Assets

**Withdraw** the following assets from Aave V3 on Plasma using the Pool Exposure Steward `0xB5c5D35553826d681F3f3CC5Bae6cfA0446dE706`.

| Token | Amount       | Address                                      |
| ----- | ------------ | -------------------------------------------- |
| GHO   | All (742.58) | `0xb77E872A68C62CfC0dFb02C067Ecc3DA23B4bbf3` |

#### Programmatic Bridge

Bridge the following asset to the Ethereum Collector via the Aave GHO CCIP bridge `0x035Dec9dBE6DC0230ac05A760D9B6A70E7514243`. The bridge fee is paid in GHO.

| Token | Amount             | Address                                      |
| ----- | ------------------ | -------------------------------------------- |
| GHO   | All (1,002,920.38) | `0xb77E872A68C62CfC0dFb02C067Ecc3DA23B4bbf3` |

#### GSM Merkl Rewards

On the GHO USDT0 GSM `0xd06114F714beCD6f373e5cE94E07278eF46eBF37`:

1. Grant `TOKEN_RESCUER_ROLE` to the Plasma Executor Lvl 1 `0x47aAdaAE1F05C978E6aBb7568d11B7F6e0FC4d6A`.
2. Call `rescueTokens(WXPL, AFC, amount)`, with amount equal to the GSM's WXPL balance at execution (613,220 at the time of writing). Recipient: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`.
3. Revoke `TOKEN_RESCUER_ROLE` from the Plasma Executor.

### Monad

#### Consolidate Assets

**Withdraw** the following assets from Aave V3 on Monad using the Pool Exposure Steward `0x72EAfbD4331dD482f5c8135fF0452d97da6F77B0`.

| Token    | Amount           | Address                                      |
| -------- | ---------------- | -------------------------------------------- |
| aMonGHO  | All (445.89)     | `0xfc421aD3C883Bf9E7C4f42dE845C4e4405799e73` |
| aMonUSDC | All (268,410.78) | `0x754704Bc059F8C67012fEd69BC8A327a5aafb603` |
| aMonUSDT | All (130,982.09) | `0xe7cd86e13AC4309349F30B3435a9d337750fC82D` |

#### Programmatic Bridge

Bridge the following asset to the Ethereum Collector via the Aave GHO CCIP bridge `0x16A6D0fD02D4DAB40Fee3014faa05b39d083F4ee`. The bridge fee is paid in GHO.

| Token | Amount           | Address                                      |
| ----- | ---------------- | -------------------------------------------- |
| GHO   | All (299,701.42) | `0xfc421aD3C883Bf9E7C4f42dE845C4e4405799e73` |

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to the Ethereum Collector.

| Token | Amount  | Address                                      |
| ----- | ------- | -------------------------------------------- |
| USDC  | 268,500 | `0x754704Bc059F8C67012fEd69BC8A327a5aafb603` |
| USDT  | 131,000 | `0xe7cd86e13AC4309349F30B3435a9d337750fC82D` |

Monad Collector Contract: `0x22A14267f9F8bA21D11898F0772e652B09e6A8A1`

Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

#### GSM Merkl Rewards

The AFC has claimed the Merkl rewards on behalf of the GHO USDC GSM `0x3Cf3779EEf770931543ACd2C7f6ECd1b37E35caB`.

On the GSM:

1. Grant `TOKEN_RESCUER_ROLE` to the Monad Executor Lvl 1 `0xa9d0EAFF48cE1DF468f9eAeb7e628c413343F6A2`.
2. Call `rescueTokens(WMON, AFC, amount)`, with WMON `0x3bd359C1119dA7Da1D913D1C4D2B7c461115433A` and amount equal to the GSM's WMON balance at execution (1,458,970 at the time of writing). Recipient: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`.
3. Revoke `TOKEN_RESCUER_ROLE` from the Monad Executor.

### Arbitrum

#### Consolidate Assets

Wrap the ETH held by the Collector into WETH.

Asset: ETH (~142.56)
Convert: WETH `0x82aF49447D8a07e3bd95BD0d56f35241523fBab1`
Amount: All ETH held on Collector at the time of Execution

**Withdraw** the following assets from Aave V3 on Arbitrum using the Pool Exposure Steward `0xfB1D12D7C9c3Eb6b40fe0502801CdFCE816a0d18`.

| Token        | Amount            | Withdraw to Underlying Asset                 |
| ------------ | ----------------- | -------------------------------------------- |
| aArbWETH     | All (~272.23)     | `0x82aF49447D8a07e3bd95BD0d56f35241523fBab1` |
| aArbDAI      | All (~23,577.03)  | `0xDA10009cBd5D07dd0CeCc66161FC93D7c9000da1` |
| aArbUSDC (e) | All (~63,113.06)  | `0xFF970A61A04b1cA14834A43f5dE4533eBDDB5CC8` |
| aArbUSDCn    | All (~282,885.08) | `0xaf88d065e77c8cC2239327C5EDb3A432268e5831` |
| aArbUSDt0    | All (~73,922.36)  | `0xFd086bC7CD5C481DCC9C85ebE478A1C0b69FCbb9` |
| aArbWBTC     | All (~1.50)       | `0x2f2a2543B76A4166549F7aaB2e75Bef0aefC5B0f` |
| aArbGHO      | All (~77.41)      | `0x7dfF72693f6A4149b17e7C6314655f6A9F7c8B33` |

#### Programmatic Bridge

Using the Bridge Adapter to Arbitrum’s canonical bridge, move the following assets from Arbitrum to Ethereum:

| Token            | Amount           | Address                                      |
| ---------------- | ---------------- | -------------------------------------------- |
| WETH             | All (272.23)     | `0x82aF49447D8a07e3bd95BD0d56f35241523fBab1` |
| WBTC             | All (~9.18)      | `0x2f2a2543B76A4166549F7aaB2e75Bef0aefC5B0f` |
| DAI              | All (~23,577.03) | `0xDA10009cBd5D07dd0CeCc66161FC93D7c9000da1` |
| USDC.e (bridged) | All (~63,113.06) | `0xFF970A61A04b1cA14834A43f5dE4533eBDDB5CC8` |

Arbitrum Canonical Bridge Adapter: `0x0335ffa9af5CE05590d6C9A75B645470e07744a9`

#### GHO CCIP Bridge

Bridge the following asset to the Ethereum Collector via the Aave GHO CCIP bridge `0x812fBcd390A3C6c01C65B767413Dea6f6e24FDD0`. The bridge fee is paid in GHO.

| Token | Amount           | Address                                      |
| ----- | ---------------- | -------------------------------------------- |
| GHO   | All (~80,325.48) | `0x7dfF72693f6A4149b17e7C6314655f6A9F7c8B33` |

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to the Ethereum Collector.

| Asset         | Amount  | Address                                      |
| ------------- | ------- | -------------------------------------------- |
| USDT0         | 74,000  | `0xFd086bC7CD5C481DCC9C85ebE478A1C0b69FCbb9` |
| USDC (native) | 283,000 | `0xaf88d065e77c8cC2239327C5EDb3A432268e5831` |

Arbitrum Collector Contract: `0x053D55f9B5AF8694c503EB288a1B7E552f590710`

Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

Upon receiving funds on Ethereum, the AFC will process the bridge claims, directing the assets to Aave’s Collector Contract, where the Aave Finance Steward will be used to deposit the funds into the Aave V3 Core instance.

Upon receipt of the WETH, the Aave Finance Stewards will transfer WETH from the Collector using the existing WETH Allowance. This routing supports current automated accounting data pipelines that record fund movements against different DAO budgets.

### Polygon

#### Consolidate Assets

**Withdraw** the following assets from Aave V2 and V3 on Polygon using the Pool Exposure Steward `0xE5b11ab4D36E58C9171e3DB98Ba17336606Cd6ef`.

| Token              | Amount            | Withdraw to Underlying Asset                 |
| ------------------ | ----------------- | -------------------------------------------- |
| aPolUSDT           | All (~331,109.50) | `0xc2132D05D31c914a87C6611C10748AEb04B58e8F` |
| aPolUSDCn (native) | All (~166,656.93) | `0x3c499c542cEF5E3811e1192ce70d8cC03d5c3359` |
| aPolUSDC (bridged) | All (~1,595.33)   | `0x2791Bca1f2de4661ED88A30C99A7a9449Aa84174` |
| aPolWBTC           | All (~1.045)      | `0x1BFD67037B42Cf73acF2047067bd4F2C47D9BfD6` |
| aPolWETH           | All (~6.43)       | `0x7ceB23fD6bC0adD59E62ac25578270cFf1b9f619` |
| aPolDAI            | All (~267.69)     | `0x8f3Cf7ad23Cd3CaDbD9735AFf958023239c6A063` |
| amDAI              | All (~400.96)     | `0x8f3Cf7ad23Cd3CaDbD9735AFf958023239c6A063` |
| amUSDC.e           | All (~756.20)     | `0x2791Bca1f2de4661ED88A30C99A7a9449Aa84174` |
| amUSDT             | All (~1,163.56)   | `0xc2132D05D31c914a87C6611C10748AEb04B58e8F` |

#### Programmatic Bridge

Using the Bridge Adapter to Polygon’s canonical bridge `0x1C2BA5b8ab8e795fF44387ba6d251fa65AD20b36`, move the following assets from Polygon to Ethereum:

| Token            | Amount            | Address                                      |
| ---------------- | ----------------- | -------------------------------------------- |
| USDC.e (bridged) | All (~299,211.27) | `0x2791Bca1f2de4661ED88A30C99A7a9449Aa84174` |
| WETH             | All (~20.46)      | `0x7ceB23fD6bC0adD59E62ac25578270cFf1b9f619` |
| DAI              | All (~115,131.65) | `0x8f3Cf7ad23Cd3CaDbD9735AFf958023239c6A063` |
| WBTC             | All (~2.13)       | `0x1BFD67037B42Cf73acF2047067bd4F2C47D9BfD6` |

#### Manual Bridge

Create the following Allowances for the AFC to bridge the assets to the Ethereum Collector.

| Asset         | Amount  | Address                                      |
| ------------- | ------- | -------------------------------------------- |
| USDT          | 335,000 | `0xc2132D05D31c914a87C6611C10748AEb04B58e8F` |
| USDC (native) | 169,000 | `0x3c499c542cEF5E3811e1192ce70d8cC03d5c3359` |

Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Mantle

Create the following Allowances for the AFC to transfer funds from the Collector and bridge the assets to Ethereum. The WETH, upon being transferred to the Collector, will then be transferred to the Ahab Safe with the other WETH holdings.

| Asset     | Amount  | Address                                      |
| --------- | ------- | -------------------------------------------- |
| aManUSDT0 | 580,000 | `0x7053bAD224F0C021839f6AC645BdaE5F8b585b69` |
| aManWETH  | 58.5    | `0xeAC30Ed8609F564aE65C809C4bf42dB2fF426D2C` |
| aManUSDe  | 23,200  | `0xb9aCA933C9c0aa854a6DBb7b12f0CC3FdaC15ee7` |
| aManUSDC  | 29,000  | `0xcb8164415274515867ec43CbD284ab5d6d2b304F` |

Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Gnosis

#### Consolidate Assets

**Withdraw** the following assets from Aave V3 on Gnosis using the Pool Exposure Steward `0xdA12A8F009258592A9B5618129259992858636dc`.

| Asset     | Amount            | Withdraw to Underlying Asset                 |
| --------- | ----------------- | -------------------------------------------- |
| aGnoWXDAI | All (~301,904.31) | `0xe91D153E0b41518A2Ce8Dd3D7944Fa863463a97d` |
| aGnoUSDC  | All (~89,694.07)  | `0xDDAfbb505ad214D7b80b1f830fcCc89B60fb7A83` |
| aGnoWETH  | All (~13.93)      | `0x6A023CCd1ff6F2045C3309768eAd9E68F978f6e1` |
| aGnoUSDCe | All (~41,012.95)  | `0x2a22f9c3b484c3629090FeED35F17Ff8F88f76F0` |

Create the following Allowances for the AFC to transfer funds from the Collector and bridge the assets to Ethereum.

| Asset  | Amount  | Address                                      |
| ------ | ------- | -------------------------------------------- |
| WXDAI  | 302,000 | `0xe91D153E0b41518A2Ce8Dd3D7944Fa863463a97d` |
| USDC   | 90,000  | `0xDDAfbb505ad214D7b80b1f830fcCc89B60fb7A83` |
| WETH   | 14      | `0x6A023CCd1ff6F2045C3309768eAd9E68F978f6e1` |
| USDC.e | 41,000  | `0x2a22f9c3b484c3629090FeED35F17Ff8F88f76F0` |

Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Sonic

#### Consolidate Assets

**Withdraw** the following assets from Aave V3 on Sonic using the Pool Exposure Steward `0x4A137d528444Cc0346320CFa5C80FFc68087D7F9`.

| Asset    | Amount              | Withdraw to Underlying Asset                 |
| -------- | ------------------- | -------------------------------------------- |
| aSonUSDC | All (~112,126.91)   | `0x29219dd400f2Bf60E5a23d13Be72B486D4038894` |
| aSonwS   | All (~1,452,248.53) | `0x039e2fB66102314Ce7b64Ce5Ce3E5183bc94aD38` |
| aSonstS  | All (~56,507.62)    | `0xE5DA20F15420aD15DE0fa650600aFc998bbE3955` |
| aSonWETH | All (~2.83)         | `0x50c42dEAcD8Fc9773493ED674b675bE577f2634b` |

Create the following Allowances for the AFC to transfer funds from the Collector and bridge the assets to Ethereum. The AFC will swap the wS and stS into USDC on Sonic before bridging it to the Ethereum Collector, as USDC offers deeper liquidity.

| Asset | Amount    | Address                                      |
| ----- | --------- | -------------------------------------------- |
| USDC  | 113,000   | `0x29219dd400f2Bf60E5a23d13Be72B486D4038894` |
| wS    | 1,455,000 | `0x039e2fB66102314Ce7b64Ce5Ce3E5183bc94aD38` |
| stS   | 56,550    | `0xE5DA20F15420aD15DE0fa650600aFc998bbE3955` |
| WETH  | 3         | `0x50c42dEAcD8Fc9773493ED674b675bE577f2634b` |

Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### BNB Chain

#### Consolidate Assets

**Withdraw** the following assets from Aave V3 on BNB Chain using the Pool Exposure Steward `0x58AfE45eE7D7f2AE9c26827F33A6f319Feb68Df8`.

| Asset    | Amount            | Withdraw to Underlying Asset                 |
| -------- | ----------------- | -------------------------------------------- |
| aBnbETH  | All (~34.10)      | `0x2170Ed0880ac9A755fd29B2688956BD959F933F8` |
| aBnbUSDC | All (~62,072.16)  | `0x8AC76a51cc950d9822D68b83fE1Ad97B32Cd580d` |
| aBnbUSDT | All (~233,779.31) | `0x55d398326f99059fF775485246999027B3197955` |
| aBnbBTCB | All (~2.23)       | `0x7130d2A12B9BCbFAe4f2634d864A1Ee1Ce3Ead9c` |

Create the following Allowances for the AFC to transfer funds from the Collector and bridge the assets to Ethereum.

| Asset | Amount  | Address                                      |
| ----- | ------- | -------------------------------------------- |
| ETH   | 36      | `0x2170Ed0880ac9A755fd29B2688956BD959F933F8` |
| USDC  | 63,715  | `0x8AC76a51cc950d9822D68b83fE1Ad97B32Cd580d` |
| USDT  | 238,800 | `0x55d398326f99059fF775485246999027B3197955` |
| BTCB  | 2.5     | `0x7130d2A12B9BCbFAe4f2634d864A1Ee1Ce3Ead9c` |

Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Scroll

#### Consolidate Assets

**Withdraw** the following assets from Aave V3 on Scroll using the Pool Exposure Steward `0xf4c8A85fee25f055795E5DcDF39b447aD5761aC7`.

| Asset      | Amount           | Withdraw to Underlying Asset                 |
| ---------- | ---------------- | -------------------------------------------- |
| aScrUSDC   | All (~14,137.90) | `0x06eFdBFf2a14a7c8E15944D1F4A48F9F95F663A4` |
| aScrWETH   | All (~1.43)      | `0x5300000000000000000000000000000000000004` |
| aScrweETH  | All (~16.92)     | `0x01f0a31698C4d065659b9bdC21B3610292a1c506` |
| aScrwstETH | All (~4.94)      | `0xf610A9dfB7C89644979b4A0f27063E9e7d7Cda32` |

Note: The Scroll market is **frozen**; only withdrawals are available.

Create the following Allowances for the AFC to transfer funds from the Collector and bridge the assets to Ethereum.

| Asset  | Amount | Address                                      |
| ------ | ------ | -------------------------------------------- |
| USDC   | 14,500 | `0x06eFdBFf2a14a7c8E15944D1F4A48F9F95F663A4` |
| WETH   | 2      | `0x5300000000000000000000000000000000000004` |
| weETH  | 17     | `0x01f0a31698C4d065659b9bdC21B3610292a1c506` |
| wstETH | 5      | `0xf610A9dfB7C89644979b4A0f27063E9e7d7Cda32` |

Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

### Linea

#### Consolidate Assets

**Withdraw** the following assets from Aave V3 on Linea using the Pool Exposure Steward `0x07Fc6Fa43Cf6b08d24679ebf8060386b4D41B702`.

| Asset    | Amount       | Withdraw to Underlying Asset                 |
| -------- | ------------ | -------------------------------------------- |
| aLinWETH | All (~16.61) | `0xe5D7C2a44FfDDf6b295A15c148167daaAf5Cf34f` |

Create the following Allowances for the AFC to transfer funds from the Collector and bridge the assets to Ethereum.

| Asset | Amount | Address                                      |
| ----- | ------ | -------------------------------------------- |
| WETH  | 17     | `0xe5D7C2a44FfDDf6b295A15c148167daaAf5Cf34f` |

Spender: AFC `0x22740deBa78d5a0c24C58C740e3715ec29de1bFa`

## References

- Implementation: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Ethereum_November2026FundingUpdate_20261118.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Plasma_November2026FundingUpdate_20261118.sol), [AaveV3Monad](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Monad_November2026FundingUpdate_20261118.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Arbitrum_November2026FundingUpdate_20261118.sol), [AaveV3Mantle](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Mantle_November2026FundingUpdate_20261118.sol), [AaveV3Gnosis](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Gnosis_November2026FundingUpdate_20261118.sol), [AaveV3Sonic](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Sonic_November2026FundingUpdate_20261118.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Avalanche_November2026FundingUpdate_20261118.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Base_November2026FundingUpdate_20261118.sol), [AaveV3Optimism](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Optimism_November2026FundingUpdate_20261118.sol), [AaveV3Polygon](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Polygon_November2026FundingUpdate_20261118.sol), [AaveV3BNB](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3BNB_November2026FundingUpdate_20261118.sol), [AaveV3Scroll](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Scroll_November2026FundingUpdate_20261118.sol), [AaveV3Linea](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Linea_November2026FundingUpdate_20261118.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Ethereum_November2026FundingUpdate_20261118.t.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Plasma_November2026FundingUpdate_20261118.t.sol), [AaveV3Monad](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Monad_November2026FundingUpdate_20261118.t.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Arbitrum_November2026FundingUpdate_20261118.t.sol), [AaveV3Mantle](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Mantle_November2026FundingUpdate_20261118.t.sol), [AaveV3Gnosis](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Gnosis_November2026FundingUpdate_20261118.t.sol), [AaveV3Sonic](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Sonic_November2026FundingUpdate_20261118.t.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Avalanche_November2026FundingUpdate_20261118.t.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Base_November2026FundingUpdate_20261118.t.sol), [AaveV3Optimism](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Optimism_November2026FundingUpdate_20261118.t.sol), [AaveV3Polygon](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Polygon_November2026FundingUpdate_20261118.t.sol), [AaveV3BNB](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3BNB_November2026FundingUpdate_20261118.t.sol), [AaveV3Scroll](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Scroll_November2026FundingUpdate_20261118.t.sol), [AaveV3Linea](https://github.com/aave-dao/aave-proposals-v3/blob/89d395e7451a20d663d68eeb80114106dfbcfd39/src/20261118_Multi_November2026FundingUpdate/AaveV3Linea_November2026FundingUpdate_20261118.t.sol)
- [Discussion](https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
