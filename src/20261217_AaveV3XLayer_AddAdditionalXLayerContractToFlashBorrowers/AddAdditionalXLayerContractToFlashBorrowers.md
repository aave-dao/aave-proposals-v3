---
title: "Add X Layer Loop Tool & Margin Trading to FlashBorrowers on Aave V3"
author: "@TokenLogic"
discussions: "https://governance.aave.com/t/direct-to-aip-add-additional-x-layer-contract-to-flashborrowers/26801"
---

## Simple Summary

This AIP adds two additional X Layer contracts supporting the Loop Tool and Margin Trading products to the FlashBorrowers whitelist on Aave V3 X Layer.

## Motivation

Following the successful implementation of [\[Direct-to-AIP\] Add X Layer Loop Tool & Margin Trading to FlashBorrowers](https://governance.aave.com/t/direct-to-aip-add-x-layer-loop-tool-margin-trading-to-flashborrowers/25551), the X Layer team has requested the whitelisting of two additional contracts supporting its existing products.

The two contracts serve distinct purposes:

- **Margin Trading Product** – Supports retail margin trading activity through OKX Wallet, enabling users to access leveraged trading positions using Aave liquidity.
- **Loop Tool** – Supports leveraged looping strategies by enabling users to efficiently supply, borrow and re-supply assets on Aave V3 X Layer.

This proposal extends the existing flashloan fee exemption to both additional contracts, maintaining the same objective of reducing execution costs for users and encouraging greater borrowing activity on Aave V3 X Layer.

Consistent with the original proposal, the additional contracts will not be used by OKX's or X Layer's own liquidation bots, ensuring that no unfair competitive advantage is introduced over independent liquidators.

The flashloan fee exemption is limited to the two specified contracts, with no changes to existing reserve or risk parameters.

## Specification

Whitelist the following contracts as FlashBorrowers on Aave V3 X Layer:

| Network | Contract               | Address                                                                                                                        |
| ------- | ---------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| X Layer | Margin Trading Product | [0xacEdfD0EBF69ee0cC1885C0C56E92b073008A0f9](https://www.oklink.com/xlayer/address/0xacEdfD0EBF69ee0cC1885C0C56E92b073008A0f9) |
| X Layer | Loop Tool              | [0x4C13a3E465e26439e972CC284f5CB7d24a0119b7](https://www.oklink.com/xlayer/address/0x4C13a3E465e26439e972CC284f5CB7d24a0119b7) |

The AIP will execute `addFlashBorrower()` for each address via the `ACL_MANAGER` contract of Aave V3 X Layer to grant both specified contracts a flashloan fee exemption.

## Disclaimer

TokenLogic is an active service provider to the Aave DAO, the beneficiary of stream 100086. The scope of this engagement is available via this forum [proposal](https://governance.aave.com/t/arfc-tokenlogic-phase-ii-extension/24846).

TokenLogic supports and maintains an independent [delegate voting platform](https://governance.aave.com/t/tokenlogic-delegate-platform/12516) within the Aave community.

## References

- Implementation: [AaveV3XLayer](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261217_AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers/AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers_20261217.sol)
- Tests: [AaveV3XLayer](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261217_AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers/AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers_20261217.t.sol)
- Snapshot: Direct-to-AIP
- [Discussion](https://governance.aave.com/t/direct-to-aip-add-additional-x-layer-contract-to-flashborrowers/26801)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
