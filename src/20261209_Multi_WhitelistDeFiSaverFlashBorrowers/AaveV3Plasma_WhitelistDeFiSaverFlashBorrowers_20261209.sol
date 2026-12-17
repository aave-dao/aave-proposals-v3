// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Plasma} from 'aave-address-book/AaveV3Plasma.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title Whitelist DeFi Saver as Flash Borrowers on Aave V3
 * @author Aave Labs
 * - Snapshot: direct-to-aip
 * - Discussion: https://governance.aave.com/t/direct-to-aip-whitelist-defi-saver-as-flash-borrowers-on-aave-v3/26693
 */
contract AaveV3Plasma_WhitelistDeFiSaverFlashBorrowers_20261209 is IProposalGenericExecutor {
  // https://plasmascan.to/address/0x9d1D7A0dD5e82cCe9CC131eC0C807B0F543be70e
  address public constant FL_ACTION = 0x9d1D7A0dD5e82cCe9CC131eC0C807B0F543be70e;

  function execute() external {
    AaveV3Plasma.ACL_MANAGER.addFlashBorrower(FL_ACTION);
  }
}
