// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {AaveV3XLayer, AaveV3XLayerAssets} from 'aave-address-book/AaveV3XLayer.sol';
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
import {AaveV3XLayer_AaveV3XLayerSyrupUSDCListing_20261016} from './AaveV3XLayer_AaveV3XLayerSyrupUSDCListing_20261016.sol';
import {IPriceCapAdapter} from '../interfaces/IPriceCapAdapter.sol';
import {IPriceCapAdapterStable} from '../interfaces/IPriceCapAdapterStable.sol';

/**
 * @dev Test for AaveV3XLayer_AaveV3XLayerSyrupUSDCListing_20261016
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261016_AaveV3XLayer_AaveV3XLayerSyrupUSDCListing/AaveV3XLayer_AaveV3XLayerSyrupUSDCListing_20261016.t.sol -vv
 */
contract AaveV3XLayer_AaveV3XLayerSyrupUSDCListing_20261016_Test is ProtocolV3TestBase {
  uint256 internal constant FORK_BLOCK = 77459352;
  uint256 internal constant BPS_TO_RAY = WadRayMath.RAY / PercentageMath.PERCENTAGE_FACTOR;

  string internal constant EXPECTED_EMODE_LABEL = 'syrupUSDC__Stablecoins';
  // https://www.oklink.com/x-layer/address/0xD503b0581aa504e75B345bF4Cb8c359D8D1a042f
  address internal constant EXPECTED_ASSET = 0xD503b0581aa504e75B345bF4Cb8c359D8D1a042f;
  string internal constant EXPECTED_SYMBOL = 'syrupUSDC';
  uint256 internal constant EXPECTED_DECIMALS = 6;
  uint256 internal constant EXPECTED_SEED_AMOUNT = 150e6;
  uint256 internal constant EXPECTED_SUPPLY_CAP = 50_000_000;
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

  // https://www.oklink.com/x-layer/address/0x728468E6972A72d36Fd5B998A09748CA8C699025
  address internal constant EXPECTED_PRICE_FEED = 0x728468E6972A72d36Fd5B998A09748CA8C699025;
  address internal constant EXPECTED_BASE_FEED = AaveV3XLayerAssets.USDC_ORACLE;
  // https://www.oklink.com/x-layer/address/0xB8a08c178D96C315FbFB5661ABD208477391BC40
  address internal constant EXPECTED_USDC_USD_AGGREGATOR =
    0xB8a08c178D96C315FbFB5661ABD208477391BC40;
  // https://www.oklink.com/x-layer/address/0x04c00259887Cc94764DF190c8D3663c765618204
  address internal constant EXPECTED_RATIO_PROVIDER = 0x04c00259887Cc94764DF190c8D3663c765618204;
  string internal constant EXPECTED_ORACLE_DESCRIPTION = 'Capped SyrupUSDC / USDC / USD';
  uint256 internal constant EXPECTED_ORACLE_DECIMALS = 8;
  uint256 internal constant EXPECTED_MIN_SNAPSHOT_DELAY = 7 days;
  uint256 internal constant EXPECTED_MAX_YEARLY_GROWTH_PERCENT = 8_05;
  uint256 internal constant EXPECTED_SNAPSHOT_RATIO = 1_193754836047506488;
  uint256 internal constant EXPECTED_SNAPSHOT_TIMESTAMP = 1795030933;
  int256 internal constant EXPECTED_USDC_PRICE_CAP = 1.04e8;
  uint256 internal constant EXPECTED_MIN_PRICE_BPS = 119_00;
  uint256 internal constant EXPECTED_MAX_PRICE_BPS = 120_00;

  AaveV3XLayer_AaveV3XLayerSyrupUSDCListing_20261016 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('xlayer'), FORK_BLOCK);
    proposal = new AaveV3XLayer_AaveV3XLayerSyrupUSDCListing_20261016();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3XLayer_AaveV3XLayerSyrupUSDCListing_20261016',
      AaveV3XLayer.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3XLayer.POOL, address(proposal), updatedAssets);
  }

  function test_dustBinHasSyrupUSDCFunds() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    address aTokenAddress = AaveV3XLayer.POOL.getReserveAToken(EXPECTED_ASSET);
    assertEq(
      IERC20(aTokenAddress).balanceOf(address(AaveV3XLayer.DUST_BIN)),
      EXPECTED_SEED_AMOUNT,
      'dust bin should hold the seeded asyrupUSDC amount'
    );
  }

  function test_liquidationProtocolFee() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    assertEq(
      AaveV3XLayer.AAVE_PROTOCOL_DATA_PROVIDER.getLiquidationProtocolFee(EXPECTED_ASSET),
      EXPECTED_LIQ_PROTOCOL_FEE
    );
  }

  function test_priceFeed() public {
    assertEq(
      proposal.syrupUSDC_PRICE_FEED(),
      EXPECTED_PRICE_FEED,
      'payload price feed constant should match the AIP'
    );
    GovV3Helpers.executePayload(vm, address(proposal));
    assertEq(
      AaveV3XLayer.ORACLE.getSourceOfAsset(EXPECTED_ASSET),
      EXPECTED_PRICE_FEED,
      'oracle source should be the AIP price feed'
    );

    IPriceCapAdapter adapter = IPriceCapAdapter(EXPECTED_PRICE_FEED);
    assertEq(adapter.description(), EXPECTED_ORACLE_DESCRIPTION);
    assertEq(address(adapter.ACL_MANAGER()), address(AaveV3XLayer.ACL_MANAGER));
    assertEq(address(adapter.BASE_TO_USD_AGGREGATOR()), EXPECTED_BASE_FEED);
    assertEq(adapter.RATIO_PROVIDER(), EXPECTED_RATIO_PROVIDER);
    assertEq(adapter.decimals(), EXPECTED_ORACLE_DECIMALS);
    assertEq(adapter.MINIMUM_SNAPSHOT_DELAY(), EXPECTED_MIN_SNAPSHOT_DELAY);
    assertEq(adapter.getMaxYearlyGrowthRatePercent(), EXPECTED_MAX_YEARLY_GROWTH_PERCENT);
    assertEq(adapter.getSnapshotRatio(), EXPECTED_SNAPSHOT_RATIO);
    assertEq(adapter.getSnapshotTimestamp(), EXPECTED_SNAPSHOT_TIMESTAMP);
    assertFalse(adapter.isCapped());

    IPriceCapAdapterStable baseFeed = IPriceCapAdapterStable(EXPECTED_BASE_FEED);
    assertEq(baseFeed.getPriceCap(), EXPECTED_USDC_PRICE_CAP, 'USDC price cap');
    assertEq(baseFeed.ASSET_TO_USD_AGGREGATOR(), EXPECTED_USDC_USD_AGGREGATOR);

    uint256 price = AaveV3XLayer.ORACLE.getAssetPrice(EXPECTED_ASSET);
    uint256 par = AaveV3XLayer.ORACLE.BASE_CURRENCY_UNIT();
    assertGe(
      price,
      PercentageMath.percentMul(par, EXPECTED_MIN_PRICE_BPS),
      'syrupUSDC price is implausibly low'
    );
    assertLe(
      price,
      PercentageMath.percentMul(par, EXPECTED_MAX_PRICE_BPS),
      'syrupUSDC price is implausibly high'
    );
  }

  function test_rates() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    _validateInterestRateStrategy(
      EXPECTED_ASSET,
      AaveV3XLayer.POOL.getReserveData(EXPECTED_ASSET).interestRateStrategyAddress,
      AaveV3XLayer.POOL.RESERVE_INTEREST_RATE_STRATEGY(),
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

  function _expectedBorrowables() internal pure returns (address[] memory borrowables) {
    borrowables = new address[](3);
    borrowables[0] = AaveV3XLayerAssets.USDG_UNDERLYING;
    borrowables[1] = AaveV3XLayerAssets.USDC_UNDERLYING;
    borrowables[2] = AaveV3XLayerAssets.GHO_UNDERLYING;
  }

  function test_eModeConfiguration() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    uint8 eModeId = _findEModeCategoryId(EXPECTED_EMODE_LABEL);
    address[] memory collaterals = new address[](1);
    collaterals[0] = EXPECTED_ASSET;
    _validateEmodeCategory(
      AaveV3XLayer.POOL_ADDRESSES_PROVIDER,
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
    assertFalse(AaveV3XLayer.POOL.getIsEModeCategoryIsolated(eModeId));
    assertEq(AaveV3XLayer.POOL.getEModeCategoryLtvzeroBitmap(eModeId), 0);
  }

  function test_existingEModesUnchanged() public {
    EModeSnapshot[] memory before_ = _snapshotAllEModes();
    assertEq(before_.length, EXPECTED_EXISTING_EMODE_COUNT);

    GovV3Helpers.executePayload(vm, address(proposal));

    for (uint256 i = 0; i < before_.length; i++) {
      _assertEModeParamsAndCollateralUnchanged(before_[i]);
      assertEq(
        AaveV3XLayer.POOL.getEModeCategoryBorrowableBitmap(before_[i].id),
        before_[i].borrowableBitmap,
        'borrowable bitmap should not change'
      );
      assertEq(
        AaveV3XLayer.POOL.getEModeCategoryLtvzeroBitmap(before_[i].id),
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

  function test_eMode_USDTNotBorrowable() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address user = makeAddr('eModeUSDTUser');
    uint256 supplyAmount = 1_000 * 10 ** IERC20Metadata(EXPECTED_ASSET).decimals();
    deal(EXPECTED_ASSET, user, supplyAmount);

    vm.startPrank(user);
    AaveV3XLayer.POOL.setUserEMode(_findEModeCategoryId(EXPECTED_EMODE_LABEL));
    IERC20(EXPECTED_ASSET).approve(address(AaveV3XLayer.POOL), supplyAmount);
    AaveV3XLayer.POOL.supply(EXPECTED_ASSET, supplyAmount, user, 0);

    vm.expectRevert(abi.encodeWithSelector(Errors.NotBorrowableInEMode.selector));
    AaveV3XLayer.POOL.borrow(AaveV3XLayerAssets.USDT_UNDERLYING, 1, 2, 0, user);
    vm.stopPrank();
  }

  function test_syrupUSDCBorrowWithoutEModeReverts() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address user = makeAddr('borrowSyrupUSDCUser');
    uint256 supplyAmount = 1_000 *
      10 ** IERC20Metadata(AaveV3XLayerAssets.USDC_UNDERLYING).decimals();
    deal(AaveV3XLayerAssets.USDC_UNDERLYING, user, supplyAmount);

    vm.startPrank(user);
    IERC20(AaveV3XLayerAssets.USDC_UNDERLYING).approve(address(AaveV3XLayer.POOL), supplyAmount);
    AaveV3XLayer.POOL.supply(AaveV3XLayerAssets.USDC_UNDERLYING, supplyAmount, user, 0);

    vm.expectRevert(abi.encodeWithSelector(Errors.BorrowingNotEnabled.selector));
    AaveV3XLayer.POOL.borrow(EXPECTED_ASSET, 1, 2, 0, user);
    vm.stopPrank();
  }

  function test_syrupUSDCBorrowInEModeReverts() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address user = makeAddr('borrowSyrupUSDCInEModeUser');
    uint256 supplyAmount = 1_000 * 10 ** IERC20Metadata(EXPECTED_ASSET).decimals();
    deal(EXPECTED_ASSET, user, supplyAmount);

    vm.startPrank(user);
    AaveV3XLayer.POOL.setUserEMode(_findEModeCategoryId(EXPECTED_EMODE_LABEL));
    IERC20(EXPECTED_ASSET).approve(address(AaveV3XLayer.POOL), supplyAmount);
    AaveV3XLayer.POOL.supply(EXPECTED_ASSET, supplyAmount, user, 0);

    vm.expectRevert(abi.encodeWithSelector(Errors.NotBorrowableInEMode.selector));
    AaveV3XLayer.POOL.borrow(EXPECTED_ASSET, 1, 2, 0, user);
    vm.stopPrank();
  }

  function test_syrupUSDCCollateralOutsideEModeHasNoBorrowPower() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address user = makeAddr('borrowWithoutEModeUser');
    uint256 supplyAmount = 1_000 * 10 ** IERC20Metadata(EXPECTED_ASSET).decimals();
    deal(EXPECTED_ASSET, user, supplyAmount);

    vm.startPrank(user);
    IERC20(EXPECTED_ASSET).approve(address(AaveV3XLayer.POOL), supplyAmount);
    AaveV3XLayer.POOL.supply(EXPECTED_ASSET, supplyAmount, user, 0);

    (, , uint256 availableBorrowsBase, , uint256 ltv, ) = AaveV3XLayer.POOL.getUserAccountData(
      user
    );
    assertEq(ltv, 0, 'ltv should be 0 outside the eMode');
    assertEq(availableBorrowsBase, 0, 'no borrow power outside the eMode');

    vm.expectRevert(abi.encodeWithSelector(Errors.LtvValidationFailed.selector));
    AaveV3XLayer.POOL.borrow(AaveV3XLayerAssets.USDC_UNDERLYING, 1, 2, 0, user);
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
    snap.label = AaveV3XLayer.POOL.getEModeCategoryLabel(id);
    snap.collateralConfig = AaveV3XLayer.POOL.getEModeCategoryCollateralConfig(id);
    snap.isolated = AaveV3XLayer.POOL.getIsEModeCategoryIsolated(id);
    snap.collateralBitmap = AaveV3XLayer.POOL.getEModeCategoryCollateralBitmap(id);
    snap.borrowableBitmap = AaveV3XLayer.POOL.getEModeCategoryBorrowableBitmap(id);
    snap.ltvzeroBitmap = AaveV3XLayer.POOL.getEModeCategoryLtvzeroBitmap(id);
  }

  function _snapshotAllEModes() internal view returns (EModeSnapshot[] memory snaps) {
    uint256 count;
    for (uint8 i = 1; i < 255; i++) {
      if (bytes(AaveV3XLayer.POOL.getEModeCategoryLabel(i)).length != 0) count++;
    }
    snaps = new EModeSnapshot[](count);
    uint256 index;
    for (uint8 i = 1; i < 255; i++) {
      if (bytes(AaveV3XLayer.POOL.getEModeCategoryLabel(i)).length != 0) {
        snaps[index++] = _snapshotEMode(i);
      }
    }
  }

  function _assertEModeParamsAndCollateralUnchanged(EModeSnapshot memory snap) internal view {
    assertEq(AaveV3XLayer.POOL.getEModeCategoryLabel(snap.id), snap.label);
    _assertEModeCollateralConfig({
      id: snap.id,
      ltv: snap.collateralConfig.ltv,
      liquidationThreshold: snap.collateralConfig.liquidationThreshold,
      liquidationBonus: snap.collateralConfig.liquidationBonus,
      isolated: snap.isolated
    });
    assertEq(AaveV3XLayer.POOL.getEModeCategoryCollateralBitmap(snap.id), snap.collateralBitmap);
  }

  function _findEModeCategoryId(string memory label) internal view returns (uint8) {
    for (uint8 i = 1; i < 255; i++) {
      if (keccak256(bytes(AaveV3XLayer.POOL.getEModeCategoryLabel(i))) == keccak256(bytes(label))) {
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
    DataTypes.CollateralConfig memory cfg = AaveV3XLayer.POOL.getEModeCategoryCollateralConfig(id);
    assertEq(cfg.ltv, ltv);
    assertEq(cfg.liquidationThreshold, liquidationThreshold);
    assertEq(cfg.liquidationBonus, liquidationBonus);
    assertEq(AaveV3XLayer.POOL.getIsEModeCategoryIsolated(id), isolated);
  }

  function _toBitmap(address[] memory assets) internal view returns (uint128 bitmap) {
    for (uint256 i = 0; i < assets.length; i++) {
      bitmap |= uint128(1) << AaveV3XLayer.POOL.getReserveData(assets[i]).id;
    }
  }

  function _supplyAndBorrowInEMode(
    string memory label,
    address collateral,
    address borrowAsset
  ) internal {
    uint8 eModeId = _findEModeCategoryId(label);
    uint256 borrowAmount = 10 * 10 ** IERC20Metadata(borrowAsset).decimals();

    // X Layer GHO holds ~5.87 GHO of free liquidity at FORK_BLOCK, below borrowAmount
    address lender = makeAddr('eModeLender');
    deal(borrowAsset, lender, borrowAmount);
    vm.startPrank(lender);
    IERC20(borrowAsset).approve(address(AaveV3XLayer.POOL), borrowAmount);
    AaveV3XLayer.POOL.supply(borrowAsset, borrowAmount, lender, 0);
    vm.stopPrank();

    address user = makeAddr('eModeUser');
    uint256 supplyAmount = 1_000 * 10 ** IERC20Metadata(collateral).decimals();
    deal(collateral, user, supplyAmount);

    vm.startPrank(user);

    AaveV3XLayer.POOL.setUserEMode(eModeId);

    IERC20(collateral).approve(address(AaveV3XLayer.POOL), supplyAmount);
    AaveV3XLayer.POOL.supply(collateral, supplyAmount, user, 0);

    AaveV3XLayer.POOL.borrow(borrowAsset, borrowAmount, 2, 0, user);

    address vToken = AaveV3XLayer.POOL.getReserveVariableDebtToken(borrowAsset);
    assertApproxEqAbs(IERC20(vToken).balanceOf(user), borrowAmount, 1);

    IERC20(borrowAsset).approve(address(AaveV3XLayer.POOL), borrowAmount);
    AaveV3XLayer.POOL.repay(borrowAsset, borrowAmount, 2, user);
    AaveV3XLayer.POOL.withdraw(collateral, supplyAmount / 2, user);

    vm.stopPrank();
  }
}
