// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3XLayer} from 'aave-address-book/AaveV3XLayer.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title Add X Layer Loop Tool & Margin Trading to FlashBorrowers on Aave V3
 * @author @TokenLogic
 * - Snapshot: direct-to-aip
 * - Discussion: https://governance.aave.com/t/direct-to-aip-add-additional-x-layer-contract-to-flashborrowers/26801
 */
contract AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers_20261217 is
  IProposalGenericExecutor
{
  // https://www.oklink.com/xlayer/address/0xacEdfD0EBF69ee0cC1885C0C56E92b073008A0f9
  address public constant MARGIN_TRADING = 0xacEdfD0EBF69ee0cC1885C0C56E92b073008A0f9;
  // https://www.oklink.com/xlayer/address/0x4C13a3E465e26439e972CC284f5CB7d24a0119b7
  address public constant LOOP_TOOL = 0x4C13a3E465e26439e972CC284f5CB7d24a0119b7;

  function execute() external {
    AaveV3XLayer.ACL_MANAGER.addFlashBorrower(MARGIN_TRADING);
    AaveV3XLayer.ACL_MANAGER.addFlashBorrower(LOOP_TOOL);
  }
}
