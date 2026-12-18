// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Polygon, AaveV3PolygonAssets} from 'aave-address-book/AaveV3Polygon.sol';
import {MiscPolygon} from 'aave-address-book/MiscPolygon.sol';
import {AavePolEthERC20Bridge} from 'aave-helpers/src/bridges/polygon/AavePolEthERC20Bridge.sol';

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
    vm.createSelectFork(vm.rpcUrl('polygon'), 98531173);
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
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Polygon.COLLECTOR), MiscPolygon.AFC_SAFE),
        0,
        'AFC should have no allowance before execution'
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
    uint256[4] memory balancesBefore;
    for (uint256 i = 0; i < tokens.length; i++) {
      balancesBefore[i] = IERC20(tokens[i]).balanceOf(address(AaveV3Polygon.COLLECTOR));
    }

    for (uint256 i = 0; i < tokens.length; i++) {
      assertGt(balancesBefore[i], 0, 'collector should hold assets to bridge');
      vm.expectEmit(true, true, true, true, MiscPolygon.AAVE_POL_ETH_BRIDGE);
      emit AavePolEthERC20Bridge.Bridge(tokens[i], balancesBefore[i]);
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).balanceOf(address(AaveV3Polygon.COLLECTOR)),
        0,
        'collector should hold no underlying'
      );
    }
  }
}
