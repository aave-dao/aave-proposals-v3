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
  uint256 public constant AFC_DAIE_ALLOWANCE = 230_000 ether;
  uint256 public constant AFC_USDCE_ALLOWANCE = 52_000e6;
  uint256 public constant AFC_USDTE_ALLOWANCE = 30_000e6;
  uint256 public constant AFC_USDC_ALLOWANCE = 203_000e6;
  uint256 public constant AFC_USDT_ALLOWANCE = 93_000e6;
  uint256 public constant AFC_WETHE_ALLOWANCE = 23 ether;

  function execute() external {
    AaveV3Avalanche.COLLECTOR.approve(
      IERC20(AaveV2AvalancheAssets.DAIe_UNDERLYING),
      MiscAvalanche.AFC_SAFE,
      AFC_DAIE_ALLOWANCE
    );
    AaveV3Avalanche.COLLECTOR.approve(
      IERC20(AaveV2AvalancheAssets.USDCe_UNDERLYING),
      MiscAvalanche.AFC_SAFE,
      AFC_USDCE_ALLOWANCE
    );
    AaveV3Avalanche.COLLECTOR.approve(
      IERC20(AaveV2AvalancheAssets.USDTe_UNDERLYING),
      MiscAvalanche.AFC_SAFE,
      AFC_USDTE_ALLOWANCE
    );
    AaveV3Avalanche.COLLECTOR.approve(
      IERC20(AaveV3AvalancheAssets.USDC_UNDERLYING),
      MiscAvalanche.AFC_SAFE,
      AFC_USDC_ALLOWANCE
    );
    AaveV3Avalanche.COLLECTOR.approve(
      IERC20(AaveV3AvalancheAssets.USDt_UNDERLYING),
      MiscAvalanche.AFC_SAFE,
      AFC_USDT_ALLOWANCE
    );
    AaveV3Avalanche.COLLECTOR.approve(
      IERC20(AaveV2AvalancheAssets.WETHe_UNDERLYING),
      MiscAvalanche.AFC_SAFE,
      AFC_WETHE_ALLOWANCE
    );
  }
}
