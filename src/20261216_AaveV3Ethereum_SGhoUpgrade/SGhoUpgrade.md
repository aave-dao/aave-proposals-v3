---
title: "Launch sGHO Cross-Chain: Ethereum sGHO Upgrade"
author: "Aave Labs"
discussions: "https://governance.aave.com/t/arfc-launch-sgho-cross-chain/25217/7"
snapshot: "https://snapshot.org/#/aavedao.eth/proposal/0xb1d38e7e1ba56f867badf45154f949d3366c86f7043931482af944d2779168a6"
---

## Simple Summary

This proposal upgrades sGHO on Ethereum to align the existing deployment with the architecture of the [sGHO cross-chain strategy](https://governance.aave.com/t/arfc-launch-sgho-cross-chain/25217/6). This is required to expand sGHO across networks, and unblocks Arbitrum as the first remote network.

The upgrade changes how the contract accrues yield and handles admin functions, and leaves the ERC-4626 and ERC-20 interfaces untouched, so integrators remain unaffected. The vault keeps operating as usual, and sGHO holders need to take no action, since balances, the APY, deposits, and withdrawals stay the same and no migration is required. More details are in the [Changelog](#changelog) section.

## Motivation

The existing sGHO deployment on Ethereum is not compatible with the architecture outlined in the sGHO cross-chain strategy, and therefore needs an upgrade. This proposal implements it as a preliminary step for the cross-chain expansion of sGHO to Arbitrum.

## Specification

The sGHO cross-chain ARFC deploys a native sGHO vault on each network. For 1 sGHO to be worth the same amount of GHO everywhere, every vault must accrue yield from the same index, and rate changes must take effect at the same timestamp on every network.

The current Ethereum instance does not meet these requirements. Its yield index is updated only when users interact with the vault, so accrual depends on activity, and a rate change takes effect when the configuration action (usually made through an AIP) executes. Since both depend on when transactions happen on Ethereum, the yield index and rate changes cannot be kept in sync with vaults on other networks. An upgrade is therefore required before sGHO can be deployed on other networks.

After the upgrade, the index compounds every second based only on time and the target rate, not on user activity, and rate changes take effect at a scheduled timestamp. Every vault can then compute the same index at the same moment, keeping the sGHO price in sync across networks. A follow-up proposal will then deploy sGHO on Arbitrum, starting from Ethereum's live yield index.

| Contract                   | Address                                                                                                               |
| -------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| sGHO                       | [0xE1753F2e00940cC31213dd92013cF019DFE4ca1d](https://etherscan.io/address/0xE1753F2e00940cC31213dd92013cF019DFE4ca1d) |
| sGHO ProxyAdmin            | [0xc15700631020Eba02317964550365B95a9a28aDb](https://etherscan.io/address/0xc15700631020Eba02317964550365B95a9a28aDb) |
| `sGhoInstanceStoragePatch` | [0xfD710510526D3C428f40C8A05C98F755601E0C15](https://etherscan.io/address/0xfD710510526D3C428f40C8A05C98F755601E0C15) |
| `sGhoInstance`             | [0xA69112F6F7eBaF8B898f69e9D78123acaa13863b](https://etherscan.io/address/0xA69112F6F7eBaF8B898f69e9D78123acaa13863b) |
| New `sGhoSteward`          | [0x3F3af17Ca524c80dc54bd8Fd8EF8184C90F41AE6](https://etherscan.io/address/0x3F3af17Ca524c80dc54bd8Fd8EF8184C90F41AE6) |
| Current `sGhoSteward`      | [0x60Bf2DF49F17529Cf956D57848ebEB8a0d0a2757](https://etherscan.io/address/0x60Bf2DF49F17529Cf956D57848ebEB8a0d0a2757) |
| Risk Council               | [0x8513e6F37dBc52De87b166980Fa3F50639694B60](https://etherscan.io/address/0x8513e6F37dBc52De87b166980Fa3F50639694B60) |
| Protocol Guardian          | [0x2CFe3ec4d5a6811f4B8067F0DE7e47DfA938Aa30](https://etherscan.io/address/0x2CFe3ec4d5a6811f4B8067F0DE7e47DfA938Aa30) |

### sGHO Upgrade

The upgrade applies a two-step process to adjust the existing storage layout of the contract to the new one. The following steps are executed in order:

1. Grant `YIELD_MANAGER_ROLE` of sGHO to the Aave DAO (Level 1 Executor) and refresh the target rate to record the yield index in the same block. This step is in preparation for the storage layout fix made by the first upgrade.
2. Upgrade sGHO to `sGhoInstanceStoragePatch` and call `initialize()` to migrate the vault to the new storage layout.
3. Upgrade sGHO to `sGhoInstance`, the final implementation of the contract.
4. Set the target rate to 4.41% APR (441 bps), effective at execution. Compounded every second, this gives a 4.5% APY, the same as today.

The Aave DAO (Level 1 Executor) keeps `YIELD_MANAGER_ROLE` on sGHO after the upgrade.

### sGHO Steward

The `sGhoSteward` is replaced: the current one is retired and its permissions on sGHO are revoked, and a new one is deployed and configured.

Besides managing the target rate and supply cap, the new Steward adds a function to top up sGHO by pulling funds from the Collector. Collector permissions are updated accordingly: the GHO allowance to the Aave Finance Committee (AFC) Safe is removed, and the Steward is granted the `FUNDS_ADMIN_ROLE` role on the Collector.

The capabilities of the `sGhoSteward`, exercised by the Risk Council, are the following:

- schedule a target rate at least 5 days ahead, or cancel a scheduled one;
- change the supply cap by at most 100%, at most once every 36 hours;
- transfer at most 100,000 GHO per day from the Collector to sGHO, sourced from GHO, the GHO aToken or a GHO ERC-4626 vault, under one shared daily limit.

The Aave DAO (Level 1 Executor) remains the main admin (`DEFAULT_ADMIN_ROLE`) of the `sGhoSteward`. As a security measure, the Protocol Guardian is granted `RATE_CANCELLER_ROLE` on sGHO, which lets it cancel a scheduled rate before it takes effect but not set one.

### Permissions

| Contract    | Role                      | Change                                |
| ----------- | ------------------------- | ------------------------------------- |
| sGHO        | `YIELD_MANAGER_ROLE`      | Revoked from the current sGHO Steward |
| sGHO        | `YIELD_MANAGER_ROLE`      | Granted to the new sGHO Steward       |
| sGHO        | `YIELD_MANAGER_ROLE`      | Granted to the Level 1 Executor       |
| sGHO        | `RATE_CANCELLER_ROLE`     | Granted to the new sGHO Steward       |
| sGHO        | `RATE_CANCELLER_ROLE`     | Granted to the Protocol Guardian      |
| Collector   | `FUNDS_ADMIN_ROLE`        | Granted to the new sGHO Steward       |
| New Steward | `RATE_MANAGER_ROLE`       | Granted to the Risk Council           |
| New Steward | `SUPPLY_CAP_MANAGER_ROLE` | Granted to the Risk Council           |
| New Steward | `FUNDING_MANAGER_ROLE`    | Granted to the Risk Council           |

The Collector's GHO allowance to the Aave Finance Committee (AFC) Safe ([0x22740deBa78d5a0c24C58C740e3715ec29de1bFa](https://etherscan.io/address/0x22740deBa78d5a0c24C58C740e3715ec29de1bFa)) is set to zero. The Risk Council funds sGHO through the new Steward instead.

### Changelog

The following changes are introduced to update the yield accrual mechanism and the admin functions:

- **Yield accrual:** yield compounds every second based on time and the target rate. Before, it accrued linearly and compounded only at user interactions. The effective APY is therefore above the target rate.
- **Yield index:** the getters `yieldIndex()` and `lastUpdate()` now change only when a rate change takes effect, so they can be months old. Use `convertToAssets()` or `previewRedeem()` for the share price.
- **Rate updates:** target rate changes are scheduled for a set timestamp, at least 5 days ahead, and can be cancelled before they take effect. `setTargetRate(newRate)` is replaced by `setTargetRate(newRate, effectiveAt)`, and `ratePerSecond()` is removed.
- **Supply cap units:** the getter `supplyCap()` returns whole GHO instead of GHO base units. The setter `setSupplyCap(uint256)` also takes whole GHO units. For example, the cap stays at 400,000,000 GHO, and the getter returns `400000000` instead of `400000000e18`.
- **Events:** the events `TargetRateUpdated` and `ExchangeRateUpdated` are removed. `YieldUpdated` reports the yield index and rate from the time a rate change takes effect, and is emitted by the first rate update, deposit or withdrawal after that time. `TargetRateScheduled` and `PendingTargetRateCancelled` track scheduled changes.
- **Zero shares:** `deposit`, `mint`, `withdraw` and `redeem` revert with `InvalidShares()` when they would move zero shares, instead of succeeding without effect. `maxDeposit` returns 0 when the remaining cap is too small to mint one share.
- **Storage layout:** the storage is repacked, so tools reading raw storage slots must be updated.

## References

- Implementation: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261216_AaveV3Ethereum_SGhoUpgrade/AaveV3Ethereum_SGhoUpgrade_20261216.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261216_AaveV3Ethereum_SGhoUpgrade/AaveV3Ethereum_SGhoUpgrade_20261216.t.sol)
- [Snapshot](https://snapshot.org/#/aavedao.eth/proposal/0xb1d38e7e1ba56f867badf45154f949d3366c86f7043931482af944d2779168a6)
- [Discussion](https://governance.aave.com/t/arfc-launch-sgho-cross-chain/25217/7)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
