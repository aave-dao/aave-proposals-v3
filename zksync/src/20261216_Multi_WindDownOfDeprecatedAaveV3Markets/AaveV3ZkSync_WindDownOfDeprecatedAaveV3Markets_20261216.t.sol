// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3ZkSync, AaveV3ZkSyncAssets} from 'aave-address-book/AaveV3ZkSync.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/zksync/src/ProtocolV3TestBase.sol';
import {AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216} from './AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216.sol';

/**
 * @dev Test for AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216
 * command: FOUNDRY_PROFILE=zksync forge test --zksync --match-path=zksync/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol -vv
 */
contract AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216_Test is ProtocolV3TestBase {
  AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216 internal proposal;

  function setUp() public override {
    vm.createSelectFork(vm.rpcUrl('zksync'), 73380906);
    proposal = new AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216();

    super.setUp();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216',
      AaveV3ZkSync.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](8);
    updatedAssets[0] = AaveV3ZkSyncAssets.USDC_UNDERLYING;
    updatedAssets[1] = AaveV3ZkSyncAssets.USDT_UNDERLYING;
    updatedAssets[2] = AaveV3ZkSyncAssets.WETH_UNDERLYING;
    updatedAssets[3] = AaveV3ZkSyncAssets.wstETH_UNDERLYING;
    updatedAssets[4] = AaveV3ZkSyncAssets.ZK_UNDERLYING;
    updatedAssets[5] = AaveV3ZkSyncAssets.weETH_UNDERLYING;
    updatedAssets[6] = AaveV3ZkSyncAssets.sUSDe_UNDERLYING;
    updatedAssets[7] = AaveV3ZkSyncAssets.wrsETH_UNDERLYING;
    reserveConfigChangesTest(AaveV3ZkSync.POOL, address(proposal), updatedAssets);
  }

  function _expectedBorrowChanges()
    internal
    pure
    override
    returns (IAaveV3ConfigEngine.BorrowUpdate[] memory)
  {
    IAaveV3ConfigEngine.BorrowUpdate[] memory borrowUpdates;
    borrowUpdates = new IAaveV3ConfigEngine.BorrowUpdate[](8);

    borrowUpdates[0] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3ZkSyncAssets.USDC_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[1] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3ZkSyncAssets.USDT_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[2] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3ZkSyncAssets.WETH_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[3] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3ZkSyncAssets.wstETH_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[4] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3ZkSyncAssets.ZK_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[5] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3ZkSyncAssets.weETH_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[6] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3ZkSyncAssets.sUSDe_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[7] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3ZkSyncAssets.wrsETH_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    return borrowUpdates;
  }
}
