// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Optimism, AaveV3OptimismAssets} from 'aave-address-book/AaveV3Optimism.sol';
import {MiscOptimism} from 'aave-address-book/MiscOptimism.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Optimism_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  uint256 public constant AFC_AWETH_ALLOWANCE = 29 ether;
  uint256 public constant AFC_AWSTETH_ALLOWANCE = 15 ether;

  function execute() external {
    AaveV3Optimism.COLLECTOR.approve(
      IERC20(AaveV3OptimismAssets.WETH_A_TOKEN),
      MiscOptimism.AFC_SAFE,
      AFC_AWETH_ALLOWANCE
    );
    AaveV3Optimism.COLLECTOR.approve(
      IERC20(AaveV3OptimismAssets.wstETH_A_TOKEN),
      MiscOptimism.AFC_SAFE,
      AFC_AWSTETH_ALLOWANCE
    );
  }
}
