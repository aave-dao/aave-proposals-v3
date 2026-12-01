// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IWETH} from 'aave-v3-origin/contracts/helpers/interfaces/IWETH.sol';
import {AaveV3Base, AaveV3BaseAssets} from 'aave-address-book/AaveV3Base.sol';
import {MiscBase} from 'aave-address-book/MiscBase.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Base_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  uint256 public constant AFC_WETH_ALLOWANCE = 122 ether;
  uint256 public constant AFC_AWETH_ALLOWANCE = 303 ether;
  uint256 public constant AFC_AWEETH_ALLOWANCE = 15 ether;
  uint256 public constant AFC_ACBETH_ALLOWANCE = 9 ether;
  uint256 public constant AFC_AWSTETH_ALLOWANCE = 5 ether;

  function execute() external {
    uint256 ethBalance = address(AaveV3Base.COLLECTOR).balance;
    AaveV3Base.COLLECTOR.transfer(
      IERC20(AaveV3Base.COLLECTOR.ETH_MOCK_ADDRESS()),
      address(this),
      ethBalance
    );
    IWETH(AaveV3BaseAssets.WETH_UNDERLYING).deposit{value: ethBalance}();
    IERC20(AaveV3BaseAssets.WETH_UNDERLYING).transfer(address(AaveV3Base.COLLECTOR), ethBalance);

    AaveV3Base.COLLECTOR.approve(
      IERC20(AaveV3BaseAssets.WETH_UNDERLYING),
      MiscBase.AFC_SAFE,
      AFC_WETH_ALLOWANCE
    );
    AaveV3Base.COLLECTOR.approve(
      IERC20(AaveV3BaseAssets.WETH_A_TOKEN),
      MiscBase.AFC_SAFE,
      AFC_AWETH_ALLOWANCE
    );
    AaveV3Base.COLLECTOR.approve(
      IERC20(AaveV3BaseAssets.weETH_A_TOKEN),
      MiscBase.AFC_SAFE,
      AFC_AWEETH_ALLOWANCE
    );
    AaveV3Base.COLLECTOR.approve(
      IERC20(AaveV3BaseAssets.cbETH_A_TOKEN),
      MiscBase.AFC_SAFE,
      AFC_ACBETH_ALLOWANCE
    );
    AaveV3Base.COLLECTOR.approve(
      IERC20(AaveV3BaseAssets.wstETH_A_TOKEN),
      MiscBase.AFC_SAFE,
      AFC_AWSTETH_ALLOWANCE
    );
  }
}
