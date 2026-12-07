// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Mantle, AaveV3MantleAssets} from 'aave-address-book/AaveV3Mantle.sol';
import {MiscMantle} from 'aave-address-book/MiscMantle.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Mantle_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  uint256 public constant AFC_USDT0_ALLOWANCE = 580_000e6;
  uint256 public constant AFC_WETH_ALLOWANCE = 58.5 ether;
  uint256 public constant AFC_USDE_ALLOWANCE = 23_200 ether;
  uint256 public constant AFC_USDC_ALLOWANCE = 29_000e6;

  function execute() external {
    _approveAfc(AaveV3MantleAssets.USDT0_A_TOKEN, AFC_USDT0_ALLOWANCE);
    _approveAfc(AaveV3MantleAssets.WETH_A_TOKEN, AFC_WETH_ALLOWANCE);
    _approveAfc(AaveV3MantleAssets.USDe_A_TOKEN, AFC_USDE_ALLOWANCE);
    _approveAfc(AaveV3MantleAssets.USDC_A_TOKEN, AFC_USDC_ALLOWANCE);
  }

  function _approveAfc(address token, uint256 amount) internal {
    AaveV3Mantle.COLLECTOR.approve(IERC20(token), MiscMantle.AFC_SAFE, amount);
  }
}
