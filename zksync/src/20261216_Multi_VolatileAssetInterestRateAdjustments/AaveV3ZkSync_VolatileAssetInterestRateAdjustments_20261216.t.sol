// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3ZkSync} from 'aave-address-book/AaveV3ZkSync.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/zksync/src/ProtocolV3TestBase.sol';
import {AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216} from './AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216.sol';

/**
 * @dev Test for AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216
 * command: FOUNDRY_PROFILE=zksync forge test --zksync --match-path=zksync/src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216.t.sol -vv
 */
contract AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216_Test is ProtocolV3TestBase {
  AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216 internal proposal;

  function setUp() public override {
    vm.createSelectFork(vm.rpcUrl('zksync'), 73381878);
    proposal = new AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216();

    super.setUp();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3ZkSync_VolatileAssetInterestRateAdjustments_20261216',
      AaveV3ZkSync.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3ZkSync.POOL, address(proposal), updatedAssets);
  }
}
