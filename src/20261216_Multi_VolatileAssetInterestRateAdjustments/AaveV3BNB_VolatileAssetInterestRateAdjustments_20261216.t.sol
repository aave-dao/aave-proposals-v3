// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3BNB, AaveV3BNBAssets} from 'aave-address-book/AaveV3BNB.sol';
import {IPoolDataProvider} from 'aave-address-book/AaveV3.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3BNB_VolatileAssetInterestRateAdjustments_20261216} from './AaveV3BNB_VolatileAssetInterestRateAdjustments_20261216.sol';
import {VolatileAssetRateChecks} from './VolatileAssetRateChecks.sol';

/**
 * @dev Test for AaveV3BNB_VolatileAssetInterestRateAdjustments_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3BNB_VolatileAssetInterestRateAdjustments_20261216.t.sol -vv
 */
contract AaveV3BNB_VolatileAssetInterestRateAdjustments_20261216_Test is
  ProtocolV3TestBase,
  VolatileAssetRateChecks
{
  AaveV3BNB_VolatileAssetInterestRateAdjustments_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('bnb'), 139673406);
    proposal = new AaveV3BNB_VolatileAssetInterestRateAdjustments_20261216();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3BNB_VolatileAssetInterestRateAdjustments_20261216',
      AaveV3BNB.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3BNB.POOL, address(proposal), updatedAssets);
  }

  function _dataProvider() internal pure override returns (IPoolDataProvider) {
    return AaveV3BNB.AAVE_PROTOCOL_DATA_PROVIDER;
  }

  /// @dev expected values are the forum "Current" and "Recommended" columns: [uOptimal, base, slope1, slope2] in bps
  function test_interestRates() public {
    _assertRates(AaveV3BNBAssets.WBNB_UNDERLYING, 'WBNB', [uint256(45_00), 0, 7_00, 300_00]);
    _assertRates(AaveV3BNBAssets.BTCB_UNDERLYING, 'BTCB', [uint256(45_00), 50, 7_00, 300_00]);
    _assertRates(AaveV3BNBAssets.Cake_UNDERLYING, 'Cake', [uint256(45_00), 0, 7_00, 300_00]);

    executePayload(vm, address(proposal));

    _assertRates(AaveV3BNBAssets.WBNB_UNDERLYING, 'WBNB', [uint256(60_00), 6_00, 1_50, 42_50]);
    _assertRates(AaveV3BNBAssets.BTCB_UNDERLYING, 'BTCB', [uint256(60_00), 1_00, 4_00, 45_00]);
    _assertRates(AaveV3BNBAssets.Cake_UNDERLYING, 'Cake', [uint256(35_00), 30_00, 5_00, 65_00]);
  }
}
