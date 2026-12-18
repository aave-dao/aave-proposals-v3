// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IACLManager, IAaveOracle, IPool, IPoolAddressesProvider, IPoolDataProvider} from 'aave-address-book/AaveV3.sol';
import {IDefaultInterestRateStrategyV2} from 'aave-v3-origin/contracts/interfaces/IDefaultInterestRateStrategyV2.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {Test} from 'forge-std/Test.sol';
import {IERC20} from 'forge-std/interfaces/IERC20.sol';

interface IOwnable {
  function owner() external view returns (address);
}

interface IPriceOracleSentinelLike {
  function getSequencerOracle() external view returns (address);
}

interface IFixedPriceAdapter {
  function ACL_MANAGER() external view returns (address);

  function decimals() external view returns (uint8);
}

/// Pre-state, execution and post-state checks for the wind-down of the deprecated Aave V3 markets.
/// Expected values come from the Specification of https://governance.aave.com/t/26742 (revised 16 December 2026).
abstract contract WindDownTestBase is Test {
  struct Reserve {
    address asset;
    // reserve factor before execution, in bps
    uint256 reserveFactorBefore;
    // whether the rate curve moves to a 20% base rate and a 40% slope 2
    bool ratesChange;
    uint256 baseRateBefore;
    uint256 slope2Before;
    // price source before execution and, for an oracle change, the new adapter and its fixed price (8 decimals);
    // with no oracle change, a non-zero fixedPrice is the price the kept source must still return
    address sourceBefore;
    address sourceAfter;
    uint256 fixedPrice;
    // whether the reserve is frozen by the proposal; otherwise it must start frozen with caps of 1
    bool freezes;
  }

  struct State {
    uint256 ltv;
    uint256 liquidationThreshold;
    uint256 liquidationBonus;
    uint256 reserveFactor;
    bool isFrozen;
    uint256 borrowCap;
    uint256 supplyCap;
    IDefaultInterestRateStrategyV2.InterestRateData rates;
    address source;
  }

  uint256 internal constant RESERVE_FACTOR_AFTER = 100_00;
  uint32 internal constant BASE_RATE_AFTER = 20_00;
  uint32 internal constant SLOPE_2_AFTER = 40_00;

  function _checkWindDown(
    IPool pool,
    IPoolAddressesProvider addressesProvider,
    IPoolDataProvider dataProvider,
    address proposal,
    address executor,
    Reserve[] memory reserves,
    address sentinelBefore,
    bool removesSentinel
  ) internal {
    // the payload runs by delegatecall from the executor, which holds the roles it needs
    IACLManager acl = IACLManager(addressesProvider.getACLManager());
    assertTrue(acl.isPoolAdmin(executor), 'executor is pool admin');
    assertFalse(acl.isPoolAdmin(proposal), 'payload is not pool admin');
    if (removesSentinel) {
      assertEq(
        IOwnable(address(addressesProvider)).owner(),
        executor,
        'executor owns the addresses provider'
      );
    }

    assertEq(
      pool.getReservesList().length,
      reserves.length,
      'every reserve of the instance is covered'
    );
    assertEq(addressesProvider.getPriceOracleSentinel(), sentinelBefore, 'sentinel before');

    State[] memory before = new State[](reserves.length);
    for (uint256 i; i < reserves.length; i++) {
      Reserve memory r = reserves[i];
      before[i] = _state(pool, addressesProvider, dataProvider, r.asset);
      assertEq(before[i].reserveFactor, r.reserveFactorBefore, 'reserve factor before');
      assertEq(before[i].source, r.sourceBefore, 'price source before');
      if (r.ratesChange) {
        assertEq(before[i].rates.baseVariableBorrowRate, r.baseRateBefore, 'base rate before');
        assertEq(before[i].rates.variableRateSlope2, r.slope2Before, 'slope 2 before');
      }
      if (r.freezes) {
        assertFalse(before[i].isFrozen, 'not frozen before');
      } else {
        assertTrue(before[i].isFrozen, 'frozen before');
        assertEq(before[i].borrowCap, 1, 'borrow cap of 1 before');
        assertEq(before[i].supplyCap, 1, 'supply cap of 1 before');
      }
    }

    GovV3Helpers.executePayload(vm, proposal);

    assertEq(
      addressesProvider.getPriceOracleSentinel(),
      removesSentinel ? address(0) : sentinelBefore,
      'sentinel after'
    );

    for (uint256 i; i < reserves.length; i++) {
      Reserve memory r = reserves[i];
      State memory b = before[i];
      State memory a = _state(pool, addressesProvider, dataProvider, r.asset);

      assertEq(a.reserveFactor, RESERVE_FACTOR_AFTER, 'reserve factor after');

      // the optimal usage ratio and slope 1 stay unchanged on every curve
      assertEq(a.rates.optimalUsageRatio, b.rates.optimalUsageRatio, 'optimal usage ratio');
      assertEq(a.rates.variableRateSlope1, b.rates.variableRateSlope1, 'slope 1');
      if (r.ratesChange) {
        assertEq(a.rates.baseVariableBorrowRate, BASE_RATE_AFTER, 'base rate after');
        assertEq(a.rates.variableRateSlope2, SLOPE_2_AFTER, 'slope 2 after');
      } else {
        assertEq(a.rates.baseVariableBorrowRate, b.rates.baseVariableBorrowRate, 'base rate kept');
        assertEq(a.rates.variableRateSlope2, b.rates.variableRateSlope2, 'slope 2 kept');
      }

      if (r.sourceAfter != address(0)) {
        assertEq(a.source, r.sourceAfter, 'price source after');
        assertEq(
          IAaveOracle(addressesProvider.getPriceOracle()).getAssetPrice(r.asset),
          r.fixedPrice,
          'fixed price'
        );
        assertEq(
          IFixedPriceAdapter(r.sourceAfter).ACL_MANAGER(),
          address(acl),
          'adapter ACL manager'
        );
        assertEq(IFixedPriceAdapter(r.sourceAfter).decimals(), 8, 'adapter decimals');
      } else {
        assertEq(a.source, b.source, 'price source kept');
        if (r.fixedPrice != 0) {
          assertEq(
            IAaveOracle(addressesProvider.getPriceOracle()).getAssetPrice(r.asset),
            r.fixedPrice,
            'price kept'
          );
        }
      }

      if (r.freezes) {
        assertTrue(a.isFrozen, 'frozen after');
        assertEq(a.ltv, 0, 'freezing sets the LTV to 0');
      } else {
        assertEq(a.isFrozen, b.isFrozen, 'frozen flag kept');
        assertEq(a.ltv, b.ltv, 'LTV kept');
      }

      // untouched fields
      assertEq(a.liquidationThreshold, b.liquidationThreshold, 'liquidation threshold kept');
      assertEq(a.liquidationBonus, b.liquidationBonus, 'liquidation bonus kept');
      assertEq(a.borrowCap, b.borrowCap, 'borrow cap kept');
      assertEq(a.supplyCap, b.supplyCap, 'supply cap kept');
    }
  }

  /// @dev Executes the payload, then makes every price source it replaced revert, and the sequencer oracle of a removed
  ///      sentinel, as a retired feed may. Every reserve must still be priced.
  function _executeAndRetireFeeds(
    IPool pool,
    IPoolAddressesProvider addressesProvider,
    address proposal,
    uint256 expectedRetired
  ) internal {
    IAaveOracle oracle = IAaveOracle(addressesProvider.getPriceOracle());
    address sentinel = addressesProvider.getPriceOracleSentinel();
    address[] memory assets = pool.getReservesList();
    address[] memory sourcesBefore = new address[](assets.length);
    for (uint256 i; i < assets.length; i++) {
      sourcesBefore[i] = oracle.getSourceOfAsset(assets[i]);
    }

    GovV3Helpers.executePayload(vm, proposal);

    uint256 retired;
    for (uint256 i; i < assets.length; i++) {
      if (oracle.getSourceOfAsset(assets[i]) != sourcesBefore[i]) {
        vm.mockCallRevert(sourcesBefore[i], bytes(''), bytes('RETIRED'));
        retired++;
      }
    }
    assertEq(retired, expectedRetired, 'retired price sources');
    if (sentinel != address(0) && addressesProvider.getPriceOracleSentinel() == address(0)) {
      vm.mockCallRevert(
        IPriceOracleSentinelLike(sentinel).getSequencerOracle(),
        bytes(''),
        bytes('RETIRED')
      );
    }

    for (uint256 i; i < assets.length; i++) {
      assertGt(oracle.getAssetPrice(assets[i]), 0, 'priced without the retired feeds');
    }
  }

  /// @dev A current borrower withdraws part of its collateral with debt still open, then repays all debt and
  ///      withdraws all collateral the reserves can pay out
  function _checkBorrowerExits(
    IPool pool,
    IPoolDataProvider dataProvider,
    address borrower
  ) internal {
    address[] memory assets = pool.getReservesList();
    assertGt(_totalDebt(pool, borrower), 0, 'borrower has debt');

    _withdrawWithDebtOpen(pool, dataProvider, borrower);

    for (uint256 i; i < assets.length; i++) {
      uint256 debt = _debt(dataProvider, assets[i], borrower);
      if (debt == 0) continue;
      deal(assets[i], borrower, IERC20(assets[i]).balanceOf(borrower) + debt * 2);
      vm.startPrank(borrower);
      IERC20(assets[i]).approve(address(pool), type(uint256).max);
      pool.repay(assets[i], type(uint256).max, 2, borrower);
      vm.stopPrank();
      assertEq(_debt(dataProvider, assets[i], borrower), 0, 'debt repaid');
    }
    assertEq(_totalDebt(pool, borrower), 0, 'no debt left');

    for (uint256 i; i < assets.length; i++) {
      _withdrawAll(pool, dataProvider, assets[i], borrower);
    }
  }

  /// @dev Withdraws a quarter of what the health factor allows from the borrower's largest collateral, so the
  ///      withdrawal goes through the health factor check on the prices after execution
  function _withdrawWithDebtOpen(
    IPool pool,
    IPoolDataProvider dataProvider,
    address borrower
  ) internal {
    (address collateral, uint256 amount) = _partialWithdrawal(pool, dataProvider, borrower);
    uint256 hfBefore = _healthFactor(pool, borrower);
    uint256 balanceBefore = IERC20(collateral).balanceOf(borrower);
    vm.prank(borrower);
    pool.withdraw(collateral, amount, borrower);
    assertEq(
      IERC20(collateral).balanceOf(borrower) - balanceBefore,
      amount,
      'collateral withdrawn with debt open'
    );
    assertGt(_totalDebt(pool, borrower), 0, 'debt still open');
    uint256 hfAfter = _healthFactor(pool, borrower);
    assertLt(hfAfter, hfBefore, 'health factor lowered');
    assertGe(hfAfter, 1e18, 'healthy after the withdrawal');
  }

  /// @dev The borrower's largest collateral and a quarter of the amount the health factor allows to withdraw,
  ///      capped at half the borrower's supply and at the reserve's liquidity
  function _partialWithdrawal(
    IPool pool,
    IPoolDataProvider dataProvider,
    address borrower
  ) internal view returns (address collateral, uint256 amount) {
    IAaveOracle oracle = IAaveOracle(pool.ADDRESSES_PROVIDER().getPriceOracle());
    (collateral, ) = _largestPositions(pool, oracle, dataProvider, borrower);
    (uint256 collateralBase, uint256 debtBase, , uint256 lt, , uint256 hf) = pool
      .getUserAccountData(borrower);
    assertGt(hf, 1e18, 'healthy before the withdrawal');
    (uint256 decimals, , uint256 assetLt, , , , , , , ) = dataProvider.getReserveConfigurationData(
      collateral
    );
    amount =
      (((collateralBase * lt) / 1e4 - debtBase) * 1e4 * 10 ** decimals) /
      (oracle.getAssetPrice(collateral) * assetLt) /
      4;
    uint256 cap = _supplied(dataProvider, collateral, borrower) / 2;
    (address aToken, , ) = dataProvider.getReserveTokensAddresses(collateral);
    uint256 liquidity = IERC20(collateral).balanceOf(aToken);
    if (liquidity < cap) {
      cap = liquidity;
    }
    if (amount > cap) {
      amount = cap;
    }
    assertGt(amount, 0, 'collateral to withdraw');
  }

  /// @dev Withdraws the borrower's whole supply, or all the reserve's liquidity if that is less
  function _withdrawAll(
    IPool pool,
    IPoolDataProvider dataProvider,
    address asset,
    address borrower
  ) internal {
    uint256 supplied = _supplied(dataProvider, asset, borrower);
    if (supplied == 0) return;
    (address aToken, , ) = dataProvider.getReserveTokensAddresses(asset);
    uint256 liquidity = IERC20(asset).balanceOf(aToken);
    uint256 amount = supplied < liquidity ? supplied : liquidity;
    if (amount == 0) return;
    uint256 balanceBefore = IERC20(asset).balanceOf(borrower);
    vm.prank(borrower);
    pool.withdraw(asset, supplied <= liquidity ? type(uint256).max : amount, borrower);
    assertEq(IERC20(asset).balanceOf(borrower) - balanceBefore, amount, 'collateral withdrawn');
  }

  /// @dev Lowers the price of the borrower's largest collateral until the position can be liquidated, then
  ///      liquidates it against its largest debt
  function _checkLiquidation(
    IPool pool,
    IPoolAddressesProvider addressesProvider,
    IPoolDataProvider dataProvider,
    address borrower
  ) internal {
    IAaveOracle oracle = IAaveOracle(addressesProvider.getPriceOracle());
    (address collateral, address debtAsset) = _largestPositions(
      pool,
      oracle,
      dataProvider,
      borrower
    );

    address source = oracle.getSourceOfAsset(collateral);
    uint256 collateralPrice = oracle.getAssetPrice(collateral);
    while (_healthFactor(pool, borrower) >= 1e18) {
      collateralPrice = (collateralPrice * 8) / 10;
      vm.mockCall(
        source,
        abi.encodeWithSignature('latestAnswer()'),
        abi.encode(int256(collateralPrice))
      );
    }

    uint256 debtBefore = _debt(dataProvider, debtAsset, borrower);
    (address aToken, , ) = dataProvider.getReserveTokensAddresses(collateral);
    address liquidator = makeAddr('liquidator');
    deal(debtAsset, liquidator, debtBefore);
    vm.startPrank(liquidator);
    IERC20(debtAsset).approve(address(pool), type(uint256).max);
    pool.liquidationCall(collateral, debtAsset, borrower, type(uint256).max, true);
    vm.stopPrank();

    assertLt(_debt(dataProvider, debtAsset, borrower), debtBefore, 'debt liquidated');
    assertGt(IERC20(aToken).balanceOf(liquidator), 0, 'collateral seized');
  }

  function _largestPositions(
    IPool pool,
    IAaveOracle oracle,
    IPoolDataProvider dataProvider,
    address borrower
  ) internal view returns (address collateral, address debtAsset) {
    address[] memory assets = pool.getReservesList();
    uint256 maxCollateral;
    uint256 maxDebt;
    for (uint256 i; i < assets.length; i++) {
      uint256 price = oracle.getAssetPrice(assets[i]);
      uint256 collateralValue = _isCollateral(dataProvider, assets[i], borrower)
        ? _supplied(dataProvider, assets[i], borrower) * price
        : 0;
      uint256 debtValue = _debt(dataProvider, assets[i], borrower) * price;
      if (collateralValue > maxCollateral) {
        (maxCollateral, collateral) = (collateralValue, assets[i]);
      }
      if (debtValue > maxDebt) {
        (maxDebt, debtAsset) = (debtValue, assets[i]);
      }
    }
    assertTrue(
      collateral != address(0) && debtAsset != address(0),
      'borrower has collateral and debt'
    );
  }

  function _supplied(
    IPoolDataProvider dataProvider,
    address asset,
    address user
  ) internal view returns (uint256 a) {
    (a, , , , , , , , ) = dataProvider.getUserReserveData(asset, user);
  }

  function _debt(
    IPoolDataProvider dataProvider,
    address asset,
    address user
  ) internal view returns (uint256 d) {
    (, , d, , , , , , ) = dataProvider.getUserReserveData(asset, user);
  }

  function _isCollateral(
    IPoolDataProvider dataProvider,
    address asset,
    address user
  ) internal view returns (bool c) {
    (, , , , , , , , c) = dataProvider.getUserReserveData(asset, user);
  }

  function _totalDebt(IPool pool, address user) internal view returns (uint256 d) {
    (, d, , , , ) = pool.getUserAccountData(user);
  }

  function _healthFactor(IPool pool, address user) internal view returns (uint256 hf) {
    (, , , , , hf) = pool.getUserAccountData(user);
  }

  function _state(
    IPool pool,
    IPoolAddressesProvider addressesProvider,
    IPoolDataProvider dataProvider,
    address asset
  ) internal view returns (State memory s) {
    (
      ,
      s.ltv,
      s.liquidationThreshold,
      s.liquidationBonus,
      s.reserveFactor,
      ,
      ,
      ,
      ,
      s.isFrozen
    ) = dataProvider.getReserveConfigurationData(asset);
    (s.borrowCap, s.supplyCap) = dataProvider.getReserveCaps(asset);
    s.rates = IDefaultInterestRateStrategyV2(pool.getReserveData(asset).interestRateStrategyAddress)
      .getInterestRateDataBps(asset);
    s.source = IAaveOracle(addressesProvider.getPriceOracle()).getSourceOfAsset(asset);
  }
}
