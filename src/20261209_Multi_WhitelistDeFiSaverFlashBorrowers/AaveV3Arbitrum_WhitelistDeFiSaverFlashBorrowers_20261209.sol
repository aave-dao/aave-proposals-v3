// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Arbitrum} from 'aave-address-book/AaveV3Arbitrum.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title Whitelist DeFi Saver as Flash Borrowers on Aave V3
 * @author Aave Labs
 * - Snapshot: direct-to-aip
 * - Discussion: https://governance.aave.com/t/direct-to-aip-whitelist-defi-saver-as-flash-borrowers-on-aave-v3/26693
 */
contract AaveV3Arbitrum_WhitelistDeFiSaverFlashBorrowers_20261209 is IProposalGenericExecutor {
  // https://arbiscan.io/address/0xC3841d482C85910082295C51D425b674Ff2FFC7A
  address public constant FL_ACTION = 0xC3841d482C85910082295C51D425b674Ff2FFC7A;

  // https://arbiscan.io/address/0x219ac6dA971dE6d943cffD1BD62abde71525d382
  address public constant DEPRECATED_FL_AAVE_V3 = 0x219ac6dA971dE6d943cffD1BD62abde71525d382;

  // https://arbiscan.io/address/0x1561EAF39c98d45C55C7dC605E627672F4406819
  address public constant DEPRECATED_FL_ACTION = 0x1561EAF39c98d45C55C7dC605E627672F4406819;

  function execute() external {
    AaveV3Arbitrum.ACL_MANAGER.addFlashBorrower(FL_ACTION);
    AaveV3Arbitrum.ACL_MANAGER.removeFlashBorrower(DEPRECATED_FL_AAVE_V3);
    AaveV3Arbitrum.ACL_MANAGER.removeFlashBorrower(DEPRECATED_FL_ACTION);
  }
}
