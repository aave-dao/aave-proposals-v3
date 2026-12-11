// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Avalanche, AaveV3AvalancheAssets} from 'aave-address-book/AaveV3Avalanche.sol';
import {IPool, IACLManager} from 'aave-address-book/AaveV3.sol';

import {DeFiSaverFlashBorrowerBaseTest} from './DeFiSaverFlashBorrowerBaseTest.sol';
import {AaveV3Avalanche_WhitelistDeFiSaverFlashBorrowers_20261209} from './AaveV3Avalanche_WhitelistDeFiSaverFlashBorrowers_20261209.sol';

/**
 * @dev Test for AaveV3Avalanche_WhitelistDeFiSaverFlashBorrowers_20261209
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Avalanche_WhitelistDeFiSaverFlashBorrowers_20261209.t.sol -vv
 */
contract AaveV3Avalanche_WhitelistDeFiSaverFlashBorrowers_20261209_Test is
  DeFiSaverFlashBorrowerBaseTest
{
  // https://snowtrace.io/address/0x3f45907861127fE6Ac657ff56e860026Fb7e16d1
  address internal constant DFS_REGISTRY = 0x3f45907861127fE6Ac657ff56e860026Fb7e16d1;

  AaveV3Avalanche_WhitelistDeFiSaverFlashBorrowers_20261209 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('avalanche'), 102654983);
    proposal = new AaveV3Avalanche_WhitelistDeFiSaverFlashBorrowers_20261209();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Avalanche_WhitelistDeFiSaverFlashBorrowers_20261209',
      AaveV3Avalanche.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Avalanche.POOL, address(proposal), updatedAssets);
  }

  function _payload() internal view override returns (address) {
    return address(proposal);
  }

  function _pool() internal pure override returns (IPool) {
    return AaveV3Avalanche.POOL;
  }

  function _aclManager() internal pure override returns (IACLManager) {
    return AaveV3Avalanche.ACL_MANAGER;
  }

  function _flAction() internal view override returns (address) {
    return proposal.FL_ACTION();
  }

  function _deprecatedFlashBorrowers()
    internal
    pure
    override
    returns (address[] memory deprecated)
  {
    deprecated = new address[](0);
  }

  function _dfsRegistry() internal pure override returns (address) {
    return DFS_REGISTRY;
  }

  function _flashLoanAsset() internal pure override returns (address) {
    return AaveV3AvalancheAssets.USDC_UNDERLYING;
  }
}
