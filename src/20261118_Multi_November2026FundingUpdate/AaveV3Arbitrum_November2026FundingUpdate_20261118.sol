// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {SafeERC20} from 'openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol';
import {Math} from 'openzeppelin-contracts/contracts/utils/math/Math.sol';
import {IWETH} from 'aave-v3-origin/contracts/helpers/interfaces/IWETH.sol';
import {AaveV3Arbitrum, AaveV3ArbitrumAssets} from 'aave-address-book/AaveV3Arbitrum.sol';
import {AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {GhoArbitrum} from 'aave-address-book/GhoArbitrum.sol';
import {MiscArbitrum} from 'aave-address-book/MiscArbitrum.sol';
import {IAaveArbEthERC20Bridge} from 'aave-helpers/src/bridges/arbitrum/IAaveArbEthERC20Bridge.sol';
import {IAaveGhoCcipBridge} from 'aave-helpers/src/bridges/ccip/interfaces/IAaveGhoCcipBridge.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {CCIPChainSelectors} from 'src/helpers/gho-launch/constants/CCIPChainSelectors.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Arbitrum_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  using SafeERC20 for IERC20;

  uint256 public constant AFC_USDC_ALLOWANCE = 475_000e6;
  uint256 public constant AFC_USDT0_ALLOWANCE = 130_000e6;

  // https://arbiscan.io/address/0x6c411aD3E74De3E7Bd422b94A27770f5B86C623B
  address public constant WETH_GATEWAY = 0x6c411aD3E74De3E7Bd422b94A27770f5B86C623B;

  // https://arbiscan.io/address/0x09e9222E96E7B4AE2a407B98d48e330053351EEe
  address public constant STANDARD_GATEWAY = 0x09e9222E96E7B4AE2a407B98d48e330053351EEe;

  function execute() external {
    _bridgeGho();
    _wrapEth();
    _bridge(
      AaveV3ArbitrumAssets.WETH_UNDERLYING,
      AaveV3ArbitrumAssets.WETH_A_TOKEN,
      AaveV3EthereumAssets.WETH_UNDERLYING,
      WETH_GATEWAY
    );
    _bridge(
      AaveV3ArbitrumAssets.WBTC_UNDERLYING,
      AaveV3ArbitrumAssets.WBTC_A_TOKEN,
      AaveV3EthereumAssets.WBTC_UNDERLYING,
      STANDARD_GATEWAY
    );

    _approveAfc(AaveV3ArbitrumAssets.USDCn_UNDERLYING, AFC_USDC_ALLOWANCE);
    _approveAfc(AaveV3ArbitrumAssets.USDT_UNDERLYING, AFC_USDT0_ALLOWANCE);
  }

  function _bridgeGho() internal {
    IERC20 gho = IERC20(AaveV3ArbitrumAssets.GHO_UNDERLYING);
    IAaveGhoCcipBridge bridge = IAaveGhoCcipBridge(GhoArbitrum.GHO_CCIP_BRIDGE);

    uint256 balance = gho.balanceOf(address(AaveV3Arbitrum.COLLECTOR));
    AaveV3Arbitrum.COLLECTOR.transfer(gho, address(this), balance);

    uint256 fee = bridge.quoteBridge(CCIPChainSelectors.ETHEREUM, balance, address(gho));
    uint256 amount = balance - fee;
    gho.safeTransfer(address(bridge), fee);
    gho.forceApprove(address(bridge), amount);
    bridge.send(CCIPChainSelectors.ETHEREUM, amount, address(gho));
  }

  function _wrapEth() internal {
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
  }

  function _bridge(address token, address aToken, address l1Token, address gateway) internal {
    uint256 aTokenAmount = Math.min(
      IERC20(aToken).balanceOf(address(AaveV3Arbitrum.COLLECTOR)),
      AaveV3Arbitrum.POOL.getVirtualUnderlyingBalance(token)
    );
    if (aTokenAmount > 0) {
      AaveV3Arbitrum.COLLECTOR.transfer(IERC20(aToken), address(this), aTokenAmount);
      AaveV3Arbitrum.POOL.withdraw(token, type(uint256).max, address(AaveV3Arbitrum.COLLECTOR));
    }

    uint256 amount = IERC20(token).balanceOf(address(AaveV3Arbitrum.COLLECTOR));
    AaveV3Arbitrum.COLLECTOR.transfer(IERC20(token), MiscArbitrum.AAVE_ARB_ETH_BRIDGE, amount);
    IAaveArbEthERC20Bridge(MiscArbitrum.AAVE_ARB_ETH_BRIDGE).bridge(
      token,
      l1Token,
      gateway,
      amount
    );
  }

  function _approveAfc(address token, uint256 amount) internal {
    AaveV3Arbitrum.COLLECTOR.approve(IERC20(token), MiscArbitrum.AFC_SAFE, amount);
  }
}
