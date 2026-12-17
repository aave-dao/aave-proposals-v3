// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Linea} from 'aave-address-book/AaveV3Linea.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title Whitelist DeFi Saver as Flash Borrowers on Aave V3
 * @author Aave Labs
 * - Snapshot: direct-to-aip
 * - Discussion: https://governance.aave.com/t/direct-to-aip-whitelist-defi-saver-as-flash-borrowers-on-aave-v3/26693
 */
contract AaveV3Linea_WhitelistDeFiSaverFlashBorrowers_20261209 is IProposalGenericExecutor {
  // https://lineascan.build/address/0x8C6eC1A4869e2B307Ee1667e1c18D5776b61CCe3
  address public constant FL_ACTION = 0x8C6eC1A4869e2B307Ee1667e1c18D5776b61CCe3;

  function execute() external {
    AaveV3Linea.ACL_MANAGER.addFlashBorrower(FL_ACTION);
  }
}
