// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Scroll, AaveV3ScrollAssets} from 'aave-address-book/AaveV3Scroll.sol';
import {MiscScroll} from 'aave-address-book/MiscScroll.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Scroll_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  uint256 public constant AFC_USDC_ALLOWANCE = 14_500e6;
  uint256 public constant AFC_WETH_ALLOWANCE = 2 ether;
  uint256 public constant AFC_WEETH_ALLOWANCE = 84 ether;
  uint256 public constant AFC_WSTETH_ALLOWANCE = 13 ether;

  function execute() external {
    _approveAfc(AaveV3ScrollAssets.USDC_UNDERLYING, AFC_USDC_ALLOWANCE);
    _approveAfc(AaveV3ScrollAssets.WETH_UNDERLYING, AFC_WETH_ALLOWANCE);
    _approveAfc(AaveV3ScrollAssets.weETH_UNDERLYING, AFC_WEETH_ALLOWANCE);
    _approveAfc(AaveV3ScrollAssets.wstETH_UNDERLYING, AFC_WSTETH_ALLOWANCE);
  }

  function _approveAfc(address token, uint256 amount) internal {
    AaveV3Scroll.COLLECTOR.approve(IERC20(token), MiscScroll.AFC_SAFE, amount);
  }
}
