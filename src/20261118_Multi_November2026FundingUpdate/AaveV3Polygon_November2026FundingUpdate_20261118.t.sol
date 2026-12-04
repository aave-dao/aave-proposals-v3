// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {Math} from 'openzeppelin-contracts/contracts/utils/math/Math.sol';
import {AaveV3Polygon, AaveV3PolygonAssets} from 'aave-address-book/AaveV3Polygon.sol';
import {MiscPolygon} from 'aave-address-book/MiscPolygon.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Polygon_November2026FundingUpdate_20261118} from './AaveV3Polygon_November2026FundingUpdate_20261118.sol';

/**
 * @dev Test for AaveV3Polygon_November2026FundingUpdate_20261118
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261118_Multi_November2026FundingUpdate/AaveV3Polygon_November2026FundingUpdate_20261118.t.sol -vv
 */
contract AaveV3Polygon_November2026FundingUpdate_20261118_Test is ProtocolV3TestBase {
  AaveV3Polygon_November2026FundingUpdate_20261118 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('polygon'), 98476443);
    proposal = new AaveV3Polygon_November2026FundingUpdate_20261118();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Polygon_November2026FundingUpdate_20261118',
      AaveV3Polygon.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Polygon.POOL, address(proposal), updatedAssets);
  }

  function test_afcAllowances() public {
    address[2] memory tokens = [
      AaveV3PolygonAssets.USDT0_UNDERLYING,
      AaveV3PolygonAssets.USDCn_UNDERLYING
    ];
    uint256[2] memory allowances = [proposal.AFC_USDT0_ALLOWANCE(), proposal.AFC_USDC_ALLOWANCE()];

    for (uint256 i = 0; i < tokens.length; i++) {
      assertNotEq(
        IERC20(tokens[i]).allowance(address(AaveV3Polygon.COLLECTOR), MiscPolygon.AFC_SAFE),
        allowances[i],
        'AFC allowance should change with this payload'
      );
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Polygon.COLLECTOR), MiscPolygon.AFC_SAFE),
        allowances[i],
        'unexpected AFC allowance'
      );
    }
  }

  function test_bridges() public {
    address[4] memory tokens = [
      AaveV3PolygonAssets.USDCe_UNDERLYING,
      AaveV3PolygonAssets.DAI_UNDERLYING,
      AaveV3PolygonAssets.WETH_UNDERLYING,
      AaveV3PolygonAssets.WBTC_UNDERLYING
    ];
    address[4] memory aTokens = [
      AaveV3PolygonAssets.USDCe_A_TOKEN,
      AaveV3PolygonAssets.DAI_A_TOKEN,
      AaveV3PolygonAssets.WETH_A_TOKEN,
      AaveV3PolygonAssets.WBTC_A_TOKEN
    ];
    uint256[4] memory expectedAmounts;
    uint256[4] memory aTokenBalancesAfter;
    uint256[4] memory adapterBalancesBefore;

    for (uint256 i = 0; i < tokens.length; i++) {
      uint256 aTokenBalance = IERC20(aTokens[i]).balanceOf(address(AaveV3Polygon.COLLECTOR));
      uint256 withdrawable = Math.min(
        aTokenBalance,
        AaveV3Polygon.POOL.getVirtualUnderlyingBalance(tokens[i])
      );
      expectedAmounts[i] =
        IERC20(tokens[i]).balanceOf(address(AaveV3Polygon.COLLECTOR)) +
        withdrawable;
      aTokenBalancesAfter[i] = aTokenBalance - withdrawable;
      adapterBalancesBefore[i] = IERC20(tokens[i]).balanceOf(MiscPolygon.AAVE_POL_ETH_BRIDGE);
    }

    vm.recordLogs();
    executePayload(vm, address(proposal));
    Vm.Log[] memory logs = vm.getRecordedLogs();

    for (uint256 i = 0; i < tokens.length; i++) {
      assertGt(expectedAmounts[i], 0, 'collector should hold assets to bridge');
      assertApproxEqAbs(
        _bridgedAmount(logs, tokens[i]),
        expectedAmounts[i],
        1,
        'unexpected bridged amount'
      );
      assertEq(
        IERC20(tokens[i]).balanceOf(address(AaveV3Polygon.COLLECTOR)),
        0,
        'collector should hold no underlying'
      );
      assertApproxEqAbs(
        IERC20(aTokens[i]).balanceOf(address(AaveV3Polygon.COLLECTOR)),
        aTokenBalancesAfter[i],
        1,
        'collector should only keep the aTokens the pool cannot withdraw'
      );
      assertEq(
        IERC20(tokens[i]).balanceOf(MiscPolygon.AAVE_POL_ETH_BRIDGE),
        adapterBalancesBefore[i],
        'bridge adapter should not keep any tokens'
      );
    }
  }

  function _bridgedAmount(Vm.Log[] memory logs, address token) internal pure returns (uint256) {
    for (uint256 i = 0; i < logs.length; i++) {
      if (
        logs[i].emitter == MiscPolygon.AAVE_POL_ETH_BRIDGE &&
        logs[i].topics[0] == keccak256('Bridge(address,uint256)')
      ) {
        (address bridgedToken, uint256 amount) = abi.decode(logs[i].data, (address, uint256));
        if (bridgedToken == token) return amount;
      }
    }
    return 0;
  }
}
