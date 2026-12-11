---
title: "Whitelist DeFi Saver as Flash Borrowers on Aave V3"
author: "Aave Labs"
discussions: "https://governance.aave.com/t/direct-to-aip-whitelist-defi-saver-as-flash-borrowers-on-aave-v3/26693"
---

## Simple Summary

This proposal seeks to register the DeFi Saver `FLAction` contracts as approved flash borrowers on seven Aave V3 instances, enabling them to access flash liquidity with zero flash loan fees. The previously approved DeFi Saver contracts would be removed from the approved flash borrowers on Ethereum, Arbitrum, and Optimism. This reduces costs for users managing Aave positions through DeFi Saver, and for users migrating positions from Aave V3 to Aave V4.

## Motivation

Aave Labs is introducing V3 to V4 migration through supported Aave interfaces and aims to remove flash loan fees for users during migration. The initial version of migration relies on the smart contracts developed and used by DeFi Saver, which currently incur the flash loan fee.

DeFi Saver is an application that allows users to manage and take leveraged positions on Aave, among other protocols. Its position management flows, such as migration and opening and adjusting leverage, rely on flash liquidity. When a flow requires a flash loan, the flash loan premium is embedded directly in execution, which increases the cost of opening and adjusting positions on Aave.

The Aave DAO has previously approved DeFi Saver as a flash borrower on Aave V3 Ethereum, Arbitrum, and Optimism ([ARFC](https://governance.aave.com/t/arfc-add-defi-saver-to-flashborrowers-on-aave-v3/12410)). This proposal covers the current DeFi Saver `FLAction` contracts across the Aave V3 instances listed below, and replaces the previously approved contracts on those three instances. Whitelisting them would allow DeFi Saver routes that rely on flash liquidity to execute without a flash loan fee, improving pricing for users of these flows on Aave V3, including migration of positions to Aave V4.

## Specification

The Aave DAO would authorize the registration of the DeFi Saver `FLAction` contracts as approved flash borrowers through the `ACLManager.addFlashBorrower` function on the applicable Aave V3 deployments, and the removal of the previously approved DeFi Saver contracts through the `ACLManager.removeFlashBorrower` function on Ethereum Core, Arbitrum, and Optimism.

Once registered, these contracts would be exempt from flash loan fees when using flash liquidity through the approved path.

**Aave V3 instances included in scope**

The payload would register the following contracts as approved flash borrowers on the following Aave V3 instances:

| Market        | `FLAction`                                                                                                                       |
| ------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| Ethereum Core | [0x9cA3983b3bD35609B78686BEDe00f70058f3aF0b](https://etherscan.io/address/0x9cA3983b3bD35609B78686BEDe00f70058f3aF0b)            |
| Arbitrum      | [0xC3841d482C85910082295C51D425b674Ff2FFC7A](https://arbiscan.io/address/0xC3841d482C85910082295C51D425b674Ff2FFC7A)             |
| Base          | [0x11f6eD2d31f531eeb82400b8215a13B6dF040D56](https://basescan.org/address/0x11f6eD2d31f531eeb82400b8215a13B6dF040D56)            |
| Optimism      | [0x14762eEE465a0A4649D5744106De68b59047cB40](https://optimistic.etherscan.io/address/0x14762eEE465a0A4649D5744106De68b59047cB40) |
| Linea         | [0x8C6eC1A4869e2B307Ee1667e1c18D5776b61CCe3](https://lineascan.build/address/0x8C6eC1A4869e2B307Ee1667e1c18D5776b61CCe3)         |
| Plasma        | [0x9d1D7A0dD5e82cCe9CC131eC0C807B0F543be70e](https://plasmascan.to/address/0x9d1D7A0dD5e82cCe9CC131eC0C807B0F543be70e)           |
| Avalanche     | [0x04b080B4484d0c3bB1E6E568c717F0fC932a81cf](https://snowtrace.io/address/0x04b080B4484d0c3bB1E6E568c717F0fC932a81cf)            |

**Previous DeFi Saver contracts to be removed**

The payload would remove the following contracts from the approved flash borrowers on the following Aave V3 instances:

| Market        | Previous DeFi Saver contract                                                                                                     |
| ------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| Ethereum Core | [0xd9D8e68717Ce24CCbf162868aaad7E38d81b05d1](https://etherscan.io/address/0xd9D8e68717Ce24CCbf162868aaad7E38d81b05d1)            |
| Ethereum Core | [0x72915D41982DfCAf30b871290618E59C45Edba7F](https://etherscan.io/address/0x72915D41982DfCAf30b871290618E59C45Edba7F)            |
| Arbitrum      | [0x219ac6dA971dE6d943cffD1BD62abde71525d382](https://arbiscan.io/address/0x219ac6dA971dE6d943cffD1BD62abde71525d382)             |
| Arbitrum      | [0x1561EAF39c98d45C55C7dC605E627672F4406819](https://arbiscan.io/address/0x1561EAF39c98d45C55C7dC605E627672F4406819)             |
| Optimism      | [0xfbcF23D2BeF8A2C491cfa4dD409D8dF12d431c85](https://optimistic.etherscan.io/address/0xfbcF23D2BeF8A2C491cfa4dD409D8dF12d431c85) |
| Optimism      | [0xE668197A175E7A2143222a028470c6ABBBD183F6](https://optimistic.etherscan.io/address/0xE668197A175E7A2143222a028470c6ABBBD183F6) |

**Payload actions**

For each Aave V3 instance listed in the `FLAction` table, the governance payload would execute `ACLManager.addFlashBorrower` for the address listed in its row. For each Aave V3 instance listed in the previous contracts table, it would execute `ACLManager.removeFlashBorrower` once for every address listed against it.

## Disclaimer

Aave Labs is presenting this proposal as a service provider to the Aave DAO, as part of its approved scope of work in support of DAO operations. Aave Labs has no direct financial relationship with DeFi Saver and has not received compensation in connection with this proposal.

## References

- Implementation: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Ethereum_WhitelistDeFiSaverFlashBorrowers_20261209.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Avalanche_WhitelistDeFiSaverFlashBorrowers_20261209.sol), [AaveV3Optimism](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Optimism_WhitelistDeFiSaverFlashBorrowers_20261209.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Arbitrum_WhitelistDeFiSaverFlashBorrowers_20261209.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Base_WhitelistDeFiSaverFlashBorrowers_20261209.sol), [AaveV3Linea](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Linea_WhitelistDeFiSaverFlashBorrowers_20261209.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Plasma_WhitelistDeFiSaverFlashBorrowers_20261209.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Ethereum_WhitelistDeFiSaverFlashBorrowers_20261209.t.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Avalanche_WhitelistDeFiSaverFlashBorrowers_20261209.t.sol), [AaveV3Optimism](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Optimism_WhitelistDeFiSaverFlashBorrowers_20261209.t.sol), [AaveV3Arbitrum](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Arbitrum_WhitelistDeFiSaverFlashBorrowers_20261209.t.sol), [AaveV3Base](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Base_WhitelistDeFiSaverFlashBorrowers_20261209.t.sol), [AaveV3Linea](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Linea_WhitelistDeFiSaverFlashBorrowers_20261209.t.sol), [AaveV3Plasma](https://github.com/aave-dao/aave-proposals-v3/blob/85d43cb6098cedf2f1bbb9ba6f620b7c2ecd19d5/src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Plasma_WhitelistDeFiSaverFlashBorrowers_20261209.t.sol)
- Snapshot: Direct-to-AIP
- [Discussion](https://governance.aave.com/t/direct-to-aip-whitelist-defi-saver-as-flash-borrowers-on-aave-v3/26693)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
