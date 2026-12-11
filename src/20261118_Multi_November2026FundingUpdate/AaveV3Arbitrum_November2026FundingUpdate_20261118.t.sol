// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Arbitrum, AaveV3ArbitrumAssets} from 'aave-address-book/AaveV3Arbitrum.sol';
import {GhoArbitrum} from 'aave-address-book/GhoArbitrum.sol';
import {GovernanceV3Arbitrum} from 'aave-address-book/GovernanceV3Arbitrum.sol';
import {MiscArbitrum} from 'aave-address-book/MiscArbitrum.sol';
import {IAaveArbEthERC20Bridge} from 'aave-helpers/src/bridges/arbitrum/IAaveArbEthERC20Bridge.sol';
import {IAaveGhoCcipBridge} from 'aave-helpers/src/bridges/ccip/interfaces/IAaveGhoCcipBridge.sol';
import {CCIPChainSelectors} from 'src/helpers/gho-launch/constants/CCIPChainSelectors.sol';

import 'forge-std/Test.sol';
import {ArbSysMock} from 'aave-helpers/tests/bridges/arbitrum/ArbSysMock.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Arbitrum_November2026FundingUpdate_20261118} from './AaveV3Arbitrum_November2026FundingUpdate_20261118.sol';

/**
 * @dev Test for AaveV3Arbitrum_November2026FundingUpdate_20261118
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261118_Multi_November2026FundingUpdate/AaveV3Arbitrum_November2026FundingUpdate_20261118.t.sol -vv
 */
contract AaveV3Arbitrum_November2026FundingUpdate_20261118_Test is ProtocolV3TestBase {
  AaveV3Arbitrum_November2026FundingUpdate_20261118 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('arbitrum'), 532099584);
    proposal = new AaveV3Arbitrum_November2026FundingUpdate_20261118();

    ArbSysMock arbsys = new ArbSysMock();
    vm.etch(address(0x0000000000000000000000000000000000000064), address(arbsys).code);
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Arbitrum_November2026FundingUpdate_20261118',
      AaveV3Arbitrum.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Arbitrum.POOL, address(proposal), updatedAssets);
  }

  function test_afcAllowances() public {
    address[2] memory tokens = [
      AaveV3ArbitrumAssets.USDCn_UNDERLYING,
      AaveV3ArbitrumAssets.USDT_UNDERLYING
    ];
    uint256[2] memory allowances = [proposal.AFC_USDC_ALLOWANCE(), proposal.AFC_USDT0_ALLOWANCE()];

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Arbitrum.COLLECTOR), MiscArbitrum.AFC_SAFE),
        0,
        'AFC should have no allowance before execution'
      );
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Arbitrum.COLLECTOR), MiscArbitrum.AFC_SAFE),
        allowances[i],
        'unexpected AFC allowance'
      );
    }
  }

  function test_bridgeGho() public {
    IERC20 gho = IERC20(AaveV3ArbitrumAssets.GHO_UNDERLYING);
    uint256 balance = gho.balanceOf(address(AaveV3Arbitrum.COLLECTOR));
    assertGt(balance, 0, 'collector should hold GHO to bridge');
    uint256 fee = IAaveGhoCcipBridge(GhoArbitrum.GHO_CCIP_BRIDGE).quoteBridge(
      CCIPChainSelectors.ETHEREUM,
      balance,
      address(gho)
    );
    assertGt(fee, 0, 'bridge fee should be paid in GHO');
    assertGt(balance - fee, 0, 'should bridge GHO');

    vm.expectEmit(false, true, true, true, GhoArbitrum.GHO_CCIP_BRIDGE);
    emit IAaveGhoCcipBridge.BridgeMessageInitiated(
      bytes32(0),
      CCIPChainSelectors.ETHEREUM,
      GovernanceV3Arbitrum.EXECUTOR_LVL_1,
      balance - fee
    );

    executePayload(vm, address(proposal));

    assertEq(gho.balanceOf(address(AaveV3Arbitrum.COLLECTOR)), 0, 'collector should hold no GHO');
  }

  function test_bridges() public {
    address[4] memory tokens = [
      AaveV3ArbitrumAssets.WETH_UNDERLYING,
      AaveV3ArbitrumAssets.WBTC_UNDERLYING,
      AaveV3ArbitrumAssets.DAI_UNDERLYING,
      AaveV3ArbitrumAssets.USDCe_UNDERLYING
    ];
    uint256 ethBalance = address(AaveV3Arbitrum.COLLECTOR).balance;
    assertGt(ethBalance, 0, 'collector should hold ETH to wrap');
    uint256[4] memory balancesBefore;
    for (uint256 i = 0; i < tokens.length; i++) {
      balancesBefore[i] = IERC20(tokens[i]).balanceOf(address(AaveV3Arbitrum.COLLECTOR));
    }
    balancesBefore[0] += ethBalance;

    for (uint256 i = 0; i < tokens.length; i++) {
      assertGt(balancesBefore[i], 0, 'collector should hold assets to bridge');
      vm.expectEmit(true, true, true, true, MiscArbitrum.AAVE_ARB_ETH_BRIDGE);
      emit IAaveArbEthERC20Bridge.Bridge(tokens[i], balancesBefore[i]);
    }

    executePayload(vm, address(proposal));

    assertEq(address(AaveV3Arbitrum.COLLECTOR).balance, 0, 'collector should hold no ETH');
    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).balanceOf(address(AaveV3Arbitrum.COLLECTOR)),
        0,
        'collector should hold no underlying'
      );
    }
  }
}
