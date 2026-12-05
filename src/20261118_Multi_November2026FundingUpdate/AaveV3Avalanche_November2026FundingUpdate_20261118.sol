// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Avalanche, AaveV3AvalancheAssets} from 'aave-address-book/AaveV3Avalanche.sol';
import {AaveV2AvalancheAssets} from 'aave-address-book/AaveV2Avalanche.sol';
import {MiscAvalanche} from 'aave-address-book/MiscAvalanche.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Avalanche_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  uint256 public constant AFC_DAIE_ALLOWANCE = 233_000 ether;
  uint256 public constant AFC_USDCE_ALLOWANCE = 52_000e6;
  uint256 public constant AFC_USDTE_ALLOWANCE = 30_000e6;
  uint256 public constant AFC_USDC_ALLOWANCE = 220_000e6;
  uint256 public constant AFC_USDT_ALLOWANCE = 100_000e6;
  uint256 public constant AFC_WETHE_ALLOWANCE = 25 ether;
  uint256 public constant AFC_WBTCE_ALLOWANCE = 1.2e8;
  uint256 public constant AFC_BTCB_ALLOWANCE = 1.5e8;

  function execute() external {
    _approveAfc(AaveV2AvalancheAssets.DAIe_UNDERLYING, AFC_DAIE_ALLOWANCE);
    _approveAfc(AaveV2AvalancheAssets.USDCe_UNDERLYING, AFC_USDCE_ALLOWANCE);
    _approveAfc(AaveV2AvalancheAssets.USDTe_UNDERLYING, AFC_USDTE_ALLOWANCE);
    _approveAfc(AaveV3AvalancheAssets.USDC_UNDERLYING, AFC_USDC_ALLOWANCE);
    _approveAfc(AaveV3AvalancheAssets.USDt_UNDERLYING, AFC_USDT_ALLOWANCE);
    _approveAfc(AaveV3AvalancheAssets.WETHe_UNDERLYING, AFC_WETHE_ALLOWANCE);
    _approveAfc(AaveV3AvalancheAssets.WBTCe_UNDERLYING, AFC_WBTCE_ALLOWANCE);
    _approveAfc(AaveV3AvalancheAssets.BTCb_UNDERLYING, AFC_BTCB_ALLOWANCE);
  }

  function _approveAfc(address token, uint256 amount) internal {
    AaveV3Avalanche.COLLECTOR.approve(IERC20(token), MiscAvalanche.AFC_SAFE, amount);
  }
}
