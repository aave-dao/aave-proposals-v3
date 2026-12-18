// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Base, AaveV3BaseAssets} from 'aave-address-book/AaveV3Base.sol';
import {IPoolDataProvider} from 'aave-address-book/AaveV3.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Base_VolatileAssetInterestRateAdjustments_20261216} from './AaveV3Base_VolatileAssetInterestRateAdjustments_20261216.sol';
import {VolatileAssetRateChecks} from './VolatileAssetRateChecks.sol';

/**
 * @dev Test for AaveV3Base_VolatileAssetInterestRateAdjustments_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Base_VolatileAssetInterestRateAdjustments_20261216.t.sol -vv
 */
contract AaveV3Base_VolatileAssetInterestRateAdjustments_20261216_Test is
  ProtocolV3TestBase,
  VolatileAssetRateChecks
{
  AaveV3Base_VolatileAssetInterestRateAdjustments_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('base'), 71150826);
    proposal = new AaveV3Base_VolatileAssetInterestRateAdjustments_20261216();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Base_VolatileAssetInterestRateAdjustments_20261216',
      AaveV3Base.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Base.POOL, address(proposal), updatedAssets);
  }

  function _dataProvider() internal pure override returns (IPoolDataProvider) {
    return AaveV3Base.AAVE_PROTOCOL_DATA_PROVIDER;
  }

  /// @dev expected values are the forum "Current" and "Recommended" columns: [uOptimal, base, slope1, slope2] in bps
  function test_interestRates() public {
    _assertRates(AaveV3BaseAssets.cbBTC_UNDERLYING, 'cbBTC', [uint256(80_00), 50, 4_00, 60_00]);
    _assertRates(AaveV3BaseAssets.tBTC_UNDERLYING, 'tBTC', [uint256(45_00), 50, 4_00, 60_00]);

    executePayload(vm, address(proposal));

    _assertRates(AaveV3BaseAssets.cbBTC_UNDERLYING, 'cbBTC', [uint256(60_00), 1_00, 4_00, 45_00]);
    _assertRates(AaveV3BaseAssets.tBTC_UNDERLYING, 'tBTC', [uint256(60_00), 16_00, 1_50, 32_50]);
  }
}
