// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Gnosis, AaveV3GnosisAssets} from 'aave-address-book/AaveV3Gnosis.sol';
import {MiscGnosis} from 'aave-address-book/MiscGnosis.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Gnosis_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  uint256 public constant AFC_WXDAI_ALLOWANCE = 302_000 ether;
  uint256 public constant AFC_USDC_ALLOWANCE = 90_000e6;
  uint256 public constant AFC_WETH_ALLOWANCE = 14 ether;
  uint256 public constant AFC_USDCE_ALLOWANCE = 41_000e6;

  function execute() external {
    _approveAfc(AaveV3GnosisAssets.WXDAI_UNDERLYING, AFC_WXDAI_ALLOWANCE);
    _approveAfc(AaveV3GnosisAssets.USDC_UNDERLYING, AFC_USDC_ALLOWANCE);
    _approveAfc(AaveV3GnosisAssets.WETH_UNDERLYING, AFC_WETH_ALLOWANCE);
    _approveAfc(AaveV3GnosisAssets.USDCe_UNDERLYING, AFC_USDCE_ALLOWANCE);
  }

  function _approveAfc(address token, uint256 amount) internal {
    AaveV3Gnosis.COLLECTOR.approve(IERC20(token), MiscGnosis.AFC_SAFE, amount);
  }
}
