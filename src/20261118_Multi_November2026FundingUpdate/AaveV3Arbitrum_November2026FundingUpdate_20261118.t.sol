// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {Math} from 'openzeppelin-contracts/contracts/utils/math/Math.sol';
import {AaveV3Arbitrum, AaveV3ArbitrumAssets} from 'aave-address-book/AaveV3Arbitrum.sol';
import {GhoArbitrum} from 'aave-address-book/GhoArbitrum.sol';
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
    vm.createSelectFork(vm.rpcUrl('arbitrum'), 530231462);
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
      assertNotEq(
        IERC20(tokens[i]).allowance(address(AaveV3Arbitrum.COLLECTOR), MiscArbitrum.AFC_SAFE),
        allowances[i],
        'AFC allowance should change with this payload'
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
    uint256 expectedAmount = balance -
      IAaveGhoCcipBridge(GhoArbitrum.GHO_CCIP_BRIDGE).quoteBridge(
        CCIPChainSelectors.ETHEREUM,
        balance,
        address(gho)
      );
    uint256 bridgeBalanceBefore = gho.balanceOf(GhoArbitrum.GHO_CCIP_BRIDGE);

    vm.recordLogs();
    executePayload(vm, address(proposal));
    Vm.Log[] memory logs = vm.getRecordedLogs();

    assertEq(_ghoBridgedAmount(logs), expectedAmount, 'unexpected bridged GHO amount');
    assertEq(gho.balanceOf(address(AaveV3Arbitrum.COLLECTOR)), 0, 'collector should hold no GHO');
    assertEq(
      gho.balanceOf(GhoArbitrum.GHO_CCIP_BRIDGE),
      bridgeBalanceBefore,
      'CCIP bridge should not keep any GHO'
    );
  }

  function test_bridges() public {
    address[2] memory tokens = [
      AaveV3ArbitrumAssets.WETH_UNDERLYING,
      AaveV3ArbitrumAssets.WBTC_UNDERLYING
    ];
    address[2] memory aTokens = [
      AaveV3ArbitrumAssets.WETH_A_TOKEN,
      AaveV3ArbitrumAssets.WBTC_A_TOKEN
    ];
    uint256 ethBalance = address(AaveV3Arbitrum.COLLECTOR).balance;
    assertGt(ethBalance, 0, 'collector should hold ETH to wrap');
    uint256[2] memory expectedAmounts;
    uint256[2] memory aTokenBalancesAfter;
    uint256[2] memory adapterBalancesBefore;

    for (uint256 i = 0; i < tokens.length; i++) {
      uint256 aTokenBalance = IERC20(aTokens[i]).balanceOf(address(AaveV3Arbitrum.COLLECTOR));
      uint256 withdrawable = Math.min(
        aTokenBalance,
        AaveV3Arbitrum.POOL.getVirtualUnderlyingBalance(tokens[i])
      );
      expectedAmounts[i] =
        IERC20(tokens[i]).balanceOf(address(AaveV3Arbitrum.COLLECTOR)) +
        withdrawable;
      aTokenBalancesAfter[i] = aTokenBalance - withdrawable;
      adapterBalancesBefore[i] = IERC20(tokens[i]).balanceOf(MiscArbitrum.AAVE_ARB_ETH_BRIDGE);
    }
    expectedAmounts[0] += ethBalance;

    vm.recordLogs();
    executePayload(vm, address(proposal));
    Vm.Log[] memory logs = vm.getRecordedLogs();

    assertEq(address(AaveV3Arbitrum.COLLECTOR).balance, 0, 'collector should hold no ETH');
    for (uint256 i = 0; i < tokens.length; i++) {
      assertGt(expectedAmounts[i], 0, 'collector should hold assets to bridge');
      assertApproxEqAbs(
        _bridgedAmount(logs, tokens[i]),
        expectedAmounts[i],
        1,
        'unexpected bridged amount'
      );
      assertEq(
        IERC20(tokens[i]).balanceOf(address(AaveV3Arbitrum.COLLECTOR)),
        0,
        'collector should hold no underlying'
      );
      assertApproxEqAbs(
        IERC20(aTokens[i]).balanceOf(address(AaveV3Arbitrum.COLLECTOR)),
        aTokenBalancesAfter[i],
        1,
        'collector should only keep the aTokens the pool cannot withdraw'
      );
      assertEq(
        IERC20(tokens[i]).balanceOf(MiscArbitrum.AAVE_ARB_ETH_BRIDGE),
        adapterBalancesBefore[i],
        'bridge adapter should not keep any tokens'
      );
    }
  }

  function _bridgedAmount(Vm.Log[] memory logs, address token) internal pure returns (uint256) {
    for (uint256 i = 0; i < logs.length; i++) {
      if (
        logs[i].emitter == MiscArbitrum.AAVE_ARB_ETH_BRIDGE &&
        logs[i].topics[0] == IAaveArbEthERC20Bridge.Bridge.selector
      ) {
        if (address(uint160(uint256(logs[i].topics[1]))) == token) {
          return abi.decode(logs[i].data, (uint256));
        }
      }
    }
    return 0;
  }

  function _ghoBridgedAmount(Vm.Log[] memory logs) internal pure returns (uint256) {
    for (uint256 i = 0; i < logs.length; i++) {
      if (
        logs[i].emitter == GhoArbitrum.GHO_CCIP_BRIDGE &&
        logs[i].topics[0] == IAaveGhoCcipBridge.BridgeMessageInitiated.selector &&
        uint64(uint256(logs[i].topics[2])) == CCIPChainSelectors.ETHEREUM
      ) {
        return abi.decode(logs[i].data, (uint256));
      }
    }
    return 0;
  }
}
