// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IWETH} from 'aave-v3-origin/contracts/helpers/interfaces/IWETH.sol';
import {AaveV3Arbitrum, AaveV3ArbitrumAssets} from 'aave-address-book/AaveV3Arbitrum.sol';
import {MiscArbitrum} from 'aave-address-book/MiscArbitrum.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Arbitrum_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  uint256 public constant AFC_GHO_ALLOWANCE = 100_000 ether;
  uint256 public constant AFC_WETH_ALLOWANCE = 135 ether;
  uint256 public constant AFC_AWETH_ALLOWANCE = 97 ether;
  uint256 public constant AFC_ARETH_ALLOWANCE = 3 ether;
  uint256 public constant AFC_AWSTETH_ALLOWANCE = 2 ether;

  function execute() external {
    uint256 ethBalance = address(AaveV3Arbitrum.COLLECTOR).balance;
    AaveV3Arbitrum.COLLECTOR.transfer(
      IERC20(AaveV3Arbitrum.COLLECTOR.ETH_MOCK_ADDRESS()),
      address(this),
      ethBalance
    );
    IWETH(AaveV3ArbitrumAssets.WETH_UNDERLYING).deposit{value: ethBalance}();
    IERC20(AaveV3ArbitrumAssets.WETH_UNDERLYING).transfer(
      address(AaveV3Arbitrum.COLLECTOR),
      ethBalance
    );

    AaveV3Arbitrum.COLLECTOR.approve(
      IERC20(AaveV3ArbitrumAssets.GHO_UNDERLYING),
      MiscArbitrum.AFC_SAFE,
      AFC_GHO_ALLOWANCE
    );
    AaveV3Arbitrum.COLLECTOR.approve(
      IERC20(AaveV3ArbitrumAssets.WETH_UNDERLYING),
      MiscArbitrum.AFC_SAFE,
      AFC_WETH_ALLOWANCE
    );
    AaveV3Arbitrum.COLLECTOR.approve(
      IERC20(AaveV3ArbitrumAssets.WETH_A_TOKEN),
      MiscArbitrum.AFC_SAFE,
      AFC_AWETH_ALLOWANCE
    );
    AaveV3Arbitrum.COLLECTOR.approve(
      IERC20(AaveV3ArbitrumAssets.rETH_A_TOKEN),
      MiscArbitrum.AFC_SAFE,
      AFC_ARETH_ALLOWANCE
    );
    AaveV3Arbitrum.COLLECTOR.approve(
      IERC20(AaveV3ArbitrumAssets.wstETH_A_TOKEN),
      MiscArbitrum.AFC_SAFE,
      AFC_AWSTETH_ALLOWANCE
    );
  }
}
