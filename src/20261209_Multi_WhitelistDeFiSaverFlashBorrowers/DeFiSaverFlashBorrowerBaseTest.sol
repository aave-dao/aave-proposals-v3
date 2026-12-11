// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {FlashBorrowerBaseTest} from 'src/helpers/flash-borrowers/FlashBorrowerBaseTest.sol';
import {IDFSRegistry} from 'src/interfaces/IDFSRegistry.sol';
import {IFLAction} from 'src/interfaces/IFLAction.sol';

/**
 * @dev Shared checks for the DeFi Saver FLAction flash borrower payloads.
 */
abstract contract DeFiSaverFlashBorrowerBaseTest is FlashBorrowerBaseTest {
  /// @dev `FLAction` id in DeFi Saver's DFSRegistry.
  bytes4 internal constant FL_ACTION_ID = bytes4(keccak256('FLAction'));

  function _flAction() internal view virtual returns (address);

  /// @dev DeFi Saver's DFSRegistry on this network.
  function _dfsRegistry() internal pure virtual returns (address);

  function _newFlashBorrowers() internal view override returns (address[] memory added) {
    added = new address[](1);
    added[0] = _flAction();
  }

  function test_flActionInDFSRegistry() public view {
    assertEq(IFLAction(_flAction()).registry(), _dfsRegistry(), 'FLAction registry');
    assertEq(
      IDFSRegistry(_dfsRegistry()).getAddr(FL_ACTION_ID),
      _flAction(),
      'DFSRegistry FLAction'
    );
  }
}
