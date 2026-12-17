// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Base} from 'aave-address-book/AaveV3Base.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title Whitelist DeFi Saver as Flash Borrowers on Aave V3
 * @author Aave Labs
 * - Snapshot: direct-to-aip
 * - Discussion: https://governance.aave.com/t/direct-to-aip-whitelist-defi-saver-as-flash-borrowers-on-aave-v3/26693
 */
contract AaveV3Base_WhitelistDeFiSaverFlashBorrowers_20261209 is IProposalGenericExecutor {
  // https://basescan.org/address/0x11f6eD2d31f531eeb82400b8215a13B6dF040D56
  address public constant FL_ACTION = 0x11f6eD2d31f531eeb82400b8215a13B6dF040D56;

  function execute() external {
    AaveV3Base.ACL_MANAGER.addFlashBorrower(FL_ACTION);
  }
}
