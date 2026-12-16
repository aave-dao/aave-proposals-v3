// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Metis, AaveV3MetisAssets} from 'aave-address-book/AaveV3Metis.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216} from './AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216.sol';

/**
 * @dev Test for AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol -vv
 */
contract AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216_Test is ProtocolV3TestBase {
  AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('metis'), 23530783);
    proposal = new AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216',
      AaveV3Metis.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](5);
    updatedAssets[0] = AaveV3MetisAssets.mDAI_UNDERLYING;
    updatedAssets[1] = AaveV3MetisAssets.Metis_UNDERLYING;
    updatedAssets[2] = AaveV3MetisAssets.mUSDC_UNDERLYING;
    updatedAssets[3] = AaveV3MetisAssets.mUSDT_UNDERLYING;
    updatedAssets[4] = AaveV3MetisAssets.WETH_UNDERLYING;
    reserveConfigChangesTest(AaveV3Metis.POOL, address(proposal), updatedAssets);
  }

  function _expectedBorrowChanges()
    internal
    pure
    override
    returns (IAaveV3ConfigEngine.BorrowUpdate[] memory)
  {
    IAaveV3ConfigEngine.BorrowUpdate[] memory borrowUpdates;
    borrowUpdates = new IAaveV3ConfigEngine.BorrowUpdate[](5);

    borrowUpdates[0] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3MetisAssets.mDAI_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[1] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3MetisAssets.Metis_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[2] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3MetisAssets.mUSDC_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[3] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3MetisAssets.mUSDT_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[4] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3MetisAssets.WETH_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    return borrowUpdates;
  }
}
