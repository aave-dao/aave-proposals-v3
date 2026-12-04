// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {SafeERC20} from 'openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol';
import {IAccessControl} from 'openzeppelin-contracts/contracts/access/IAccessControl.sol';
import {AaveV3Monad, AaveV3MonadAssets} from 'aave-address-book/AaveV3Monad.sol';
import {GovernanceV3Monad} from 'aave-address-book/GovernanceV3Monad.sol';
import {GhoMonad} from 'aave-address-book/GhoMonad.sol';
import {MiscMonad} from 'aave-address-book/MiscMonad.sol';
import {IAaveGhoCcipBridge} from 'aave-helpers/src/bridges/ccip/interfaces/IAaveGhoCcipBridge.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

import {CCIPChainSelectors} from 'src/helpers/gho-launch/constants/CCIPChainSelectors.sol';
import {IGsm} from 'src/interfaces/IGsm.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Monad_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  using SafeERC20 for IERC20;

  uint256 public constant AFC_USDC_ALLOWANCE = 425_000e6;
  uint256 public constant AFC_USDT0_ALLOWANCE = 205_000e6;

  // https://monadscan.com/address/0x3bd359C1119dA7Da1D913D1C4D2B7c461115433A
  address public constant WMON = 0x3bd359C1119dA7Da1D913D1C4D2B7c461115433A;

  function execute() external {
    _bridgeGho();
    _afcAllowances();
    _rescueGsmRewards();
  }

  function _bridgeGho() internal {
    IERC20 gho = IERC20(AaveV3MonadAssets.GHO_UNDERLYING);
    IAaveGhoCcipBridge bridge = IAaveGhoCcipBridge(GhoMonad.GHO_CCIP_BRIDGE);

    uint256 balance = gho.balanceOf(address(AaveV3Monad.COLLECTOR));
    AaveV3Monad.COLLECTOR.transfer(gho, address(this), balance);

    uint256 fee = bridge.quoteBridge(CCIPChainSelectors.ETHEREUM, balance, address(gho));
    uint256 amount = balance - fee;
    gho.safeTransfer(address(bridge), fee);
    gho.forceApprove(address(bridge), amount);
    bridge.send(CCIPChainSelectors.ETHEREUM, amount, address(gho));
  }

  function _afcAllowances() internal {
    AaveV3Monad.COLLECTOR.approve(
      IERC20(AaveV3MonadAssets.USDC_UNDERLYING),
      MiscMonad.AFC_SAFE,
      AFC_USDC_ALLOWANCE
    );
    AaveV3Monad.COLLECTOR.approve(
      IERC20(AaveV3MonadAssets.USDT0_UNDERLYING),
      MiscMonad.AFC_SAFE,
      AFC_USDT0_ALLOWANCE
    );
  }

  function _rescueGsmRewards() internal {
    IGsm gsm = IGsm(GhoMonad.GSM_USDC);
    uint256 amount = IERC20(WMON).balanceOf(address(gsm));

    bytes32 rescuerRole = gsm.TOKEN_RESCUER_ROLE();
    IAccessControl(address(gsm)).grantRole(rescuerRole, GovernanceV3Monad.EXECUTOR_LVL_1);
    gsm.rescueTokens(WMON, MiscMonad.AFC_SAFE, amount);
    IAccessControl(address(gsm)).revokeRole(rescuerRole, GovernanceV3Monad.EXECUTOR_LVL_1);
  }
}
