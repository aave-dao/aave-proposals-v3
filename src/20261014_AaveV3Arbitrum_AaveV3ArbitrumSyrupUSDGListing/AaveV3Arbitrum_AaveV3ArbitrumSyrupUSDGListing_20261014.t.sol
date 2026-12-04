// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {AaveV3Arbitrum, AaveV3ArbitrumAssets} from 'aave-address-book/AaveV3Arbitrum.sol';
import {ChainlinkArbitrum} from 'aave-address-book/ChainlinkArbitrum.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IERC20Metadata} from 'openzeppelin-contracts/contracts/token/ERC20/extensions/IERC20Metadata.sol';
import {DataTypes} from 'aave-v3-origin/contracts/protocol/libraries/types/DataTypes.sol';
import {IDefaultInterestRateStrategyV2} from 'aave-v3-origin/contracts/interfaces/IDefaultInterestRateStrategyV2.sol';
import {Errors} from 'aave-v3-origin/contracts/protocol/libraries/helpers/Errors.sol';
import {PercentageMath} from 'aave-v3-origin/contracts/protocol/libraries/math/PercentageMath.sol';
import {WadRayMath} from 'aave-v3-origin/contracts/protocol/libraries/math/WadRayMath.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ExpectedListing} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008} from '../20261008_AaveV3Arbitrum_AaveV3ArbitrumUSDGListing/AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008.sol';
import {AaveV3Arbitrum_CapsRateLimiterActivation_20261126} from '../20261126_AaveV3Arbitrum_CapsRateLimiterActivation/AaveV3Arbitrum_CapsRateLimiterActivation_20261126.sol';
import {ICapsRangeValidationModule as IRvm} from '../interfaces/ICapsRangeValidationModule.sol';
import {MiscArbitrum} from 'aave-address-book/MiscArbitrum.sol';
import {GovernanceV3Arbitrum} from 'aave-address-book/GovernanceV3Arbitrum.sol';
import {AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014} from './AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014.sol';
import {IPriceCapAdapter} from '../interfaces/IPriceCapAdapter.sol';
import {IPriceCapAdapterStable} from '../interfaces/IPriceCapAdapterStable.sol';

/**
 * @dev Test for AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261014_AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing/AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014.t.sol -vv
 */
