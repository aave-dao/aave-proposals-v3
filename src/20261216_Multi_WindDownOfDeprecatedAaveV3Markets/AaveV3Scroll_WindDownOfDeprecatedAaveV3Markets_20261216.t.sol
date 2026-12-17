// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Scroll, AaveV3ScrollAssets} from 'aave-address-book/AaveV3Scroll.sol';
import {GovernanceV3Scroll} from 'aave-address-book/GovernanceV3Scroll.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {WindDownTestBase} from './WindDownTestBase.sol';
import {AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216} from './AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216.sol';

/**
 * @dev Test for AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol -vv
 */
contract AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216_Test is
  ProtocolV3TestBase,
  WindDownTestBase
{
  AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('scroll'), 36796334);
    proposal = new AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216',
      AaveV3Scroll.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](5);
    updatedAssets[0] = AaveV3ScrollAssets.WETH_UNDERLYING;
    updatedAssets[1] = AaveV3ScrollAssets.USDC_UNDERLYING;
    updatedAssets[2] = AaveV3ScrollAssets.wstETH_UNDERLYING;
    updatedAssets[3] = AaveV3ScrollAssets.weETH_UNDERLYING;
    updatedAssets[4] = AaveV3ScrollAssets.SCR_UNDERLYING;
    reserveConfigChangesTest(AaveV3Scroll.POOL, address(proposal), updatedAssets);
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
      asset: AaveV3ScrollAssets.WETH_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[1] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3ScrollAssets.USDC_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[2] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3ScrollAssets.wstETH_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[3] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3ScrollAssets.weETH_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[4] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3ScrollAssets.SCR_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    return borrowUpdates;
  }

  function test_windDown() public {
    Reserve[] memory reserves = new Reserve[](5);
    reserves[0] = Reserve({
      asset: AaveV3ScrollAssets.WETH_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 800,
      sourceBefore: AaveV3ScrollAssets.WETH_ORACLE,
      sourceAfter: proposal.WETH_FIXED_PRICE_ADAPTER(),
      fixedPrice: 136_303_000_000,
      freezes: false
    });
    reserves[1] = Reserve({
      asset: AaveV3ScrollAssets.USDC_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 4_000,
      sourceBefore: AaveV3ScrollAssets.USDC_ORACLE,
      sourceAfter: proposal.USDC_FIXED_PRICE_ADAPTER(),
      fixedPrice: 100_000_000,
      freezes: false
    });
    reserves[2] = Reserve({
      asset: AaveV3ScrollAssets.wstETH_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 8_500,
      sourceBefore: AaveV3ScrollAssets.wstETH_ORACLE,
      sourceAfter: proposal.WSTETH_FIXED_PRICE_ADAPTER(),
      fixedPrice: 170_644_000_000,
      freezes: false
    });
    reserves[3] = Reserve({
      asset: AaveV3ScrollAssets.weETH_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 30_000,
      sourceBefore: AaveV3ScrollAssets.weETH_ORACLE,
      sourceAfter: proposal.WEETH_FIXED_PRICE_ADAPTER(),
      fixedPrice: 151_379_000_000,
      freezes: false
    });
    reserves[4] = Reserve({
      asset: AaveV3ScrollAssets.SCR_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: false,
      baseRateBefore: 0,
      slope2Before: 0,
      sourceBefore: AaveV3ScrollAssets.SCR_ORACLE,
      sourceAfter: address(0),
      // already on a fixed SCR/USD adapter, which the proposal keeps
      fixedPrice: 3_350_000,
      freezes: false
    });
    _checkWindDown(
      AaveV3Scroll.POOL,
      AaveV3Scroll.POOL_ADDRESSES_PROVIDER,
      AaveV3Scroll.AAVE_PROTOCOL_DATA_PROVIDER,
      address(proposal),
      GovernanceV3Scroll.EXECUTOR_LVL_1,
      reserves,
      address(0),
      false
    );
  }

  /// @dev Holds debt and collateral at the fork block
  address internal constant BORROWER = 0x2720e8Dd908bc3FF02dbD046079c0825728Ecaf7;

  /// @dev After execution, with the 4 price sources it replaces revert, as a retired feed may, a current borrower repays and withdraws
  function test_borrowerExits() public {
    _executeAndRetireFeeds(
      AaveV3Scroll.POOL,
      AaveV3Scroll.POOL_ADDRESSES_PROVIDER,
      address(proposal),
      4
    );
    _checkBorrowerExits(AaveV3Scroll.POOL, AaveV3Scroll.AAVE_PROTOCOL_DATA_PROVIDER, BORROWER);
  }

  /// @dev After execution, with the 4 price sources it replaces revert, as a retired feed may, the borrower can be liquidated once undercollateralized
  function test_liquidation() public {
    _executeAndRetireFeeds(
      AaveV3Scroll.POOL,
      AaveV3Scroll.POOL_ADDRESSES_PROVIDER,
      address(proposal),
      4
    );
    _checkLiquidation(
      AaveV3Scroll.POOL,
      AaveV3Scroll.POOL_ADDRESSES_PROVIDER,
      AaveV3Scroll.AAVE_PROTOCOL_DATA_PROVIDER,
      BORROWER
    );
  }
}
