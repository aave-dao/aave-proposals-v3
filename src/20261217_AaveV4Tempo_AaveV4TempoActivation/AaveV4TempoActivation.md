---
title: "Aave V4 Tempo Activation"
author: "Aave Labs"
discussions: "https://governance.aave.com/t/arfc-aave-v4-deployment-on-tempo/25857"
---

## Simple summary

This payload activates Aave Protocol V4 on Tempo. It accepts the ownership of the Risk Steward for the Security Council Executor, grants the Risk Steward its roles, and clears the `halted` flag on four of the five asset-spoke pairs of the Core Hub.

The OUSD TokenizationSpoke (`waCoreOUSD`) stays halted at activation as a precaution. The Security Council can enable it later with one `updateSpokeHalted` call.

## Motivation

The [ARFC](https://governance.aave.com/t/arfc-aave-v4-deployment-on-tempo/25857) proposes deploying Aave V4 on Tempo with one Hub and one Spoke. The market parameters are the ones LlamaRisk published in the [ARFC thread](https://governance.aave.com/t/arfc-aave-v4-deployment-on-tempo/25857/7).

The market is deployed and configured with every asset-spoke pair halted. No supply or borrow is possible until this payload runs.

The payload is not executed by a PayloadsController. The Aave V4 Security Council Safe ([0x187AAE17d4931310B3fc75743e7F16Bdc9eD77e9](https://explore.tempo.xyz/address/0x187AAE17d4931310B3fc75743e7F16Bdc9eD77e9), 5 of 8) executes it through its Executor ([0x74516924b6385F7F2290c5d8edd809aFeAe88429](https://explore.tempo.xyz/address/0x74516924b6385F7F2290c5d8edd809aFeAe88429)). The Governance Executor and the PayloadsController on Tempo hold no role and own no contract of this market.

## Specification

### Market design

The Core Hub lists cbBTC and OUSD. It has one borrowing Spoke and one tokenization Spoke.

| Contract               | Address                                                                                                                    | Role                                                                                                      |
| ---------------------- | -------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| Core Hub               | [0x75c61FC40bB17f74008ae035996842Fa734228bC](https://explore.tempo.xyz/address/0x75c61FC40bB17f74008ae035996842Fa734228bC) | Holds the cbBTC and OUSD liquidity                                                                        |
| Main Spoke             | [0x4BD03a51f49E67eD111Fa4BE31c0a3896296ae12](https://explore.tempo.xyz/address/0x4BD03a51f49E67eD111Fa4BE31c0a3896296ae12) | cbBTC is collateral and cannot be borrowed. OUSD is borrowable, not collateral                            |
| OUSD TokenizationSpoke | [0x9970c662ebfffE0A1c765071739D839979F9FB1F](https://explore.tempo.xyz/address/0x9970c662ebfffE0A1c765071739D839979F9FB1F) | `Wrapped Aave Core OUSD` (`waCoreOUSD`), an ERC-4626 share token, supply only. Stays halted at activation |
| TreasurySpoke          | [0xC80fdca153c7f09f4599a584847299BADc29859F](https://explore.tempo.xyz/address/0xC80fdca153c7f09f4599a584847299BADc29859F) | Fee receiver of both assets                                                                               |

Both tokens have 6 decimals.

| Asset | Address                                                                                                                    |
| ----- | -------------------------------------------------------------------------------------------------------------------------- |
| cbBTC | [0x20C000000000000000000000c412Ec89D0c08be5](https://explore.tempo.xyz/address/0x20C000000000000000000000c412Ec89D0c08be5) |
| OUSD  | [0x20c0000000000000000000006a37DA5C996874BE](https://explore.tempo.xyz/address/0x20c0000000000000000000006a37DA5C996874BE) |

### Core Hub parameters

| Asset | Liquidity fee | Optimal usage | Base rate | Slope 1 | Slope 2 | Fee receiver  | Reinvestment controller |
| ----- | ------------- | ------------- | --------- | ------- | ------- | ------------- | ----------------------- |
| cbBTC | 0.00%         | 99.00%        | 0.00%     | 0.00%   | 0.00%   | TreasurySpoke | None                    |
| OUSD  | 10.00%        | 90.00%        | 0.00%     | 4.50%   | 20.00%  | TreasurySpoke | None                    |

### Main Spoke liquidation configuration

| Target health factor | Health factor for max bonus | Liquidation bonus factor |
| -------------------- | --------------------------- | ------------------------ |
| 1.24                 | 0.90                        | 90.00%                   |

### Main Spoke reserves

No reserve is paused or frozen.

| Reserve | Collateral factor | Max liquidation bonus | Liquidation fee | Borrowable | Collateral risk | Receive shares |
| ------- | ----------------- | --------------------- | --------------- | ---------- | --------------- | -------------- |
| cbBTC   | 78.00%            | 7.77%                 | 10.00%          | FALSE      | 0               | TRUE           |
| OUSD    | 0.00%             | 0.00%                 | 0.00%           | TRUE       | 0               | TRUE           |

### Add caps, draw caps and risk premium thresholds

Caps are in whole tokens. The TreasurySpoke add cap is the maximum the Hub allows. Every pair is active. The last column is the `halted` flag once the payload has run.

| Asset | Spoke                  | Add cap    | Draw cap   | Risk premium threshold | Halted after activation |
| ----- | ---------------------- | ---------- | ---------- | ---------------------- | ----------------------- |
| cbBTC | Main Spoke             | 250        | 0          | 0                      | FALSE                   |
| OUSD  | Main Spoke             | 25,000,000 | 22,500,000 | 1100.00%               | FALSE                   |
| OUSD  | OUSD TokenizationSpoke | 2,500,000  | 0          | 0                      | TRUE                    |
| cbBTC | TreasurySpoke          | Maximum    | 0          | 0                      | FALSE                   |
| OUSD  | TreasurySpoke          | Maximum    | 0          | 0                      | FALSE                   |

### Oracle configuration

The Main Spoke oracle has 8 decimals.

| Reserve | Price source                                                                                                               | Kind                                       |
| ------- | -------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------ |
| cbBTC   | [0x09025C12E6aA648a209f68B82839b786fbAea2d1](https://explore.tempo.xyz/address/0x09025C12E6aA648a209f68B82839b786fbAea2d1) | Chainlink cbBTC / USD proxy, 8 decimals    |
| OUSD    | [0xCcE4d712CA51098e89F26f79F114132942DE9134](https://explore.tempo.xyz/address/0xCcE4d712CA51098e89F26f79F114132942DE9134) | `OneUSDFixedAdapter`, fixed price of 1 USD |

### Parameters taken from the live Aave V4 markets

LlamaRisk's post does not set the following values. They follow the Aave V4 markets that are live on other networks.

| Parameter                                               | Value                     |
| ------------------------------------------------------- | ------------------------- |
| cbBTC liquidity fee and interest rate curve             | 0, 99% optimal usage      |
| Fee receiver and reinvestment controller of both assets | TreasurySpoke, none       |
| OUSD max liquidation bonus and liquidation fee          | 0, OUSD is not collateral |
| Risk premium threshold of the OUSD TokenizationSpoke    | 0                         |
| TreasurySpoke add cap                                   | Maximum                   |
| Oracle decimals, maximum number of reserves per user    | 8, 65535                  |

### What the payload does

1. Calls `acceptOwnership()` on the Risk Steward ([0x2Ce400703dAcc37b7edFA99D228b8E70a4d3831B](https://explore.tempo.xyz/address/0x2Ce400703dAcc37b7edFA99D228b8E70a4d3831B)). The payload runs as the Security Council Executor, which becomes the owner.
2. Grants the Risk Steward `HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE` (200) and `SPOKE_CONFIGURATOR_DOMAIN_ADMIN_ROLE` (400) on the AccessManager ([0x0a5E3925ba7d67013d3041297AB904A2204c011a](https://explore.tempo.xyz/address/0x0a5E3925ba7d67013d3041297AB904A2204c011a)), with no execution delay.
3. Grants the Risk Steward `RISK_ADMIN` on the ACL manager ([0xeD1706A278980ea6d12c2415cA2Fd538351a80F7](https://explore.tempo.xyz/address/0xeD1706A278980ea6d12c2415cA2Fd538351a80F7)).
4. Calls `HubConfigurator.updateSpokeHalted(hub, assetId, spoke, false)` for every asset of the Core Hub and every spoke registered for it, except the OUSD TokenizationSpoke. The pairs are read from the Hub at execution time. There are five today: the TreasurySpoke and the Main Spoke on both assets, and the OUSD TokenizationSpoke. The payload unhalts the first four.

The payload does not change caps, `active` flags, risk premium thresholds, reserves, oracles, or any other role or owner. It does not change anything on the OUSD TokenizationSpoke pair.

The Risk Steward is already configured with the same bounds and cooldowns as the Arc Risk Steward. Its risk council is the Safe [0x2D076d4715b34DB795F9E0F3440DBB8a40177a6B](https://explore.tempo.xyz/address/0x2D076d4715b34DB795F9E0F3440DBB8a40177a6B) (2 of 2).

### OUSD TokenizationSpoke

The OUSD TokenizationSpoke (`waCoreOUSD`) stays halted at activation as a precaution. Deposits and mints revert with `SpokeHalted` while it is halted. Its add cap, draw cap, risk premium threshold and `active` flag stay as configured.

The Security Council can enable it later with one call to the HubConfigurator ([0xBc4aF653F60Ca0be24AcB34A8738dFeA65c4d55E](https://explore.tempo.xyz/address/0xBc4aF653F60Ca0be24AcB34A8738dFeA65c4d55E)), sent through its Executor, which holds role 200:

```
HubConfigurator.updateSpokeHalted(0x75c61FC40bB17f74008ae035996842Fa734228bC, 1, 0x9970c662ebfffE0A1c765071739D839979F9FB1F, false)
```

The arguments are the Core Hub, the OUSD asset id, the OUSD TokenizationSpoke and the new `halted` value.

### Execution

The payload needs the following state. The deployer's relinquish transactions and a first Security Council Safe transaction produce it.

| Requirement                                             | Set by                        |
| ------------------------------------------------------- | ----------------------------- |
| The Executor is the pending owner of the Risk Steward   | Deployer                      |
| The Executor holds roles 0 and 200 on the AccessManager | Deployer, relinquish          |
| The Executor holds `DEFAULT_ADMIN` on the ACL manager   | Security Council, first batch |

The first Security Council batch also sets the ACL manager on the PoolAddressesProvider, grants the Security Council `RISK_ADMIN` on it, and accepts the ownership of the TreasurySpoke, the SignatureGateway and the three position managers.

The Security Council Safe then submits one transaction to its Executor:

```
Executor.executeTransaction(payload, 0, "execute()", "", true)
```

The Safe operation is Call. `true` selects delegatecall, so the payload runs as the Executor. If any step of the payload reverts, the Executor reverts and nothing changes.

### Ownership and roles after execution

All AccessManager grants have no execution delay. The full list is in the [permissions book](https://github.com/aave-dao/aave-permissions-book/pull/215).

| Item                                                                                     | Holder                                   |
| ---------------------------------------------------------------------------------------- | ---------------------------------------- |
| AccessManager role 0, admin                                                              | Security Council, Executor               |
| Roles 100 and 300                                                                        | Nobody                                   |
| Role 101                                                                                 | HubConfigurator, Security Council        |
| Roles 102, 103 and 302                                                                   | Security Council                         |
| Role 200                                                                                 | Executor, Risk Steward                   |
| Role 301                                                                                 | SpokeConfigurator, Security Council      |
| Role 400                                                                                 | Executor, Security Council, Risk Steward |
| ProxyAdmins of the Hub, the Main Spoke, the OUSD TokenizationSpoke and the TreasurySpoke | Security Council                         |
| TreasurySpoke, SignatureGateway and the three position managers                          | Security Council                         |
| Risk Steward                                                                             | Executor                                 |
| ACL manager `DEFAULT_ADMIN`                                                              | Security Council, Executor               |
| ACL manager `RISK_ADMIN`                                                                 | Security Council, Risk Steward           |
| Deployer                                                                                 | Nothing                                  |

## References

- Implementation: [AaveV4Tempo_AaveV4TempoActivation_20261217](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261217_AaveV4Tempo_AaveV4TempoActivation/AaveV4Tempo_AaveV4TempoActivation_20261217.sol)
- Tests: [AaveV4Tempo_AaveV4TempoActivation_20261217](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261217_AaveV4Tempo_AaveV4TempoActivation/AaveV4Tempo_AaveV4TempoActivation_20261217.t.sol)
- [Discussion: ARFC Aave V4 deployment on Tempo](https://governance.aave.com/t/arfc-aave-v4-deployment-on-tempo/25857)
- [LlamaRisk: market parameters](https://governance.aave.com/t/arfc-aave-v4-deployment-on-tempo/25857/7)
- [Permissions book](https://github.com/aave-dao/aave-permissions-book/pull/215)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