contract AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014_Test is ProtocolV3TestBase {
  uint256 internal constant FORK_BLOCK = 529503945;
  uint256 internal constant BPS_TO_RAY = WadRayMath.RAY / PercentageMath.PERCENTAGE_FACTOR;

  string internal constant EXPECTED_EMODE_LABEL = 'syrupUSDG__Stablecoins';
  // https://arbiscan.io/address/0xE1B0dC5A21b10f1634fBfbE9976fBA2Ee2e1c762
  address internal constant EXPECTED_ASSET = 0xE1B0dC5A21b10f1634fBfbE9976fBA2Ee2e1c762;
  string internal constant EXPECTED_SYMBOL = 'syrupUSDG';
  uint256 internal constant EXPECTED_DECIMALS = 6;
  uint256 internal constant EXPECTED_SEED_AMOUNT = 150e6;
  uint256 internal constant EXPECTED_SUPPLY_CAP = 20_000_000;
  uint256 internal constant EXPECTED_BORROW_CAP = 1;
  uint256 internal constant EXPECTED_RESERVE_FACTOR = 50_00;
  uint256 internal constant EXPECTED_LIQ_PROTOCOL_FEE = 10_00;
  uint256 internal constant EXPECTED_OPTIMAL_USAGE_RATIO = 45_00;
  uint256 internal constant EXPECTED_BASE_BORROW_RATE = 0;
  uint256 internal constant EXPECTED_SLOPE_1 = 10_00;
  uint256 internal constant EXPECTED_SLOPE_2 = 300_00;
  uint256 internal constant EXPECTED_EMODE_LTV = 90_00;
  uint256 internal constant EXPECTED_EMODE_LT = 92_00;
  uint256 internal constant EXPECTED_EMODE_LB = 4_00;
  uint256 internal constant EXPECTED_EXISTING_EMODE_COUNT = 10;

  // https://arbiscan.io/address/0x1cCb178FDC1e2D4016BD423a5d48226835D2AfB6
  address internal constant EXPECTED_PRICE_FEED = 0x1cCb178FDC1e2D4016BD423a5d48226835D2AfB6;
  // https://arbiscan.io/address/0xf6bDD632625425cE368Bb19Af5A01C3C0344EB1D
  address internal constant EXPECTED_BASE_FEED = 0xf6bDD632625425cE368Bb19Af5A01C3C0344EB1D;
  // https://arbiscan.io/address/0x6b1aBf37cFB16deedD27D7C23168e7dF4feD8AFF
  address internal constant EXPECTED_RATIO_PROVIDER = 0x6b1aBf37cFB16deedD27D7C23168e7dF4feD8AFF;
  string internal constant EXPECTED_ORACLE_DESCRIPTION = 'Capped SyrupUSDG / USDG / USD';
  uint256 internal constant EXPECTED_ORACLE_DECIMALS = 8;
  uint256 internal constant EXPECTED_MIN_SNAPSHOT_DELAY = 7 days;
  uint256 internal constant EXPECTED_MAX_YEARLY_GROWTH_PERCENT = 8_45;
  uint256 internal constant EXPECTED_SNAPSHOT_RATIO = 1_019635407322790450;
  uint256 internal constant EXPECTED_SNAPSHOT_TIMESTAMP = 1795104631;
  int256 internal constant EXPECTED_USDG_PRICE_CAP = 1.04e8;
  uint256 internal constant EXPECTED_MIN_PRICE_BPS = 102_00;
  uint256 internal constant EXPECTED_MAX_PRICE_BPS = 103_00;

  AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('arbitrum'), FORK_BLOCK);

    // the caps activation must execute first, it is merged upstream as aave-dao/aave-proposals-v3#1267
    GovV3Helpers.executePayload(
      vm,
      address(new AaveV3Arbitrum_CapsRateLimiterActivation_20261126())
    );

    // the syrupUSDG eMode lists USDG as borrowable, so the USDG listing payload executes first
    AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008 usdgListing = new AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008();
    GovV3Helpers.executePayload(vm, address(usdgListing));

    proposal = new AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014',
      AaveV3Arbitrum.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Arbitrum.POOL, address(proposal), updatedAssets);
  }

  function test_revertsIfUSDGListingNotExecuted() public {
    // fork a clean state where the USDG listing payload has not run yet
    vm.createSelectFork(vm.rpcUrl('arbitrum'), FORK_BLOCK);
    AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014 syrupListing = new AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014();

    vm.expectRevert(bytes('USDG_LISTING_NOT_EXECUTED'));
    syrupListing.execute();
  }

  function test_capsEntry() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    IRvm rvm = IRvm(MiscArbitrum.LLAMARISK_CAPS_RANGE_VALIDATION_MODULE);
    IRvm.KeyState memory state = rvm.getKeyState(EXPECTED_ASSET, IRvm.CapKind.BORROW);
    assertEq(state.maxCap, 1);
    assertEq(state.maxHeadroom, 14_684_466);
    assertEq(state.alphaBps, 1000);
    assertEq(state.cutBandBps, 1000);

    address[] memory reserves = AaveV3Arbitrum.POOL.getReservesList();
    for (uint256 i; i < reserves.length; i++) {
      assertTrue(
        rvm.getKeyState(reserves[i], IRvm.CapKind.BORROW).maxCap != 0,
        'reserve without caps entry'
      );
    }
  }

  function test_revertsIfCapsActivationNotExecuted() public {
    // fork a clean state with only the USDG listing executed, so only the caps guard can trip
    vm.createSelectFork(vm.rpcUrl('arbitrum'), FORK_BLOCK);
    GovV3Helpers.executePayload(
      vm,
      address(new AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008())
    );
    AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014 syrupListing = new AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014();

    vm.expectRevert(bytes('CAPS_ACTIVATION_NOT_EXECUTED'));
    syrupListing.execute();
  }

  /// @dev Bounds below the entry's 10% buffer share would make the module reject the entry.
  function test_revertsIfCapsBoundsBelowEntry() public {
    IRvm rvm = IRvm(MiscArbitrum.LLAMARISK_CAPS_RANGE_VALIDATION_MODULE);
    IRvm.Bounds memory bounds = rvm.getBounds(IRvm.CapKind.BORROW);
    bounds.alphaBpsLimit = 5_00;
    vm.prank(GovernanceV3Arbitrum.EXECUTOR_LVL_1);
    rvm.setBounds(IRvm.CapKind.BORROW, bounds);

    vm.expectRevert(bytes('CAPS_ACTIVATION_NOT_EXECUTED'));
    proposal.execute();
  }

  /// @dev Through the executor the inner reason is lost, so this checks the outcome: the listing fails and
  ///      syrupUSDG stays unlisted while the caps activation has not executed.
  function test_listingFailsThroughExecutorWithoutCapsActivation() public {
    vm.createSelectFork(vm.rpcUrl('arbitrum'), FORK_BLOCK);
    GovV3Helpers.executePayload(
      vm,
      address(new AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008())
    );
    address syrupListing = address(new AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014());

    vm.expectRevert();
    this.executeExternally(syrupListing);
    assertEq(AaveV3Arbitrum.POOL.getReserveAToken(EXPECTED_ASSET), address(0), 'syrupUSDG listed');
  }

  function executeExternally(address payload) external {
    GovV3Helpers.executePayload(vm, payload);
  }

  function test_dustBinHasSyrupUSDGFunds() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    address aTokenAddress = AaveV3Arbitrum.POOL.getReserveAToken(EXPECTED_ASSET);
    assertGe(
      IERC20(aTokenAddress).balanceOf(AaveV3Arbitrum.DUST_BIN),
      EXPECTED_SEED_AMOUNT,
      'dust bin should hold at least the seeded asyrupUSDG amount'
    );
  }

  function test_liquidationProtocolFee() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    assertEq(
      AaveV3Arbitrum.AAVE_PROTOCOL_DATA_PROVIDER.getLiquidationProtocolFee(EXPECTED_ASSET),
      EXPECTED_LIQ_PROTOCOL_FEE
    );
  }

  function test_priceFeed() public {
    assertEq(
      proposal.syrupUSDG_PRICE_FEED(),
      EXPECTED_PRICE_FEED,
      'payload price feed constant should match the AIP'
    );
    GovV3Helpers.executePayload(vm, address(proposal));
    assertEq(
      AaveV3Arbitrum.ORACLE.getSourceOfAsset(EXPECTED_ASSET),
      EXPECTED_PRICE_FEED,
      'oracle source should be the AIP price feed'
    );

    IPriceCapAdapter adapter = IPriceCapAdapter(EXPECTED_PRICE_FEED);
    assertEq(adapter.description(), EXPECTED_ORACLE_DESCRIPTION);
    assertEq(address(adapter.ACL_MANAGER()), address(AaveV3Arbitrum.ACL_MANAGER));
    assertEq(address(adapter.BASE_TO_USD_AGGREGATOR()), EXPECTED_BASE_FEED);
    assertEq(AaveV3Arbitrum.ORACLE.getSourceOfAsset(proposal.USDG()), EXPECTED_BASE_FEED);
    assertEq(adapter.RATIO_PROVIDER(), EXPECTED_RATIO_PROVIDER);
    assertEq(adapter.decimals(), EXPECTED_ORACLE_DECIMALS);
    assertEq(adapter.MINIMUM_SNAPSHOT_DELAY(), EXPECTED_MIN_SNAPSHOT_DELAY);
    assertEq(adapter.getMaxYearlyGrowthRatePercent(), EXPECTED_MAX_YEARLY_GROWTH_PERCENT);
    assertEq(adapter.getSnapshotRatio(), EXPECTED_SNAPSHOT_RATIO);
    assertEq(adapter.getSnapshotTimestamp(), EXPECTED_SNAPSHOT_TIMESTAMP);
    assertFalse(adapter.isCapped());

    IPriceCapAdapterStable baseFeed = IPriceCapAdapterStable(EXPECTED_BASE_FEED);
    assertEq(baseFeed.getPriceCap(), EXPECTED_USDG_PRICE_CAP, 'USDG price cap');
    assertEq(baseFeed.ASSET_TO_USD_AGGREGATOR(), ChainlinkArbitrum.USDG__USD);

    uint256 price = AaveV3Arbitrum.ORACLE.getAssetPrice(EXPECTED_ASSET);
    uint256 par = AaveV3Arbitrum.ORACLE.BASE_CURRENCY_UNIT();
    assertGe(
      price,
      PercentageMath.percentMul(par, EXPECTED_MIN_PRICE_BPS),
      'syrupUSDG price is implausibly low'
    );
    assertLe(
      price,
      PercentageMath.percentMul(par, EXPECTED_MAX_PRICE_BPS),
      'syrupUSDG price is implausibly high'
    );
  }

  function test_rates() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    _validateInterestRateStrategy(
      EXPECTED_ASSET,
      AaveV3Arbitrum.POOL.getReserveData(EXPECTED_ASSET).interestRateStrategyAddress,
      AaveV3Arbitrum.POOL.RESERVE_INTEREST_RATE_STRATEGY(),
      IDefaultInterestRateStrategyV2.InterestRateDataRay({
        optimalUsageRatio: EXPECTED_OPTIMAL_USAGE_RATIO * BPS_TO_RAY,
        baseVariableBorrowRate: EXPECTED_BASE_BORROW_RATE * BPS_TO_RAY,
        variableRateSlope1: EXPECTED_SLOPE_1 * BPS_TO_RAY,
        variableRateSlope2: EXPECTED_SLOPE_2 * BPS_TO_RAY
      })
    );
  }

  function _expectedListings() internal pure override returns (ExpectedListing[] memory listings) {
    listings = new ExpectedListing[](1);

    listings[0] = ExpectedListing({
      listing: IAaveV3ConfigEngine.Listing({
        asset: EXPECTED_ASSET,
        assetSymbol: EXPECTED_SYMBOL,
        priceFeed: EXPECTED_PRICE_FEED,
        enabledToBorrow: EngineFlags.DISABLED,
        flashloanable: EngineFlags.ENABLED,
        ltv: 0,
        liqThreshold: 0,
        liqBonus: 0,
        reserveFactor: EXPECTED_RESERVE_FACTOR,
        supplyCap: EXPECTED_SUPPLY_CAP,
        borrowCap: EXPECTED_BORROW_CAP,
        liqProtocolFee: EXPECTED_LIQ_PROTOCOL_FEE,
        rateStrategyParams: IAaveV3ConfigEngine.InterestRateInputData({
          optimalUsageRatio: EXPECTED_OPTIMAL_USAGE_RATIO,
          baseVariableBorrowRate: EXPECTED_BASE_BORROW_RATE,
          variableRateSlope1: EXPECTED_SLOPE_1,
          variableRateSlope2: EXPECTED_SLOPE_2
        })
      }),
      decimals: EXPECTED_DECIMALS
    });
  }

  function _expectedBorrowables() internal view returns (address[] memory borrowables) {
    borrowables = new address[](4);
    borrowables[0] = AaveV3ArbitrumAssets.USDCn_UNDERLYING;
    borrowables[1] = AaveV3ArbitrumAssets.USDT_UNDERLYING;
    borrowables[2] = AaveV3ArbitrumAssets.GHO_UNDERLYING;
    borrowables[3] = proposal.USDG();
  }

  function test_eModeConfiguration() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    uint8 eModeId = _findEModeCategoryId(EXPECTED_EMODE_LABEL);
    address[] memory collaterals = new address[](1);
    collaterals[0] = EXPECTED_ASSET;
    _validateEmodeCategory(
      AaveV3Arbitrum.POOL_ADDRESSES_PROVIDER,
      eModeId,
      DataTypes.EModeCategory({
        ltv: uint16(EXPECTED_EMODE_LTV),
        liquidationThreshold: uint16(EXPECTED_EMODE_LT),
        liquidationBonus: uint16(PercentageMath.PERCENTAGE_FACTOR + EXPECTED_EMODE_LB),
        collateralBitmap: _toBitmap(collaterals),
        isolated: false,
        label: EXPECTED_EMODE_LABEL,
        borrowableBitmap: _toBitmap(_expectedBorrowables()),
        ltvzeroBitmap: 0
      })
    );
    assertFalse(AaveV3Arbitrum.POOL.getIsEModeCategoryIsolated(eModeId));
    assertEq(AaveV3Arbitrum.POOL.getEModeCategoryLtvzeroBitmap(eModeId), 0);
  }

  function test_existingEModesUnchanged() public {
    EModeSnapshot[] memory before_ = _snapshotAllEModes();
    assertEq(before_.length, EXPECTED_EXISTING_EMODE_COUNT);

    GovV3Helpers.executePayload(vm, address(proposal));

    for (uint256 i = 0; i < before_.length; i++) {
      _assertEModeParamsAndCollateralUnchanged(before_[i]);
      assertEq(
        AaveV3Arbitrum.POOL.getEModeCategoryBorrowableBitmap(before_[i].id),
        before_[i].borrowableBitmap,
        'borrowable bitmap should not change'
      );
      assertEq(
        AaveV3Arbitrum.POOL.getEModeCategoryLtvzeroBitmap(before_[i].id),
        before_[i].ltvzeroBitmap,
        'ltvzero bitmap should not change'
      );
    }
    assertEq(_snapshotAllEModes().length, before_.length + 1, 'only one eMode should be created');
  }

  function test_eMode_supplyAndBorrow() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    address[] memory borrowables = _expectedBorrowables();
    for (uint256 i = 0; i < borrowables.length; i++) {
      _supplyAndBorrowInEMode(EXPECTED_EMODE_LABEL, EXPECTED_ASSET, borrowables[i]);
    }
  }

  function test_syrupUSDGBorrowWithoutEModeReverts() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address user = makeAddr('borrowSyrupUSDGUser');
    uint256 supplyAmount = 1_000 *
      10 ** IERC20Metadata(AaveV3ArbitrumAssets.USDCn_UNDERLYING).decimals();
    deal(AaveV3ArbitrumAssets.USDCn_UNDERLYING, user, supplyAmount);

    vm.startPrank(user);
    IERC20(AaveV3ArbitrumAssets.USDCn_UNDERLYING).approve(
      address(AaveV3Arbitrum.POOL),
      supplyAmount
    );
    AaveV3Arbitrum.POOL.supply(AaveV3ArbitrumAssets.USDCn_UNDERLYING, supplyAmount, user, 0);

    vm.expectRevert(abi.encodeWithSelector(Errors.BorrowingNotEnabled.selector));
    AaveV3Arbitrum.POOL.borrow(EXPECTED_ASSET, 1, 2, 0, user);
    vm.stopPrank();
  }

  function test_syrupUSDGBorrowInEModeReverts() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address user = makeAddr('borrowSyrupUSDGInEModeUser');
    uint256 supplyAmount = 1_000 * 10 ** IERC20Metadata(EXPECTED_ASSET).decimals();
    deal(EXPECTED_ASSET, user, supplyAmount);

    vm.startPrank(user);
    AaveV3Arbitrum.POOL.setUserEMode(_findEModeCategoryId(EXPECTED_EMODE_LABEL));
    IERC20(EXPECTED_ASSET).approve(address(AaveV3Arbitrum.POOL), supplyAmount);
    AaveV3Arbitrum.POOL.supply(EXPECTED_ASSET, supplyAmount, user, 0);

    vm.expectRevert(abi.encodeWithSelector(Errors.NotBorrowableInEMode.selector));
    AaveV3Arbitrum.POOL.borrow(EXPECTED_ASSET, 1, 2, 0, user);
    vm.stopPrank();
  }

  function test_syrupUSDGCollateralOutsideEModeHasNoBorrowPower() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address user = makeAddr('borrowWithoutEModeUser');
    uint256 supplyAmount = 1_000 * 10 ** IERC20Metadata(EXPECTED_ASSET).decimals();
    deal(EXPECTED_ASSET, user, supplyAmount);

    vm.startPrank(user);
    IERC20(EXPECTED_ASSET).approve(address(AaveV3Arbitrum.POOL), supplyAmount);
    AaveV3Arbitrum.POOL.supply(EXPECTED_ASSET, supplyAmount, user, 0);

    (, , uint256 availableBorrowsBase, , uint256 ltv, ) = AaveV3Arbitrum.POOL.getUserAccountData(
      user
    );
    assertEq(ltv, 0, 'ltv should be 0 outside the eMode');
    assertEq(availableBorrowsBase, 0, 'no borrow power outside the eMode');

    vm.expectRevert(abi.encodeWithSelector(Errors.LtvValidationFailed.selector));
    AaveV3Arbitrum.POOL.borrow(AaveV3ArbitrumAssets.USDCn_UNDERLYING, 1, 2, 0, user);
    vm.stopPrank();
  }

  struct EModeSnapshot {
    uint8 id;
    string label;
    DataTypes.CollateralConfig collateralConfig;
    bool isolated;
    uint128 collateralBitmap;
    uint128 borrowableBitmap;
    uint128 ltvzeroBitmap;
  }

  function _snapshotEMode(uint8 id) internal view returns (EModeSnapshot memory snap) {
    snap.id = id;
    snap.label = AaveV3Arbitrum.POOL.getEModeCategoryLabel(id);
    snap.collateralConfig = AaveV3Arbitrum.POOL.getEModeCategoryCollateralConfig(id);
    snap.isolated = AaveV3Arbitrum.POOL.getIsEModeCategoryIsolated(id);
    snap.collateralBitmap = AaveV3Arbitrum.POOL.getEModeCategoryCollateralBitmap(id);
    snap.borrowableBitmap = AaveV3Arbitrum.POOL.getEModeCategoryBorrowableBitmap(id);
    snap.ltvzeroBitmap = AaveV3Arbitrum.POOL.getEModeCategoryLtvzeroBitmap(id);
  }

  function _snapshotAllEModes() internal view returns (EModeSnapshot[] memory snaps) {
    uint256 count;
    for (uint8 i = 1; i < 255; i++) {
      if (bytes(AaveV3Arbitrum.POOL.getEModeCategoryLabel(i)).length != 0) count++;
    }
    snaps = new EModeSnapshot[](count);
    uint256 index;
    for (uint8 i = 1; i < 255; i++) {
      if (bytes(AaveV3Arbitrum.POOL.getEModeCategoryLabel(i)).length != 0) {
        snaps[index++] = _snapshotEMode(i);
      }
    }
  }

  function _assertEModeParamsAndCollateralUnchanged(EModeSnapshot memory snap) internal view {
    assertEq(AaveV3Arbitrum.POOL.getEModeCategoryLabel(snap.id), snap.label);
    _assertEModeCollateralConfig({
      id: snap.id,
      ltv: snap.collateralConfig.ltv,
      liquidationThreshold: snap.collateralConfig.liquidationThreshold,
      liquidationBonus: snap.collateralConfig.liquidationBonus,
      isolated: snap.isolated
    });
    assertEq(AaveV3Arbitrum.POOL.getEModeCategoryCollateralBitmap(snap.id), snap.collateralBitmap);
  }

  function _findEModeCategoryId(string memory label) internal view returns (uint8) {
    for (uint8 i = 1; i < 255; i++) {
      if (
        keccak256(bytes(AaveV3Arbitrum.POOL.getEModeCategoryLabel(i))) == keccak256(bytes(label))
      ) {
        return i;
      }
    }
    revert('eMode category not found');
  }

  function _assertEModeCollateralConfig(
    uint8 id,
    uint256 ltv,
    uint256 liquidationThreshold,
    uint256 liquidationBonus,
    bool isolated
  ) internal view {
    DataTypes.CollateralConfig memory cfg = AaveV3Arbitrum.POOL.getEModeCategoryCollateralConfig(
      id
    );
    assertEq(cfg.ltv, ltv);
    assertEq(cfg.liquidationThreshold, liquidationThreshold);
    assertEq(cfg.liquidationBonus, liquidationBonus);
    assertEq(AaveV3Arbitrum.POOL.getIsEModeCategoryIsolated(id), isolated);
  }

  function _toBitmap(address[] memory assets) internal view returns (uint128 bitmap) {
    for (uint256 i = 0; i < assets.length; i++) {
      bitmap |= uint128(1) << AaveV3Arbitrum.POOL.getReserveData(assets[i]).id;
    }
  }

  function _supplyAndBorrowInEMode(
    string memory label,
    address collateral,
    address borrowAsset
  ) internal {
    uint8 eModeId = _findEModeCategoryId(label);

    address user = makeAddr('eModeUser');
    uint256 supplyAmount = 1_000 * 10 ** IERC20Metadata(collateral).decimals();
    deal(collateral, user, supplyAmount);

    vm.startPrank(user);

    AaveV3Arbitrum.POOL.setUserEMode(eModeId);

    IERC20(collateral).approve(address(AaveV3Arbitrum.POOL), supplyAmount);
    AaveV3Arbitrum.POOL.supply(collateral, supplyAmount, user, 0);

    uint256 borrowAmount = 10 * 10 ** IERC20Metadata(borrowAsset).decimals();
    AaveV3Arbitrum.POOL.borrow(borrowAsset, borrowAmount, 2, 0, user);

    address vToken = AaveV3Arbitrum.POOL.getReserveVariableDebtToken(borrowAsset);
    assertApproxEqAbs(IERC20(vToken).balanceOf(user), borrowAmount, 1);

    IERC20(borrowAsset).approve(address(AaveV3Arbitrum.POOL), borrowAmount);
    AaveV3Arbitrum.POOL.repay(borrowAsset, borrowAmount, 2, user);
    AaveV3Arbitrum.POOL.withdraw(collateral, supplyAmount / 2, user);

    vm.stopPrank();
  }
}
