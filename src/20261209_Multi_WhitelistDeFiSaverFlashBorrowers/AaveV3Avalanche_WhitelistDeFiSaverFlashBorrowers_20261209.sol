// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Avalanche} from 'aave-address-book/AaveV3Avalanche.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title Whitelist DeFi Saver as Flash Borrowers on Aave V3
 * @author Aave Labs
 * - Snapshot: direct-to-aip
 * - Discussion: https://governance.aave.com/t/direct-to-aip-whitelist-defi-saver-as-flash-borrowers-on-aave-v3/26693
 */
contract AaveV3Avalanche_WhitelistDeFiSaverFlashBorrowers_20261209 is IProposalGenericExecutor {
  // https://snowtrace.io/address/0x04b080B4484d0c3bB1E6E568c717F0fC932a81cf
  address public constant FL_ACTION = 0x04b080B4484d0c3bB1E6E568c717F0fC932a81cf;

  function execute() external {
    AaveV3Avalanche.ACL_MANAGER.addFlashBorrower(FL_ACTION);
  }
}
