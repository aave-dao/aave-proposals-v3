// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {IPool, IACLManager} from 'aave-address-book/AaveV3.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';

/**
 * @dev Flash loan receiver that repays principal plus premium and records the premium charged.
 */
contract PremiumRecordingReceiver {
  uint256 public lastPremium;

  function executeOperation(
    address[] calldata assets,
    uint256[] calldata amounts,
    uint256[] calldata premiums,
    address,
    bytes calldata
  ) external returns (bool) {
    lastPremium = premiums[0];
    IERC20(assets[0]).approve(msg.sender, amounts[0] + premiums[0]);
    return true;
  }
}

/**
 * @notice Shared checks for payloads that add and remove Aave V3 flash borrowers.
 * @dev Per-market tests supply the market and the borrowers through the virtual functions.
 */
abstract contract FlashBorrowerBaseTest is ProtocolV3TestBase {
  function _payload() internal view virtual returns (address);

  function _pool() internal view virtual returns (IPool);

  function _aclManager() internal view virtual returns (IACLManager);

  /// @dev Flash borrowers added by the payload.
  function _newFlashBorrowers() internal view virtual returns (address[] memory);

  /// @dev Flash borrowers removed by the payload. Empty where nothing is removed.
  function _deprecatedFlashBorrowers() internal view virtual returns (address[] memory);

  /// @dev Asset used to check the flash loan premium.
  function _flashLoanAsset() internal view virtual returns (address);

  function test_isFlashBorrower() public {
    address[] memory added = _newFlashBorrowers();
    address[] memory deprecated = _deprecatedFlashBorrowers();
    assertGt(added.length + deprecated.length, 0, 'no flash borrowers to check');

    for (uint256 i; i < added.length; i++) {
      assertFalse(_aclManager().isFlashBorrower(added[i]), 'new borrower whitelisted before');
    }
    for (uint256 i; i < deprecated.length; i++) {
      assertTrue(_aclManager().isFlashBorrower(deprecated[i]), 'deprecated not whitelisted before');
    }

    GovV3Helpers.executePayload(vm, _payload());

    for (uint256 i; i < added.length; i++) {
      assertTrue(_aclManager().isFlashBorrower(added[i]), 'new borrower not whitelisted after');
    }
    for (uint256 i; i < deprecated.length; i++) {
      assertFalse(_aclManager().isFlashBorrower(deprecated[i]), 'deprecated whitelisted after');
    }
  }

  function test_flashLoanPremium(uint256 amount) public {
    amount = bound(amount, 1, _availableLiquidity());
    address[] memory added = _newFlashBorrowers();
    address[] memory deprecated = _deprecatedFlashBorrowers();
    uint256 premiumTotal = _pool().FLASHLOAN_PREMIUM_TOTAL();
    assertGt(premiumTotal, 0, 'flash loan premium is zero');

    for (uint256 i; i < added.length; i++) {
      assertEq(
        _premiumPaidBy(added[i], amount),
        _expectedPremium(amount, premiumTotal),
        'new borrower premium before'
      );
    }
    for (uint256 i; i < deprecated.length; i++) {
      assertEq(_premiumPaidBy(deprecated[i], amount), 0, 'deprecated premium before');
    }

    GovV3Helpers.executePayload(vm, _payload());

    for (uint256 i; i < added.length; i++) {
      assertEq(_premiumPaidBy(added[i], amount), 0, 'new borrower premium after');
    }
    for (uint256 i; i < deprecated.length; i++) {
      assertEq(
        _premiumPaidBy(deprecated[i], amount),
        _expectedPremium(amount, premiumTotal),
        'deprecated premium after'
      );
    }
  }

  /// @dev Max flash loan amount: the reserve's virtual balance, capped by the aToken's balance.
  function _availableLiquidity() internal view returns (uint256) {
    address asset = _flashLoanAsset();
    uint256 virtualBalance = _pool().getVirtualUnderlyingBalance(asset);
    uint256 aTokenBalance = IERC20(asset).balanceOf(_pool().getReserveAToken(asset));
    return virtualBalance < aTokenBalance ? virtualBalance : aTokenBalance;
  }

  /// @dev The pool rounds the premium up.
  function _expectedPremium(uint256 amount, uint256 premiumTotal) internal pure returns (uint256) {
    return (amount * premiumTotal + 1e4 - 1) / 1e4;
  }

  /// @dev Takes a flash loan as `initiator` and returns the premium the pool charged.
  function _premiumPaidBy(address initiator, uint256 amount) internal returns (uint256) {
    PremiumRecordingReceiver receiver = new PremiumRecordingReceiver();
    address asset = _flashLoanAsset();
    // covers the premium when the initiator is not a flash borrower
    deal(asset, address(receiver), amount);

    address[] memory assets = new address[](1);
    assets[0] = asset;
    uint256[] memory amounts = new uint256[](1);
    amounts[0] = amount;
    uint256[] memory modes = new uint256[](1);

    vm.prank(initiator);
    _pool().flashLoan(address(receiver), assets, amounts, modes, initiator, '', 0);

    return receiver.lastPremium();
  }
}
