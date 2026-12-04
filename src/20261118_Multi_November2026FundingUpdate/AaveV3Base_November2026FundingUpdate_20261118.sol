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
  uint256 public constant AFC_WETH_ALLOWANCE = 520 ether;
  uint256 public constant AFC_WEETH_ALLOWANCE = 15 ether;
  uint256 public constant AFC_CBETH_ALLOWANCE = 10 ether;
  uint256 public constant AFC_WSTETH_ALLOWANCE = 6 ether;
  uint256 public constant AFC_CBBTC_ALLOWANCE = 5e8;
  uint256 public constant AFC_USDC_ALLOWANCE = 560_000e6;
  uint256 public constant AFC_GHO_ALLOWANCE = 96_000 ether;

  function execute() external {
    _wrapEth();

    _approveAfc(AaveV3BaseAssets.WETH_UNDERLYING, AFC_WETH_ALLOWANCE);
    _approveAfc(AaveV3BaseAssets.weETH_UNDERLYING, AFC_WEETH_ALLOWANCE);
    _approveAfc(AaveV3BaseAssets.cbETH_UNDERLYING, AFC_CBETH_ALLOWANCE);
    _approveAfc(AaveV3BaseAssets.wstETH_UNDERLYING, AFC_WSTETH_ALLOWANCE);
    _approveAfc(AaveV3BaseAssets.cbBTC_UNDERLYING, AFC_CBBTC_ALLOWANCE);
    _approveAfc(AaveV3BaseAssets.USDC_UNDERLYING, AFC_USDC_ALLOWANCE);
    _approveAfc(AaveV3BaseAssets.GHO_UNDERLYING, AFC_GHO_ALLOWANCE);

    _approveAfc(AaveV3BaseAssets.USDC_A_TOKEN, 0);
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
