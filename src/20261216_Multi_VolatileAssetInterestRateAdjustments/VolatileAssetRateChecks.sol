// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import 'forge-std/Test.sol';
import {IPoolDataProvider} from 'aave-address-book/AaveV3.sol';
import {IDefaultInterestRateStrategyV2} from 'aave-v3-origin/contracts/interfaces/IDefaultInterestRateStrategyV2.sol';

abstract contract VolatileAssetRateChecks is Test {
  function _dataProvider() internal view virtual returns (IPoolDataProvider);

  /// @dev expected: [uOptimal, base, slope1, slope2] in bps
  function _assertRates(
    address asset,
    string memory symbol,
    uint256[4] memory expected
  ) internal view {
    IDefaultInterestRateStrategyV2.InterestRateData memory ir = IDefaultInterestRateStrategyV2(
      _dataProvider().getInterestRateStrategyAddress(asset)
    ).getInterestRateDataBps(asset);
    assertEq(ir.optimalUsageRatio, expected[0], string.concat(symbol, ' optimalUsageRatio'));
    assertEq(
      ir.baseVariableBorrowRate,
      expected[1],
      string.concat(symbol, ' baseVariableBorrowRate')
    );
    assertEq(ir.variableRateSlope1, expected[2], string.concat(symbol, ' variableRateSlope1'));
    assertEq(ir.variableRateSlope2, expected[3], string.concat(symbol, ' variableRateSlope2'));
  }
}
