// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Metis, AaveV3MetisAssets} from 'aave-address-book/AaveV3Metis.sol';
import {GovernanceV3Metis} from 'aave-address-book/GovernanceV3Metis.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {WindDownTestBase} from './WindDownTestBase.sol';
import {AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216} from './AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216.sol';

/**
 * @dev Test for AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol -vv
 */
contract AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216_Test is
  ProtocolV3TestBase,
  WindDownTestBase
{
  AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('metis'), 23531093);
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

  function test_windDown() public {
    Reserve[] memory reserves = new Reserve[](5);
    reserves[0] = Reserve({
      asset: AaveV3MetisAssets.mDAI_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 5_000,
      sourceBefore: AaveV3MetisAssets.mDAI_ORACLE,
      sourceAfter: proposal.MDAI_FIXED_PRICE_ADAPTER(),
      fixedPrice: 100_000_000,
      freezes: false
    });
    reserves[1] = Reserve({
      asset: AaveV3MetisAssets.Metis_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: false,
      baseRateBefore: 0,
      slope2Before: 0,
      sourceBefore: AaveV3MetisAssets.Metis_ORACLE,
      sourceAfter: proposal.METIS_FIXED_PRICE_ADAPTER(),
      fixedPrice: 154_400_000,
      freezes: false
    });
    reserves[2] = Reserve({
      asset: AaveV3MetisAssets.mUSDC_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 4_000,
      sourceBefore: AaveV3MetisAssets.mUSDC_ORACLE,
      sourceAfter: proposal.MUSDC_FIXED_PRICE_ADAPTER(),
      fixedPrice: 100_000_000,
      freezes: false
    });
    reserves[3] = Reserve({
      asset: AaveV3MetisAssets.mUSDT_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 4_000,
      sourceBefore: AaveV3MetisAssets.mUSDT_ORACLE,
      sourceAfter: proposal.MUSDT_FIXED_PRICE_ADAPTER(),
      fixedPrice: 100_000_000,
      freezes: false
    });
    reserves[4] = Reserve({
      asset: AaveV3MetisAssets.WETH_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 8_000,
      sourceBefore: AaveV3MetisAssets.WETH_ORACLE,
      sourceAfter: proposal.WETH_FIXED_PRICE_ADAPTER(),
      fixedPrice: 136_701_000_000,
      freezes: false
    });
    _checkWindDown(
      AaveV3Metis.POOL,
      AaveV3Metis.POOL_ADDRESSES_PROVIDER,
      AaveV3Metis.AAVE_PROTOCOL_DATA_PROVIDER,
      address(proposal),
      GovernanceV3Metis.EXECUTOR_LVL_1,
      reserves,
      AaveV3Metis.PRICE_ORACLE_SENTINEL,
      true
    );
  }

  /// @dev Holds debt and collateral at the fork block
  address internal constant BORROWER = 0xbDCEa9D1424C2a74b84e280543B9d9C5F154B11a;

  /// @dev After execution, with the 5 price sources it replaces revert, as a retired feed may, a current borrower repays and withdraws
  function test_borrowerExits() public {
    _executeAndRetireFeeds(
      AaveV3Metis.POOL,
      AaveV3Metis.POOL_ADDRESSES_PROVIDER,
      address(proposal),
      5
    );
    _checkBorrowerExits(AaveV3Metis.POOL, AaveV3Metis.AAVE_PROTOCOL_DATA_PROVIDER, BORROWER);
  }

  /// @dev After execution, with the 5 price sources it replaces revert, as a retired feed may, the borrower can be liquidated once undercollateralized
  function test_liquidation() public {
    _executeAndRetireFeeds(
      AaveV3Metis.POOL,
      AaveV3Metis.POOL_ADDRESSES_PROVIDER,
      address(proposal),
      5
    );
    _checkLiquidation(
      AaveV3Metis.POOL,
      AaveV3Metis.POOL_ADDRESSES_PROVIDER,
      AaveV3Metis.AAVE_PROTOCOL_DATA_PROVIDER,
      BORROWER
    );
  }
}
