---
title: "Maintenance: a.DI/Governance. Enable support for Tempo"
author: "Aave Labs"
discussions: "TODO"
---

## Simple Summary

Proposal to enable the Ethereum to Tempo path on a.DI (Aave Delivery Infrastructure), registering three new Ethereum adapters for CCIP, Hyperlane, and Wormhole Executor, so that Aave Governance can deliver and execute payloads on Tempo.

## Motivation

To pass messages from Ethereum to Tempo through a.DI, the Ethereum CrossChainController needs bridge adapters enabled towards their Tempo counterparts. The a.DI and governance contracts on Tempo are already deployed and configured to accept messages only from the Ethereum CrossChainController, requiring 2 of 3 confirmations before acting. Enabling the path on Ethereum requires a governance vote.

## Specification

The proposal payload performs two actions on the Ethereum [CrossChainController](https://etherscan.io/address/0xEd42a7D8559a463722Ca4beD50E0Cc05a386b0e1):

- Calls `enableBridgeAdapters()` to register the three Ethereum adapters below, each pointing to its Tempo counterpart for chain ID 4217.
- Calls `updateOptimalBandwidthByChain()` to set the optimal bandwidth for Tempo to 2, so each message is sent through 2 of the 3 bridges, matching the 2 confirmations required on Tempo.

The following are the configured adapters for the Ethereum to Tempo path:

| Adapter           | Ethereum                                                                                                              | Tempo                                                                                                                      |
| ----------------- | --------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| CCIP              | [0x4aCcbe478fF4C99503B4D267a1f204113F44AE44](https://etherscan.io/address/0x4aCcbe478fF4C99503B4D267a1f204113F44AE44) | [0x738614faB4Ec86ADB69AFEedACCcF6Ae8808F219](https://explore.tempo.xyz/address/0x738614faB4Ec86ADB69AFEedACCcF6Ae8808F219) |
| Hyperlane         | [0x1fc487d8a0342Eec64CCA197F11582A39B253B5a](https://etherscan.io/address/0x1fc487d8a0342Eec64CCA197F11582A39B253B5a) | [0xF9e4aF1f72C20239362E6cD7c7613573078AFFde](https://explore.tempo.xyz/address/0xF9e4aF1f72C20239362E6cD7c7613573078AFFde) |
| Wormhole Executor | [0x65237F21F4A416aae011Dd21e47b8d0dCC454a24](https://etherscan.io/address/0x65237F21F4A416aae011Dd21e47b8d0dCC454a24) | [0x19Dee5cf4F38D8e7e6D8dE5d551445846320671A](https://explore.tempo.xyz/address/0x19Dee5cf4F38D8e7e6D8dE5d551445846320671A) |

The a.DI deployments on Tempo are as follows:

| Contract             | Address                                                                                                                    |
| -------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| CrossChainController | [0x913020De1C53903d53f29eeD57468448C8CD9442](https://explore.tempo.xyz/address/0x913020De1C53903d53f29eeD57468448C8CD9442) |
| Granular Guardian    | [0xa0A8c560982F1CefA05EDe49e85CB69CDbe785B2](https://explore.tempo.xyz/address/0xa0A8c560982F1CefA05EDe49e85CB69CDbe785B2) |
| Executor             | [0x502fDdcC5586cf94BD0D313798f2006984D53DAF](https://explore.tempo.xyz/address/0x502fDdcC5586cf94BD0D313798f2006984D53DAF) |
| PayloadsController   | [0x63B16946b47B0B76d0819CaF05CDA3824ad4D98f](https://explore.tempo.xyz/address/0x63B16946b47B0B76d0819CaF05CDA3824ad4D98f) |

The Tempo CrossChainController is owned by the Executor and uses the Chainlink emergency oracle on Tempo. Tempo only receives governance messages and does not send to other chains.

## References

- Adapter Implementation:
  - [CCIPAdapter](https://github.com/aave-dao/aave-delivery-infrastructure/blob/0c01b5593a4240efc0fa9dc1b1eaa2bcf2cf67b6/src/contracts/adapters/ccip/CCIPAdapter.sol)
  - [HyperLaneAdapter](https://github.com/aave-dao/aave-delivery-infrastructure/blob/0c01b5593a4240efc0fa9dc1b1eaa2bcf2cf67b6/src/contracts/adapters/hyperLane/HyperLaneAdapter.sol)
  - [WormholeExecutorAdapter](https://github.com/aave-dao/aave-delivery-infrastructure/blob/0c01b5593a4240efc0fa9dc1b1eaa2bcf2cf67b6/src/contracts/adapters/wormhole/WormholeExecutorAdapter.sol)
- Payload Implementation: [Payload](https://github.com/aave-dao/adi-deploy/blob/bb454fda68428b834852b68c5c316acf06c1e91e/src/adapter_payloads/Ethereum_Tempo_Path_Payload.sol)
- Payload Tests: [tests](https://github.com/aave-dao/adi-deploy/blob/bb454fda68428b834852b68c5c316acf06c1e91e/tests/payloads/ethereum/AddTempoPathTest.t.sol)
- Diffs: [a.DI diffs](https://github.com/aave-dao/adi-deploy/blob/bb454fda68428b834852b68c5c316acf06c1e91e/diffs/adi_add_tempo_path_to_adiethereum_before_adi_add_tempo_path_to_adiethereum_after.md)
- [Discussion](TODO)

## Disclaimer

Aave Labs is sharing this update as a service provider to the Aave DAO, as part of its approved scope of work in support of DAO operations.

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
