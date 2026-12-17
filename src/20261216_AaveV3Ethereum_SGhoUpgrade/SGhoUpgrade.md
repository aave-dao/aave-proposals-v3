---
title: "sGHO Upgrade"
author: "Aave Labs"
discussions: "https://governance.aave.com/t/arfc-launch-sgho-cross-chain/25217"
snapshot: "https://snapshot.org/#/aavedao.eth/proposal/0xb1d38e7e1ba56f867badf45154f949d3366c86f7043931482af944d2779168a6"
---

## Simple Summary

This proposal upgrades sGHO on Ethereum so that yield compounds every second and rate updates can be scheduled for a set time. It sets the target rate to 4.41% APR, about 4.51% APY with per-second compounding, and replaces the sGHO Steward with one that can also fund sGHO from the Collector.

## Motivation

sGHO yield currently compounds only when users interact with the vault, so the share price depends on how often that happens. After the upgrade, the yield index depends only on time and the target rate. Rate updates are scheduled for a timestamp, so sGHO vaults on other networks can follow the same index as Ethereum.

This is the first of the proposals described in the ARFC. A second proposal will deploy sGHO on Arbitrum once this one is executed.

## Specification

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

### Upgrade

1. Grant `YIELD_MANAGER_ROLE` on sGHO to the Level 1 Executor and set the current target rate again, which records the yield index in the same block. The storage patch reverts otherwise.
2. Upgrade sGHO to `sGhoInstanceStoragePatch` and call `initialize()`, which moves the vault to the new storage layout.
3. Upgrade sGHO to `sGhoInstance`.
4. Set the target rate to 4.41% APR (about 4.51% APY), effective at execution.
5. Revoke `YIELD_MANAGER_ROLE` from the Level 1 Executor.

The storage patch converts the supply cap from GHO base units to whole GHO. The cap stays at 400,000,000 GHO, but `supplyCap()` returns `400000000` instead of `400000000e18` after the upgrade.

### Permissions

| Contract    | Role                      | Change                                |
| ----------- | ------------------------- | ------------------------------------- |
| sGHO        | `YIELD_MANAGER_ROLE`      | Revoked from the current sGHO Steward |
| sGHO        | `YIELD_MANAGER_ROLE`      | Granted to the new sGHO Steward       |
| sGHO        | `RATE_CANCELLER_ROLE`     | Granted to the new sGHO Steward       |
| sGHO        | `RATE_CANCELLER_ROLE`     | Granted to the Protocol Guardian      |
| Collector   | `FUNDS_ADMIN_ROLE`        | Granted to the new sGHO Steward       |
| New Steward | `RATE_MANAGER_ROLE`       | Granted to the Risk Council           |
| New Steward | `SUPPLY_CAP_MANAGER_ROLE` | Granted to the Risk Council           |
| New Steward | `FUNDING_MANAGER_ROLE`    | Granted to the Risk Council           |

The Collector's GHO allowance to the AFC Safe ([0x22740deBa78d5a0c24C58C740e3715ec29de1bFa](https://etherscan.io/address/0x22740deBa78d5a0c24C58C740e3715ec29de1bFa)) is set to zero. The Risk Council funds sGHO through the new Steward instead.

### New sGHO Steward

The Level 1 Executor holds `DEFAULT_ADMIN_ROLE` on the new Steward. Through it, the Risk Council can:

- schedule a target rate at least 5 days ahead, or cancel a scheduled one;
- change the supply cap by at most 100%, once every 36 hours;
- send at most 100,000 GHO from the Collector to sGHO, once a day, from raw GHO, a GHO aToken or a GHO ERC-4626 vault. All three sources share the same limit.

## References

- Implementation: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261216_AaveV3Ethereum_SGhoUpgrade/AaveV3Ethereum_SGhoUpgrade_20261216.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261216_AaveV3Ethereum_SGhoUpgrade/AaveV3Ethereum_SGhoUpgrade_20261216.t.sol)
- [Snapshot](https://snapshot.org/#/aavedao.eth/proposal/0xb1d38e7e1ba56f867badf45154f949d3366c86f7043931482af944d2779168a6)
- [Discussion](https://governance.aave.com/t/arfc-launch-sgho-cross-chain/25217)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
