// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3ZkSync, AaveV3ZkSyncAssets} from 'aave-address-book/AaveV3ZkSync.sol';
import {IPoolDataProvider} from 'aave-address-book/AaveV3.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/zksync/src/ProtocolV3TestBase.sol';
import {AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216} from './AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216.sol';
import {VolatileAssetRateChecks} from '../../../src/20261216_Multi_VolatileAssetInterestRateAdjustments/VolatileAssetRateChecks.sol';

/**
 * @dev Test for AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216
 * command: FOUNDRY_PROFILE=zksync forge test --zksync --match-path=zksync/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216.t.sol -vv
 */
contract AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216_Test is
  ProtocolV3TestBase,
  VolatileAssetRateChecks
{
  AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216 internal proposal;

  function setUp() public override {
    vm.createSelectFork(vm.rpcUrl('zksync'), 73381878);
    proposal = new AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216();

    super.setUp();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   */
  function test_defaultProposalExecution() public {
    // e2e off: every reserve is frozen, so the e2e collateral picker finds nothing to supply
    defaultTest({
      reportName: 'AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216',
      pool: AaveV3ZkSync.POOL,
      payload: address(proposal),
      runE2E: false,
      runSeatbelt: false
    });
  }

  function _dataProvider() internal pure override returns (IPoolDataProvider) {
    return AaveV3ZkSync.AAVE_PROTOCOL_DATA_PROVIDER;
  }

  /// @dev expected values are the forum "Current" and "Recommended" columns: [uOptimal, base, slope1, slope2] in bps
  function test_interestRates() public {
    _assertRates(AaveV3ZkSyncAssets.ZK_UNDERLYING, 'ZK', [uint256(45_00), 5_00, 9_00, 300_00]);

    executePayload(vm, address(proposal));

    _assertRates(AaveV3ZkSyncAssets.ZK_UNDERLYING, 'ZK', [uint256(35_00), 30_00, 5_00, 65_00]);
  }
}
