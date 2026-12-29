// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Soneium, AaveV3SoneiumAssets} from 'aave-address-book/AaveV3Soneium.sol';
import {GovernanceV3Soneium} from 'aave-address-book/GovernanceV3Soneium.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {WindDownTestBase} from './WindDownTestBase.sol';
import {AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216} from './AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216.sol';

/**
 * @dev Test for AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol -vv
 */
contract AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216_Test is
  ProtocolV3TestBase,
  WindDownTestBase
{
  AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('soneium'), 32142093);
    proposal = new AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216',
      AaveV3Soneium.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](3);
    updatedAssets[0] = AaveV3SoneiumAssets.WETH_UNDERLYING;
    updatedAssets[1] = AaveV3SoneiumAssets.USDCe_UNDERLYING;
    updatedAssets[2] = AaveV3SoneiumAssets.USDT_UNDERLYING;
    reserveConfigChangesTest(AaveV3Soneium.POOL, address(proposal), updatedAssets);
  }

  function _expectedBorrowChanges()
    internal
    pure
    override
    returns (IAaveV3ConfigEngine.BorrowUpdate[] memory)
  {
    IAaveV3ConfigEngine.BorrowUpdate[] memory borrowUpdates;
    borrowUpdates = new IAaveV3ConfigEngine.BorrowUpdate[](3);

    borrowUpdates[0] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3SoneiumAssets.WETH_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[1] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3SoneiumAssets.USDCe_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[2] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3SoneiumAssets.USDT_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    return borrowUpdates;
  }

  function test_windDown() public {
    Reserve[] memory reserves = new Reserve[](3);
    reserves[0] = Reserve({
      asset: AaveV3SoneiumAssets.WETH_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 8_000,
      sourceBefore: AaveV3SoneiumAssets.WETH_ORACLE,
      sourceAfter: proposal.WETH_FIXED_PRICE_ADAPTER(),
      fixedPrice: 136_880_000_000,
      freezes: false
    });
    reserves[1] = Reserve({
      asset: AaveV3SoneiumAssets.USDCe_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 4_000,
      sourceBefore: AaveV3SoneiumAssets.USDCe_ORACLE,
      sourceAfter: proposal.USDCE_FIXED_PRICE_ADAPTER(),
      fixedPrice: 100_000_000,
      freezes: false
    });
    reserves[2] = Reserve({
      asset: AaveV3SoneiumAssets.USDT_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 4_000,
      sourceBefore: AaveV3SoneiumAssets.USDT_ORACLE,
      sourceAfter: proposal.USDT_FIXED_PRICE_ADAPTER(),
      fixedPrice: 100_000_000,
      freezes: false
    });
    _checkWindDown(
      AaveV3Soneium.POOL,
      AaveV3Soneium.POOL_ADDRESSES_PROVIDER,
      AaveV3Soneium.AAVE_PROTOCOL_DATA_PROVIDER,
      address(proposal),
      GovernanceV3Soneium.EXECUTOR_LVL_1,
      reserves,
      AaveV3Soneium.PRICE_ORACLE_SENTINEL,
      true
    );
  }

  /// @dev Holds debt and collateral at the fork block
  address internal constant BORROWER = 0x07cb658679F280F5163664630Ba76Bc23E4aa51D;

  /// @dev After execution, with the 3 price sources it replaces revert, as a retired feed may, a current borrower repays and withdraws
  function test_borrowerExits() public {
    _executeAndRetireFeeds(
      AaveV3Soneium.POOL,
      AaveV3Soneium.POOL_ADDRESSES_PROVIDER,
      address(proposal),
      3
    );
    _checkBorrowerExits(AaveV3Soneium.POOL, AaveV3Soneium.AAVE_PROTOCOL_DATA_PROVIDER, BORROWER);
  }

  /// @dev After execution, with the 3 price sources it replaces revert, as a retired feed may, the borrower can be liquidated once undercollateralized
  function test_liquidation() public {
    _executeAndRetireFeeds(
      AaveV3Soneium.POOL,
      AaveV3Soneium.POOL_ADDRESSES_PROVIDER,
      address(proposal),
      3
    );
    _checkLiquidation(
      AaveV3Soneium.POOL,
      AaveV3Soneium.POOL_ADDRESSES_PROVIDER,
      AaveV3Soneium.AAVE_PROTOCOL_DATA_PROVIDER,
      BORROWER
    );
  }
}
