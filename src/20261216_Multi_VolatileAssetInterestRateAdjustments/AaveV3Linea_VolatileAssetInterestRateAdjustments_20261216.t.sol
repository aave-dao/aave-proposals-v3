// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Linea} from 'aave-address-book/AaveV3Linea.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Linea_VolatileAssetInterestRateAdjustments_20261216} from './AaveV3Linea_VolatileAssetInterestRateAdjustments_20261216.sol';

/**
 * @dev Test for AaveV3Linea_VolatileAssetInterestRateAdjustments_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Linea_VolatileAssetInterestRateAdjustments_20261216.t.sol -vv
 */
contract AaveV3Linea_VolatileAssetInterestRateAdjustments_20261216_Test is ProtocolV3TestBase {
  AaveV3Linea_VolatileAssetInterestRateAdjustments_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('linea'), 32908661);
    proposal = new AaveV3Linea_VolatileAssetInterestRateAdjustments_20261216();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Linea_VolatileAssetInterestRateAdjustments_20261216',
      AaveV3Linea.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Linea.POOL, address(proposal), updatedAssets);
  }
}
