// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Polygon, AaveV3PolygonAssets} from 'aave-address-book/AaveV3Polygon.sol';
import {IPoolDataProvider} from 'aave-address-book/AaveV3.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Polygon_VolatileAssetInterestRateAdjustments_20261216} from './AaveV3Polygon_VolatileAssetInterestRateAdjustments_20261216.sol';
import {VolatileAssetRateChecks} from './VolatileAssetRateChecks.sol';

/**
 * @dev Test for AaveV3Polygon_VolatileAssetInterestRateAdjustments_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Polygon_VolatileAssetInterestRateAdjustments_20261216.t.sol -vv
 */
contract AaveV3Polygon_VolatileAssetInterestRateAdjustments_20261216_Test is
  ProtocolV3TestBase,
  VolatileAssetRateChecks
{
  AaveV3Polygon_VolatileAssetInterestRateAdjustments_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('polygon'), 99143346);
    proposal = new AaveV3Polygon_VolatileAssetInterestRateAdjustments_20261216();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Polygon_VolatileAssetInterestRateAdjustments_20261216',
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

  function _dataProvider() internal pure override returns (IPoolDataProvider) {
    return AaveV3Polygon.AAVE_PROTOCOL_DATA_PROVIDER;
  }

  /// @dev expected values are the forum "Current" and "Recommended" columns: [uOptimal, base, slope1, slope2] in bps
  function test_interestRates() public {
    _assertRates(AaveV3PolygonAssets.WBTC_UNDERLYING, 'WBTC', [uint256(80_00), 50, 4_00, 300_00]);
    _assertRates(AaveV3PolygonAssets.LINK_UNDERLYING, 'LINK', [uint256(45_00), 0, 7_00, 300_00]);
    _assertRates(AaveV3PolygonAssets.WPOL_UNDERLYING, 'WPOL', [uint256(75_00), 0, 5_00, 100_00]);
    _assertRates(AaveV3PolygonAssets.BAL_UNDERLYING, 'BAL', [uint256(45_00), 20_00, 15_00, 40_00]);
    _assertRates(AaveV3PolygonAssets.CRV_UNDERLYING, 'CRV', [uint256(45_00), 3_00, 10_00, 150_00]);
    _assertRates(AaveV3PolygonAssets.DPI_UNDERLYING, 'DPI', [uint256(45_00), 20_00, 10_00, 40_00]);
    _assertRates(AaveV3PolygonAssets.GHST_UNDERLYING, 'GHST', [uint256(45_00), 20_00, 7_00, 40_00]);
    _assertRates(AaveV3PolygonAssets.SUSHI_UNDERLYING, 'SUSHI', [uint256(45_00), 0, 7_00, 300_00]);

    executePayload(vm, address(proposal));

    _assertRates(AaveV3PolygonAssets.WBTC_UNDERLYING, 'WBTC', [uint256(60_00), 1_00, 4_00, 45_00]);
    _assertRates(AaveV3PolygonAssets.LINK_UNDERLYING, 'LINK', [uint256(45_00), 20_00, 2_50, 52_50]);
    _assertRates(AaveV3PolygonAssets.WPOL_UNDERLYING, 'WPOL', [uint256(45_00), 20_00, 2_50, 52_50]);
    _assertRates(AaveV3PolygonAssets.BAL_UNDERLYING, 'BAL', [uint256(35_00), 30_00, 5_00, 65_00]);
    _assertRates(AaveV3PolygonAssets.CRV_UNDERLYING, 'CRV', [uint256(35_00), 30_00, 5_00, 65_00]);
    _assertRates(AaveV3PolygonAssets.DPI_UNDERLYING, 'DPI', [uint256(35_00), 30_00, 5_00, 65_00]);
    _assertRates(AaveV3PolygonAssets.GHST_UNDERLYING, 'GHST', [uint256(35_00), 30_00, 5_00, 65_00]);
    _assertRates(
      AaveV3PolygonAssets.SUSHI_UNDERLYING,
      'SUSHI',
      [uint256(35_00), 30_00, 5_00, 65_00]
    );
  }
}
