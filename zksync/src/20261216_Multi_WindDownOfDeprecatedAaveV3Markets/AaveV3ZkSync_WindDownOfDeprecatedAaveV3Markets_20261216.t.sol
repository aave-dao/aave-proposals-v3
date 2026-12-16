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
contract AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216_Test is WindDownTestBase {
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

  function test_windDown() public {
    Reserve[] memory reserves = new Reserve[](8);
    reserves[0] = Reserve({
      asset: AaveV3ZkSyncAssets.USDC_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 4_000,
      sourceBefore: AaveV3ZkSyncAssets.USDC_ORACLE,
      sourceAfter: proposal.USDC_FIXED_PRICE_ADAPTER(),
      fixedPrice: 100_000_000,
      freezes: false
    });
    reserves[1] = Reserve({
      asset: AaveV3ZkSyncAssets.USDT_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 4_000,
      sourceBefore: AaveV3ZkSyncAssets.USDT_ORACLE,
      sourceAfter: proposal.USDT_FIXED_PRICE_ADAPTER(),
      fixedPrice: 100_000_000,
      freezes: false
    });
    reserves[2] = Reserve({
      asset: AaveV3ZkSyncAssets.WETH_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 8_000,
      sourceBefore: AaveV3ZkSyncAssets.WETH_ORACLE,
      sourceAfter: proposal.WETH_FIXED_PRICE_ADAPTER(),
      fixedPrice: 136_967_000_000,
      freezes: false
    });
    reserves[3] = Reserve({
      asset: AaveV3ZkSyncAssets.wstETH_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 8_500,
      sourceBefore: AaveV3ZkSyncAssets.wstETH_ORACLE,
      sourceAfter: proposal.WSTETH_FIXED_PRICE_ADAPTER(),
      fixedPrice: 171_476_000_000,
      freezes: false
    });
    reserves[4] = Reserve({
      asset: AaveV3ZkSyncAssets.ZK_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 30_000,
      sourceBefore: AaveV3ZkSyncAssets.ZK_ORACLE,
      sourceAfter: proposal.ZK_FIXED_PRICE_ADAPTER(),
      fixedPrice: 549_800,
      freezes: false
    });
    reserves[5] = Reserve({
      asset: AaveV3ZkSyncAssets.weETH_UNDERLYING,
      reserveFactorBefore: 4_500,
      ratesChange: true,
      baseRateBefore: 0,
      slope2Before: 30_000,
      sourceBefore: AaveV3ZkSyncAssets.weETH_ORACLE,
      sourceAfter: proposal.WEETH_FIXED_PRICE_ADAPTER(),
      fixedPrice: 152_115_000_000,
      freezes: false
    });
    reserves[6] = Reserve({
      asset: AaveV3ZkSyncAssets.sUSDe_UNDERLYING,
      reserveFactorBefore: 2_000,
      ratesChange: true,
      baseRateBefore: 0,
      slope2Before: 7_500,
      sourceBefore: AaveV3ZkSyncAssets.sUSDe_ORACLE,
      sourceAfter: proposal.SUSDE_FIXED_PRICE_ADAPTER(),
      fixedPrice: 126_360_000,
      freezes: false
    });
    reserves[7] = Reserve({
      asset: AaveV3ZkSyncAssets.wrsETH_UNDERLYING,
      reserveFactorBefore: 1_000,
      ratesChange: true,
      baseRateBefore: 0,
      slope2Before: 30_000,
      sourceBefore: AaveV3ZkSyncAssets.wrsETH_ORACLE,
      sourceAfter: proposal.WRSETH_FIXED_PRICE_ADAPTER(),
      fixedPrice: 148_848_000_000,
      freezes: false
    });
    _checkWindDown(
      AaveV3ZkSync.POOL,
      AaveV3ZkSync.POOL_ADDRESSES_PROVIDER,
      AaveV3ZkSync.AAVE_PROTOCOL_DATA_PROVIDER,
      address(proposal),
      reserves,
      address(0),
      false
    );
  }
}
