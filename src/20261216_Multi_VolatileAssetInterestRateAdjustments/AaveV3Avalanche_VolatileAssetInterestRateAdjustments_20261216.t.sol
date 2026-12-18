// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Avalanche, AaveV3AvalancheAssets} from 'aave-address-book/AaveV3Avalanche.sol';
import {IPoolDataProvider} from 'aave-address-book/AaveV3.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Avalanche_VolatileAssetInterestRateAdjustments_20261216} from './AaveV3Avalanche_VolatileAssetInterestRateAdjustments_20261216.sol';
import {VolatileAssetRateChecks} from './VolatileAssetRateChecks.sol';

/**
 * @dev Test for AaveV3Avalanche_VolatileAssetInterestRateAdjustments_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Avalanche_VolatileAssetInterestRateAdjustments_20261216.t.sol -vv
 */
contract AaveV3Avalanche_VolatileAssetInterestRateAdjustments_20261216_Test is
  ProtocolV3TestBase,
  VolatileAssetRateChecks
{
  AaveV3Avalanche_VolatileAssetInterestRateAdjustments_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('avalanche'), 103267775);
    proposal = new AaveV3Avalanche_VolatileAssetInterestRateAdjustments_20261216();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Avalanche_VolatileAssetInterestRateAdjustments_20261216',
      AaveV3Avalanche.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Avalanche.POOL, address(proposal), updatedAssets);
  }

  function _dataProvider() internal pure override returns (IPoolDataProvider) {
    return AaveV3Avalanche.AAVE_PROTOCOL_DATA_PROVIDER;
  }

  /// @dev expected values are the forum "Current" and "Recommended" columns: [uOptimal, base, slope1, slope2] in bps
  function test_interestRates() public {
    _assertRates(AaveV3AvalancheAssets.BTCb_UNDERLYING, 'BTCb', [uint256(80_00), 0, 4_00, 80_00]);
    _assertRates(
      AaveV3AvalancheAssets.WBTCe_UNDERLYING,
      'WBTCe',
      [uint256(45_00), 50, 4_00, 300_00]
    );
    _assertRates(
      AaveV3AvalancheAssets.LINKe_UNDERLYING,
      'LINKe',
      [uint256(45_00), 0, 7_00, 300_00]
    );

    executePayload(vm, address(proposal));

    _assertRates(
      AaveV3AvalancheAssets.BTCb_UNDERLYING,
      'BTCb',
      [uint256(60_00), 1_00, 4_00, 45_00]
    );
    _assertRates(
      AaveV3AvalancheAssets.WBTCe_UNDERLYING,
      'WBTCe',
      [uint256(60_00), 16_00, 1_50, 32_50]
    );
    _assertRates(
      AaveV3AvalancheAssets.LINKe_UNDERLYING,
      'LINKe',
      [uint256(45_00), 20_00, 2_50, 52_50]
    );
  }
}
