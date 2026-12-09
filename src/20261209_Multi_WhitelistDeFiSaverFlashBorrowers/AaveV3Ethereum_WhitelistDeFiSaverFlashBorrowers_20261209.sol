// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Ethereum} from 'aave-address-book/AaveV3Ethereum.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title Whitelist DeFi Saver as Flash Borrowers on Aave V3
 * @author Aave Labs
 * - Snapshot: direct-to-aip
 * - Discussion: https://governance.aave.com/t/direct-to-aip-whitelist-defi-saver-as-flash-borrowers-on-aave-v3/26693
 */
contract AaveV3Ethereum_WhitelistDeFiSaverFlashBorrowers_20261209 is IProposalGenericExecutor {
  // https://etherscan.io/address/0x9cA3983b3bD35609B78686BEDe00f70058f3aF0b
  address public constant FL_ACTION = 0x9cA3983b3bD35609B78686BEDe00f70058f3aF0b;

  // https://etherscan.io/address/0xd9D8e68717Ce24CCbf162868aaad7E38d81b05d1
  address public constant DEPRECATED_FL_AAVE_V3 = 0xd9D8e68717Ce24CCbf162868aaad7E38d81b05d1;

  // https://etherscan.io/address/0x72915D41982DfCAf30b871290618E59C45Edba7F
  address public constant DEPRECATED_FL_ACTION = 0x72915D41982DfCAf30b871290618E59C45Edba7F;

  function execute() external {
    AaveV3Ethereum.ACL_MANAGER.addFlashBorrower(FL_ACTION);
    AaveV3Ethereum.ACL_MANAGER.removeFlashBorrower(DEPRECATED_FL_AAVE_V3);
    AaveV3Ethereum.ACL_MANAGER.removeFlashBorrower(DEPRECATED_FL_ACTION);
  }
}
