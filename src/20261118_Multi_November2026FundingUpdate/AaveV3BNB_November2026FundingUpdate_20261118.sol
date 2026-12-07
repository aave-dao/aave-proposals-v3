// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3BNB, AaveV3BNBAssets} from 'aave-address-book/AaveV3BNB.sol';
import {MiscBNB} from 'aave-address-book/MiscBNB.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3BNB_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  uint256 public constant AFC_ETH_ALLOWANCE = 36 ether;
  uint256 public constant AFC_USDC_ALLOWANCE = 63_715 ether;
  uint256 public constant AFC_USDT_ALLOWANCE = 233_800 ether;
  uint256 public constant AFC_BTCB_ALLOWANCE = 2.5 ether;

  function execute() external {
    _approveAfc(AaveV3BNBAssets.ETH_UNDERLYING, AFC_ETH_ALLOWANCE);
    _approveAfc(AaveV3BNBAssets.USDC_UNDERLYING, AFC_USDC_ALLOWANCE);
    _approveAfc(AaveV3BNBAssets.USDT_UNDERLYING, AFC_USDT_ALLOWANCE);
    _approveAfc(AaveV3BNBAssets.BTCB_UNDERLYING, AFC_BTCB_ALLOWANCE);
  }

  function _approveAfc(address token, uint256 amount) internal {
    AaveV3BNB.COLLECTOR.approve(IERC20(token), MiscBNB.AFC_SAFE, amount);
  }
}
