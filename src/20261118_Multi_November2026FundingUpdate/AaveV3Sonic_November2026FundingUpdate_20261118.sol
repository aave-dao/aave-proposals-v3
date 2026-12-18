// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Sonic, AaveV3SonicAssets} from 'aave-address-book/AaveV3Sonic.sol';
import {MiscSonic} from 'aave-address-book/MiscSonic.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Sonic_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  uint256 public constant AFC_USDC_ALLOWANCE = 113_000e6;
  uint256 public constant AFC_WS_ALLOWANCE = 1_455_000 ether;
  uint256 public constant AFC_STS_ALLOWANCE = 56_550 ether;
  uint256 public constant AFC_WETH_ALLOWANCE = 3 ether;

  function execute() external {
    _approveAfc(AaveV3SonicAssets.USDC_UNDERLYING, AFC_USDC_ALLOWANCE);
    _approveAfc(AaveV3SonicAssets.wS_UNDERLYING, AFC_WS_ALLOWANCE);
    _approveAfc(AaveV3SonicAssets.stS_UNDERLYING, AFC_STS_ALLOWANCE);
    _approveAfc(AaveV3SonicAssets.WETH_UNDERLYING, AFC_WETH_ALLOWANCE);
  }

  function _approveAfc(address token, uint256 amount) internal {
    AaveV3Sonic.COLLECTOR.approve(IERC20(token), MiscSonic.AFC_SAFE, amount);
  }
}
