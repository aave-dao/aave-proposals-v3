// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {SafeERC20} from 'openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol';
import {IAccessControl} from 'openzeppelin-contracts/contracts/access/IAccessControl.sol';
import {AaveV3Plasma, AaveV3PlasmaAssets} from 'aave-address-book/AaveV3Plasma.sol';
import {GovernanceV3Plasma} from 'aave-address-book/GovernanceV3Plasma.sol';
import {GhoPlasma} from 'aave-address-book/GhoPlasma.sol';
import {MiscPlasma} from 'aave-address-book/MiscPlasma.sol';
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
contract AaveV3Plasma_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  using SafeERC20 for IERC20;

  function execute() external {
    _bridgeGho();
    _rescueGsmRewards();
  }

  function _bridgeGho() internal {
    IERC20 gho = IERC20(AaveV3PlasmaAssets.GHO_UNDERLYING);
    IAaveGhoCcipBridge bridge = IAaveGhoCcipBridge(GhoPlasma.GHO_CCIP_BRIDGE);

    uint256 balance = gho.balanceOf(address(AaveV3Plasma.COLLECTOR));
    AaveV3Plasma.COLLECTOR.transfer(gho, address(this), balance);

    uint256 fee = bridge.quoteBridge(CCIPChainSelectors.ETHEREUM, balance, address(gho));
    uint256 amount = balance - fee;
    gho.safeTransfer(address(bridge), fee);
    gho.forceApprove(address(bridge), amount);
    bridge.send(CCIPChainSelectors.ETHEREUM, amount, address(gho));
  }

  function _rescueGsmRewards() internal {
    IGsm gsm = IGsm(GhoPlasma.GSM_USDT);
    uint256 amount = IERC20(AaveV3PlasmaAssets.WXPL_UNDERLYING).balanceOf(address(gsm));

    bytes32 rescuerRole = gsm.TOKEN_RESCUER_ROLE();
    IAccessControl(address(gsm)).grantRole(rescuerRole, GovernanceV3Plasma.EXECUTOR_LVL_1);
    gsm.rescueTokens(AaveV3PlasmaAssets.WXPL_UNDERLYING, MiscPlasma.AFC_SAFE, amount);
    IAccessControl(address(gsm)).revokeRole(rescuerRole, GovernanceV3Plasma.EXECUTOR_LVL_1);
  }
}
