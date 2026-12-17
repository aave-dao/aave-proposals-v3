// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3ZkSync, AaveV3ZkSyncAssets} from 'aave-address-book/AaveV3ZkSync.sol';
import {GovernanceV3ZkSync} from 'aave-address-book/GovernanceV3ZkSync.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/zksync/src/ProtocolV3TestBase.sol';
import {WindDownTestBase} from '../../../src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/WindDownTestBase.sol';
import {AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216} from './AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216.sol';

/**
 * @dev Test for AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216
 * command: FOUNDRY_PROFILE=zksync forge test --zksync --match-path=zksync/src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol -vv
 */
contract AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216_Test is
  ProtocolV3TestBase,
  WindDownTestBase
{
  AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216 internal proposal;

  function setUp() public override {
    vm.createSelectFork(vm.rpcUrl('zksync'), 73381664);
    proposal = new AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216();

    super.setUp();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   */
  function test_defaultProposalExecution() public {
    // e2e off: every reserve is frozen, so the e2e collateral picker finds nothing to supply
    defaultTest({
      reportName: 'AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216',
      pool: AaveV3ZkSync.POOL,
      payload: address(proposal),
      runE2E: false,
      runSeatbelt: false
    });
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
      ratesChange: false,
      baseRateBefore: 0,
      slope2Before: 0,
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
      GovernanceV3ZkSync.EXECUTOR_LVL_1,
      reserves,
      address(0),
      false
    );
  }

  /// @dev Holds debt and collateral at the fork block
  address internal constant BORROWER = 0x2A7051d7CBbEF7B6889f8e14774020b1653b94C1;

  /// @dev After execution, with the 8 price sources it replaces revert, as a retired feed may, a current borrower repays and withdraws
  function test_borrowerExits() public {
    _executeAndRetireFeeds(
      AaveV3ZkSync.POOL,
      AaveV3ZkSync.POOL_ADDRESSES_PROVIDER,
      address(proposal),
      8
    );
    _checkBorrowerExits(AaveV3ZkSync.POOL, AaveV3ZkSync.AAVE_PROTOCOL_DATA_PROVIDER, BORROWER);
  }

  /// @dev After execution, with the 8 price sources it replaces revert, as a retired feed may, the borrower can be liquidated once undercollateralized
  function test_liquidation() public {
    _executeAndRetireFeeds(
      AaveV3ZkSync.POOL,
      AaveV3ZkSync.POOL_ADDRESSES_PROVIDER,
      address(proposal),
      8
    );
    _checkLiquidation(
      AaveV3ZkSync.POOL,
      AaveV3ZkSync.POOL_ADDRESSES_PROVIDER,
      AaveV3ZkSync.AAVE_PROTOCOL_DATA_PROVIDER,
      BORROWER
    );
  }
}
