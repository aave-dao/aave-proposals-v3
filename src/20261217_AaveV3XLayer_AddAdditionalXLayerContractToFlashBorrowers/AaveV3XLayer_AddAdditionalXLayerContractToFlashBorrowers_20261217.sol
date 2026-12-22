// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3XLayer} from 'aave-address-book/AaveV3XLayer.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title Add X Layer Margin Trading to FlashBorrowers on Aave V3
 * @author @TokenLogic
 * - Snapshot: direct-to-aip
 * - Discussion: https://governance.aave.com/t/direct-to-aip-add-additional-x-layer-contract-to-flashborrowers/26801
 */
contract AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers_20261217 is
  IProposalGenericExecutor
{
  // https://www.oklink.com/xlayer/address/0xacEdfD0EBF69ee0cC1885C0C56E92b073008A0f9
  address public constant MARGIN_TRADING = 0xacEdfD0EBF69ee0cC1885C0C56E92b073008A0f9;

  function execute() external {
    AaveV3XLayer.ACL_MANAGER.addFlashBorrower(MARGIN_TRADING);
  }
}
