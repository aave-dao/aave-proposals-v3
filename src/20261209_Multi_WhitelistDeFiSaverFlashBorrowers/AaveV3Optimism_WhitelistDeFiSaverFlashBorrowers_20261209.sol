// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Optimism} from 'aave-address-book/AaveV3Optimism.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title Whitelist DeFi Saver as Flash Borrowers on Aave V3
 * @author Aave Labs
 * - Snapshot: direct-to-aip
 * - Discussion: https://governance.aave.com/t/direct-to-aip-whitelist-defi-saver-as-flash-borrowers-on-aave-v3/26693
 */
contract AaveV3Optimism_WhitelistDeFiSaverFlashBorrowers_20261209 is IProposalGenericExecutor {
  // https://optimistic.etherscan.io/address/0x14762eEE465a0A4649D5744106De68b59047cB40
  address public constant FL_ACTION = 0x14762eEE465a0A4649D5744106De68b59047cB40;

  // https://optimistic.etherscan.io/address/0xfbcF23D2BeF8A2C491cfa4dD409D8dF12d431c85
  address public constant DEPRECATED_FL_AAVE_V3 = 0xfbcF23D2BeF8A2C491cfa4dD409D8dF12d431c85;

  // https://optimistic.etherscan.io/address/0xE668197A175E7A2143222a028470c6ABBBD183F6
  address public constant DEPRECATED_FL_ACTION = 0xE668197A175E7A2143222a028470c6ABBBD183F6;

  function execute() external {
    AaveV3Optimism.ACL_MANAGER.addFlashBorrower(FL_ACTION);
    AaveV3Optimism.ACL_MANAGER.removeFlashBorrower(DEPRECATED_FL_AAVE_V3);
    AaveV3Optimism.ACL_MANAGER.removeFlashBorrower(DEPRECATED_FL_ACTION);
  }
}
