// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {Math} from 'openzeppelin-contracts/contracts/utils/math/Math.sol';
import {AaveV3Optimism, AaveV3OptimismAssets} from 'aave-address-book/AaveV3Optimism.sol';
import {AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {MiscOptimism} from 'aave-address-book/MiscOptimism.sol';
import {IAaveOpEthERC20Bridge} from 'aave-helpers/src/bridges/optimism/IAaveOpEthERC20Bridge.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Optimism_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  uint256 public constant AFC_WETH_ALLOWANCE = 35 ether;
  uint256 public constant AFC_WSTETH_ALLOWANCE = 16 ether;
  uint256 public constant AFC_USDC_ALLOWANCE = 105_000e6;
  uint256 public constant AFC_DAI_ALLOWANCE = 25_000 ether;

  function execute() external {
    _bridge(
      AaveV3OptimismAssets.WBTC_UNDERLYING,
      AaveV3OptimismAssets.WBTC_A_TOKEN,
      AaveV3EthereumAssets.WBTC_UNDERLYING
    );
    _bridge(
      AaveV3OptimismAssets.USDCe_UNDERLYING,
      AaveV3OptimismAssets.USDCe_A_TOKEN,
      AaveV3EthereumAssets.USDC_UNDERLYING
    );
    _bridge(
      AaveV3OptimismAssets.USDT_UNDERLYING,
      AaveV3OptimismAssets.USDT_A_TOKEN,
      AaveV3EthereumAssets.USDT_UNDERLYING
    );

    _approveAfc(AaveV3OptimismAssets.WETH_UNDERLYING, AFC_WETH_ALLOWANCE);
    _approveAfc(AaveV3OptimismAssets.wstETH_UNDERLYING, AFC_WSTETH_ALLOWANCE);
    _approveAfc(AaveV3OptimismAssets.USDCn_UNDERLYING, AFC_USDC_ALLOWANCE);
    _approveAfc(AaveV3OptimismAssets.DAI_UNDERLYING, AFC_DAI_ALLOWANCE);
  }

  function _bridge(address token, address aToken, address l1Token) internal {
    uint256 aTokenAmount = Math.min(
      IERC20(aToken).balanceOf(address(AaveV3Optimism.COLLECTOR)),
      AaveV3Optimism.POOL.getVirtualUnderlyingBalance(token)
    );
    if (aTokenAmount > 0) {
      AaveV3Optimism.COLLECTOR.transfer(IERC20(aToken), address(this), aTokenAmount);
      AaveV3Optimism.POOL.withdraw(token, type(uint256).max, address(AaveV3Optimism.COLLECTOR));
    }

    uint256 amount = IERC20(token).balanceOf(address(AaveV3Optimism.COLLECTOR));
    AaveV3Optimism.COLLECTOR.transfer(IERC20(token), MiscOptimism.AAVE_OPT_ETH_BRIDGE, amount);
    IAaveOpEthERC20Bridge(MiscOptimism.AAVE_OPT_ETH_BRIDGE).bridge(token, l1Token, amount);
  }

  function _approveAfc(address token, uint256 amount) internal {
    AaveV3Optimism.COLLECTOR.approve(IERC20(token), MiscOptimism.AFC_SAFE, amount);
  }
}
