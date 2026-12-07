// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Avalanche, AaveV3AvalancheAssets} from 'aave-address-book/AaveV3Avalanche.sol';
import {AaveV2AvalancheAssets} from 'aave-address-book/AaveV2Avalanche.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Avalanche_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  // https://snowtrace.io/address/0x4aD8bF8e4FBaf415d51Eb394a2e097fF150353c2
  address public constant AAVE_LABS = 0x4aD8bF8e4FBaf415d51Eb394a2e097fF150353c2;

  uint256 public constant AAVE_LABS_DAIE_ALLOWANCE = 235_500 ether;
  uint256 public constant AAVE_LABS_USDCE_ALLOWANCE = 51_300e6;
  uint256 public constant AAVE_LABS_USDC_ALLOWANCE = 208_500e6;
  uint256 public constant AAVE_LABS_USDTE_ALLOWANCE = 29_800e6;
  uint256 public constant AAVE_LABS_USDT_ALLOWANCE = 95_250e6;
  uint256 public constant AAVE_LABS_WETHE_ALLOWANCE = 20.9 ether;
  uint256 public constant AAVE_LABS_WBTCE_ALLOWANCE = 1.11e8;
  uint256 public constant AAVE_LABS_BTCB_ALLOWANCE = 1.02e8;
  uint256 public constant AAVE_LABS_GHO_ALLOWANCE = 39_300 ether;

  function execute() external {
    _approveAaveLabs(AaveV2AvalancheAssets.DAIe_UNDERLYING, AAVE_LABS_DAIE_ALLOWANCE);
    _approveAaveLabs(AaveV2AvalancheAssets.USDCe_UNDERLYING, AAVE_LABS_USDCE_ALLOWANCE);
    _approveAaveLabs(AaveV3AvalancheAssets.USDC_UNDERLYING, AAVE_LABS_USDC_ALLOWANCE);
    _approveAaveLabs(AaveV2AvalancheAssets.USDTe_UNDERLYING, AAVE_LABS_USDTE_ALLOWANCE);
    _approveAaveLabs(AaveV3AvalancheAssets.USDt_UNDERLYING, AAVE_LABS_USDT_ALLOWANCE);
    _approveAaveLabs(AaveV3AvalancheAssets.WETHe_UNDERLYING, AAVE_LABS_WETHE_ALLOWANCE);
    _approveAaveLabs(AaveV3AvalancheAssets.WBTCe_UNDERLYING, AAVE_LABS_WBTCE_ALLOWANCE);
    _approveAaveLabs(AaveV3AvalancheAssets.BTCb_UNDERLYING, AAVE_LABS_BTCB_ALLOWANCE);
    _approveAaveLabs(AaveV3AvalancheAssets.GHO_UNDERLYING, AAVE_LABS_GHO_ALLOWANCE);
  }

  function _approveAaveLabs(address token, uint256 amount) internal {
    AaveV3Avalanche.COLLECTOR.approve(IERC20(token), AAVE_LABS, amount);
  }
}
