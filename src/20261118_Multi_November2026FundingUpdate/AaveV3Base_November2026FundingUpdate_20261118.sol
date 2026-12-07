// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {SafeERC20} from 'openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol';
import {IWETH} from 'aave-v3-origin/contracts/helpers/interfaces/IWETH.sol';
import {AaveV3Base, AaveV3BaseAssets} from 'aave-address-book/AaveV3Base.sol';
import {MiscBase} from 'aave-address-book/MiscBase.sol';
import {IAaveGhoCcipBridge} from 'aave-helpers/src/bridges/ccip/interfaces/IAaveGhoCcipBridge.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

import {CCIPChainSelectors} from 'src/helpers/gho-launch/constants/CCIPChainSelectors.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Base_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  using SafeERC20 for IERC20;

  // https://basescan.org/address/0x8B220a1bDd6A0f0f275DB7a10f4a37afE81bF8C2
  address public constant GHO_CCIP_BRIDGE = 0x8B220a1bDd6A0f0f275DB7a10f4a37afE81bF8C2;

  uint256 public constant AFC_WETH_ALLOWANCE = 452 ether;
  uint256 public constant AFC_WEETH_ALLOWANCE = 16 ether;
  uint256 public constant AFC_CBETH_ALLOWANCE = 9.35 ether;
  uint256 public constant AFC_WSTETH_ALLOWANCE = 5.56 ether;
  uint256 public constant AFC_CBBTC_ALLOWANCE = 5.45e8;
  uint256 public constant AFC_USDBC_ALLOWANCE = 18_000e6;
  uint256 public constant AFC_USDC_ALLOWANCE = 212_100e6;

  function execute() external {
    _bridgeGho();
    _wrapEth();

    _approveAfc(AaveV3BaseAssets.WETH_UNDERLYING, AFC_WETH_ALLOWANCE);
    _approveAfc(AaveV3BaseAssets.weETH_UNDERLYING, AFC_WEETH_ALLOWANCE);
    _approveAfc(AaveV3BaseAssets.cbETH_UNDERLYING, AFC_CBETH_ALLOWANCE);
    _approveAfc(AaveV3BaseAssets.wstETH_UNDERLYING, AFC_WSTETH_ALLOWANCE);
    _approveAfc(AaveV3BaseAssets.cbBTC_UNDERLYING, AFC_CBBTC_ALLOWANCE);
    _approveAfc(AaveV3BaseAssets.USDbC_UNDERLYING, AFC_USDBC_ALLOWANCE);
    _approveAfc(AaveV3BaseAssets.USDC_UNDERLYING, AFC_USDC_ALLOWANCE);

    _approveAfc(AaveV3BaseAssets.USDC_A_TOKEN, 0);
  }

  function _bridgeGho() internal {
    IERC20 gho = IERC20(AaveV3BaseAssets.GHO_UNDERLYING);
    IAaveGhoCcipBridge bridge = IAaveGhoCcipBridge(GHO_CCIP_BRIDGE);

    uint256 balance = gho.balanceOf(address(AaveV3Base.COLLECTOR));
    AaveV3Base.COLLECTOR.transfer(gho, address(this), balance);

    uint256 fee = bridge.quoteBridge(CCIPChainSelectors.ETHEREUM, balance, address(gho));
    uint256 amount = balance - fee;
    gho.safeTransfer(address(bridge), fee);
    gho.forceApprove(address(bridge), amount);
    bridge.send(CCIPChainSelectors.ETHEREUM, amount, address(gho));
  }

  function _wrapEth() internal {
    uint256 ethBalance = address(AaveV3Base.COLLECTOR).balance;
    AaveV3Base.COLLECTOR.transfer(
      IERC20(AaveV3Base.COLLECTOR.ETH_MOCK_ADDRESS()),
      address(this),
      ethBalance
    );
    IWETH(AaveV3BaseAssets.WETH_UNDERLYING).deposit{value: ethBalance}();
    IERC20(AaveV3BaseAssets.WETH_UNDERLYING).transfer(address(AaveV3Base.COLLECTOR), ethBalance);
  }

  function _approveAfc(address token, uint256 amount) internal {
    AaveV3Base.COLLECTOR.approve(IERC20(token), MiscBase.AFC_SAFE, amount);
  }
}
