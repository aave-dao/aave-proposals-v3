// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {Math} from 'openzeppelin-contracts/contracts/utils/math/Math.sol';
import {AaveV3Polygon, AaveV3PolygonAssets} from 'aave-address-book/AaveV3Polygon.sol';
import {MiscPolygon} from 'aave-address-book/MiscPolygon.sol';
import {IAavePolEthERC20Bridge} from 'aave-helpers/src/bridges/polygon/IAavePolEthERC20Bridge.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Polygon_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  uint256 public constant AFC_USDT0_ALLOWANCE = 450_000e6;
  uint256 public constant AFC_USDC_ALLOWANCE = 230_000e6;

  function execute() external {
    _bridge(AaveV3PolygonAssets.USDCe_UNDERLYING, AaveV3PolygonAssets.USDCe_A_TOKEN);
    _bridge(AaveV3PolygonAssets.DAI_UNDERLYING, AaveV3PolygonAssets.DAI_A_TOKEN);
    _bridge(AaveV3PolygonAssets.WETH_UNDERLYING, AaveV3PolygonAssets.WETH_A_TOKEN);
    _bridge(AaveV3PolygonAssets.WBTC_UNDERLYING, AaveV3PolygonAssets.WBTC_A_TOKEN);

    _approveAfc(AaveV3PolygonAssets.USDT0_UNDERLYING, AFC_USDT0_ALLOWANCE);
    _approveAfc(AaveV3PolygonAssets.USDCn_UNDERLYING, AFC_USDC_ALLOWANCE);
  }

  function _bridge(address token, address aToken) internal {
    uint256 aTokenAmount = Math.min(
      IERC20(aToken).balanceOf(address(AaveV3Polygon.COLLECTOR)),
      AaveV3Polygon.POOL.getVirtualUnderlyingBalance(token)
    );
    if (aTokenAmount > 0) {
      AaveV3Polygon.COLLECTOR.transfer(IERC20(aToken), address(this), aTokenAmount);
      AaveV3Polygon.POOL.withdraw(token, type(uint256).max, address(AaveV3Polygon.COLLECTOR));
    }

    uint256 amount = IERC20(token).balanceOf(address(AaveV3Polygon.COLLECTOR));
    AaveV3Polygon.COLLECTOR.transfer(IERC20(token), MiscPolygon.AAVE_POL_ETH_BRIDGE, amount);
    IAavePolEthERC20Bridge(MiscPolygon.AAVE_POL_ETH_BRIDGE).bridge(token, amount);
  }

  function _approveAfc(address token, uint256 amount) internal {
    AaveV3Polygon.COLLECTOR.approve(IERC20(token), MiscPolygon.AFC_SAFE, amount);
  }
}
