// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IHub, ISpoke} from 'aave-address-book/AaveV4.sol';
import {IPriceFeed} from 'aave-v4/spoke/interfaces/IPriceFeed.sol';

import {AaveV4TempoSpokePriceFeeds} from './AaveV4Tempo.sol';
import {AaveV4TempoActivationTestBase} from './AaveV4TempoActivationTestBase.sol';

/**
 * @dev User flows on the Tempo market: closed before the payload, open after it on the Main Spoke.
 *      The OUSD TokenizationSpoke stays closed until the Security Council enables it.
 * forge-config: default.networks.network = "tempo"
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261217_AaveV4Tempo_AaveV4TempoActivation/AaveV4TempoMarketOpen.t.sol -vv
 */
contract AaveV4TempoMarketOpen_Test is AaveV4TempoActivationTestBase {
  uint256 internal constant HEALTH_FACTOR_ONE = 1e18;
  uint256 internal constant ONE_CBBTC = 1e6;

  address internal alice = makeAddr('alice');
  address internal bob = makeAddr('bob');
  address internal carol = makeAddr('carol');
  address internal liquidator = makeAddr('liquidator');

  function test_marketIsClosedBeforeActivation() public {
    deal2({asset: OUSD, user: bob, amount: 200e6});
    vm.startPrank(bob);
    IERC20(OUSD).approve(address(SPOKE), 100e6);
    vm.expectRevert(IHub.SpokeHalted.selector, address(HUB));
    SPOKE.supply({reserveId: OUSD_ID, amount: 100e6, onBehalfOf: bob});

    IERC20(OUSD).approve(address(TOKENIZATION_SPOKE), 100e6);
    vm.expectRevert(IHub.SpokeHalted.selector, address(HUB));
    TOKENIZATION_SPOKE.deposit({assets: 100e6, receiver: bob});
    vm.stopPrank();
  }

  /// @dev Supply, borrow, repay and withdraw on the Main Spoke, and a liquidation after a cbBTC
  /// price drop.
  function test_e2e() public activated {
    uint256 snapshotId = vm.snapshotState();
    _supplyBorrowRepayWithdraw();
    vm.revertToState(snapshotId);
    _liquidation();
  }

  /// @dev The generic e2e suite of the helpers over the Main Spoke and its position managers. Its
  /// tokenization suite cannot run on a halted spoke: deposits and mints must revert instead.
  function test_e2eHelpers() public activated {
    e2eTestAllSpokes({spokes: _getSpokes(), testPositionManagers: true});
    _assertTokenizationSpokeClosed();
  }

  function test_tokenizationSpokeIsClosedAfterActivation() public activated {
    _assertTokenizationSpokeClosed();
  }

  /// @dev The later step: the Security Council Safe has its Executor call the HubConfigurator.
  /// Only the halted flag of the pair changes, then deposits and withdrawals work.
  function test_securityCouncilEnablesTokenizationSpoke() public activated {
    emit log_named_bytes('Safe calldata to the Executor', _enableTokenizationSpokeCalldata());
    _enableTokenizationSpokeThroughSecurityCouncil();

    _assertHalted({tokenizationPair: false, otherPairs: false});
    IHub.SpokeConfig memory config = HUB.getSpokeConfig(OUSD_ID, address(TOKENIZATION_SPOKE));
    assertEq(config.addCap, 2_500_000, 'add cap');
    assertEq(config.drawCap, 0, 'draw cap');
    assertEq(config.riskPremiumThreshold, 0, 'risk premium threshold');

    _tokenizationSpokeDepositWithdraw();
  }

  /// @dev The tokenization suite of the helpers, once the Security Council has enabled the spoke.
  function test_e2eHelpersTokenizationSpokeOnceEnabled() public activated {
    _enableTokenizationSpokeThroughSecurityCouncil();
    e2eTestAllTokenizationSpokes(_getTokenizationSpokes());
  }

  function _supplyBorrowRepayWithdraw() internal {
    uint256 liquidity = _cbBtcValueInOusd();
    uint256 borrowed = liquidity / 2;

    _supply({user: alice, underlying: CBBTC, reserveId: CBBTC_ID, amount: ONE_CBBTC});
    vm.prank(alice);
    SPOKE.setUsingAsCollateral({reserveId: CBBTC_ID, usingAsCollateral: true, onBehalfOf: alice});
    _supply({user: bob, underlying: OUSD, reserveId: OUSD_ID, amount: liquidity});
    assertEq(SPOKE.getUserSuppliedAssets(CBBTC_ID, alice), ONE_CBBTC, 'cbBTC supplied');
    assertEq(SPOKE.getUserSuppliedAssets(OUSD_ID, bob), liquidity, 'OUSD supplied');
    assertEq(IERC20(CBBTC).balanceOf(alice), 0, 'cbBTC left with alice');

    vm.prank(bob);
    vm.expectRevert(ISpoke.ReserveNotBorrowable.selector);
    SPOKE.borrow({reserveId: CBBTC_ID, amount: 1, onBehalfOf: bob});

    vm.prank(alice);
    SPOKE.borrow({reserveId: OUSD_ID, amount: borrowed, onBehalfOf: alice});
    assertEq(IERC20(OUSD).balanceOf(alice), borrowed, 'OUSD borrowed');
    assertEq(SPOKE.getUserTotalDebt(OUSD_ID, alice), borrowed, 'debt after borrow');
    assertGt(SPOKE.getUserAccountData(alice).healthFactor, HEALTH_FACTOR_ONE, 'health factor');

    vm.startPrank(alice);
    vm.expectRevert(ISpoke.HealthFactorBelowThreshold.selector);
    SPOKE.withdraw({reserveId: CBBTC_ID, amount: ONE_CBBTC, onBehalfOf: alice});

    IERC20(OUSD).approve(address(SPOKE), borrowed);
    SPOKE.repay({reserveId: OUSD_ID, amount: borrowed / 2, onBehalfOf: alice});
    assertEq(SPOKE.getUserTotalDebt(OUSD_ID, alice), borrowed - borrowed / 2, 'debt after repay');
    SPOKE.repay({reserveId: OUSD_ID, amount: borrowed - borrowed / 2, onBehalfOf: alice});
    assertEq(SPOKE.getUserTotalDebt(OUSD_ID, alice), 0, 'debt after full repay');

    SPOKE.withdraw({reserveId: CBBTC_ID, amount: ONE_CBBTC, onBehalfOf: alice});
    vm.stopPrank();
    assertEq(IERC20(CBBTC).balanceOf(alice), ONE_CBBTC, 'cbBTC withdrawn');
    assertEq(SPOKE.getUserSuppliedAssets(CBBTC_ID, alice), 0, 'cbBTC left on the spoke');

    vm.prank(bob);
    SPOKE.withdraw({reserveId: OUSD_ID, amount: liquidity, onBehalfOf: bob});
    assertEq(IERC20(OUSD).balanceOf(bob), liquidity, 'OUSD withdrawn');
  }

  /// @dev Alice borrows 70% of her collateral value, under the 78% collateral factor. A 20% price
  /// drop puts her debt at 87.5% of it, so she can be liquidated.
  function _liquidation() internal {
    uint256 liquidity = _cbBtcValueInOusd();
    uint256 borrowed = (liquidity * 70) / 100;
    uint256 price = ORACLE.getReservePrice(CBBTC_ID);
    uint256 droppedPrice = (price * 80) / 100;

    _supply({user: alice, underlying: CBBTC, reserveId: CBBTC_ID, amount: ONE_CBBTC});
    vm.prank(alice);
    SPOKE.setUsingAsCollateral({reserveId: CBBTC_ID, usingAsCollateral: true, onBehalfOf: alice});
    _supply({user: bob, underlying: OUSD, reserveId: OUSD_ID, amount: liquidity});
    vm.prank(alice);
    SPOKE.borrow({reserveId: OUSD_ID, amount: borrowed, onBehalfOf: alice});

    deal2({asset: OUSD, user: liquidator, amount: borrowed});
    vm.startPrank(liquidator);
    IERC20(OUSD).approve(address(SPOKE), borrowed);
    vm.expectRevert(ISpoke.HealthFactorNotBelowThreshold.selector);
    SPOKE.liquidationCall({
      collateralReserveId: CBBTC_ID,
      debtReserveId: OUSD_ID,
      user: alice,
      debtToCover: borrowed,
      receiveShares: false
    });
    vm.stopPrank();

    vm.mockCall({
      callee: AaveV4TempoSpokePriceFeeds.MAIN_SPOKE_cbBTC_PRICE_FEED,
      data: abi.encodeWithSelector(IPriceFeed.latestAnswer.selector),
      returnData: abi.encode(int256(droppedPrice))
    });
    assertEq(ORACLE.getReservePrice(CBBTC_ID), droppedPrice, 'mocked price');
    assertLt(SPOKE.getUserAccountData(alice).healthFactor, HEALTH_FACTOR_ONE, 'health factor');

    vm.prank(liquidator);
    SPOKE.liquidationCall({
      collateralReserveId: CBBTC_ID,
      debtReserveId: OUSD_ID,
      user: alice,
      debtToCover: borrowed,
      receiveShares: false
    });

    uint256 debtRepaid = borrowed - IERC20(OUSD).balanceOf(liquidator);
    uint256 collateralSeized = IERC20(CBBTC).balanceOf(liquidator);
    assertGt(debtRepaid, 0, 'debt repaid');
    assertEq(SPOKE.getUserTotalDebt(OUSD_ID, alice), borrowed - debtRepaid, 'debt left');
    assertLt(SPOKE.getUserSuppliedAssets(CBBTC_ID, alice), ONE_CBBTC, 'collateral left');
    // cbBTC and OUSD have 6 decimals and OUSD is priced at 1e8, like the oracle unit
    assertGt(collateralSeized * droppedPrice, debtRepaid * 1e8, 'liquidation bonus');
    assertGt(
      SPOKE.getUserAccountData(alice).healthFactor,
      HEALTH_FACTOR_ONE,
      'health factor after'
    );
  }

  function _assertTokenizationSpokeClosed() internal {
    deal2({asset: OUSD, user: carol, amount: 200e6});
    vm.startPrank(carol);
    IERC20(OUSD).approve(address(TOKENIZATION_SPOKE), 200e6);
    vm.expectRevert(IHub.SpokeHalted.selector, address(HUB));
    TOKENIZATION_SPOKE.deposit({assets: 100e6, receiver: carol});
    vm.expectRevert(IHub.SpokeHalted.selector, address(HUB));
    TOKENIZATION_SPOKE.mint({shares: 100e6, receiver: carol});
    vm.stopPrank();
    assertEq(TOKENIZATION_SPOKE.maxDeposit(carol), 0, 'max deposit');
    assertEq(TOKENIZATION_SPOKE.maxMint(carol), 0, 'max mint');
  }

  function _tokenizationSpokeDepositWithdraw() internal {
    uint256 assets = 1_000e6;
    deal2({asset: OUSD, user: carol, amount: assets});

    vm.startPrank(carol);
    IERC20(OUSD).approve(address(TOKENIZATION_SPOKE), assets);
    uint256 shares = TOKENIZATION_SPOKE.deposit({assets: assets, receiver: carol});
    assertEq(TOKENIZATION_SPOKE.balanceOf(carol), shares, 'shares');
    assertEq(IERC20(OUSD).balanceOf(carol), 0, 'OUSD left with carol');
    assertEq(HUB.getSpokeAddedAssets(OUSD_ID, address(TOKENIZATION_SPOKE)), assets, 'added');

    TOKENIZATION_SPOKE.withdraw({assets: 400e6, receiver: carol, owner: carol});
    TOKENIZATION_SPOKE.redeem({
      shares: TOKENIZATION_SPOKE.balanceOf(carol),
      receiver: carol,
      owner: carol
    });
    vm.stopPrank();
    assertEq(TOKENIZATION_SPOKE.balanceOf(carol), 0, 'shares left');
    assertEq(IERC20(OUSD).balanceOf(carol), assets, 'OUSD withdrawn');
  }

  function _supply(address user, address underlying, uint256 reserveId, uint256 amount) internal {
    deal2({asset: underlying, user: user, amount: amount});
    vm.startPrank(user);
    IERC20(underlying).approve(address(SPOKE), amount);
    SPOKE.supply({reserveId: reserveId, amount: amount, onBehalfOf: user});
    vm.stopPrank();
  }

  /// @dev OUSD units worth one cbBTC: the oracle has 8 decimals, OUSD 6 and a price of one dollar.
  function _cbBtcValueInOusd() internal view returns (uint256) {
    return ORACLE.getReservePrice(CBBTC_ID) / 100;
  }
}
