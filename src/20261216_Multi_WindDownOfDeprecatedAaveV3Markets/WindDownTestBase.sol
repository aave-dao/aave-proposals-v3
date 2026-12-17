// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IACLManager, IAaveOracle, IPool, IPoolAddressesProvider, IPoolDataProvider} from 'aave-address-book/AaveV3.sol';
import {IDefaultInterestRateStrategyV2} from 'aave-v3-origin/contracts/interfaces/IDefaultInterestRateStrategyV2.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {Test} from 'forge-std/Test.sol';

interface IOwnable {
  function owner() external view returns (address);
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
