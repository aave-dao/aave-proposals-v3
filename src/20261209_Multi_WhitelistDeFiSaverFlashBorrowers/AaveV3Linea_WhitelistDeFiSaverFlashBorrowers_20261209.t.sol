// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Linea, AaveV3LineaAssets} from 'aave-address-book/AaveV3Linea.sol';
import {IPool, IACLManager} from 'aave-address-book/AaveV3.sol';

import {DeFiSaverFlashBorrowerBaseTest} from './DeFiSaverFlashBorrowerBaseTest.sol';
import {AaveV3Linea_WhitelistDeFiSaverFlashBorrowers_20261209} from './AaveV3Linea_WhitelistDeFiSaverFlashBorrowers_20261209.sol';

/**
 * @dev Test for AaveV3Linea_WhitelistDeFiSaverFlashBorrowers_20261209
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Linea_WhitelistDeFiSaverFlashBorrowers_20261209.t.sol -vv
 */
contract AaveV3Linea_WhitelistDeFiSaverFlashBorrowers_20261209_Test is
  DeFiSaverFlashBorrowerBaseTest
{
  // https://lineascan.build/address/0x09fBeC68D216667C3262211D2E5609578951dCE0
  address internal constant DFS_REGISTRY = 0x09fBeC68D216667C3262211D2E5609578951dCE0;

  AaveV3Linea_WhitelistDeFiSaverFlashBorrowers_20261209 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('linea'), 32852096);
    proposal = new AaveV3Linea_WhitelistDeFiSaverFlashBorrowers_20261209();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Linea_WhitelistDeFiSaverFlashBorrowers_20261209',
      AaveV3Linea.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Linea.POOL, address(proposal), updatedAssets);
  }

  function _payload() internal view override returns (address) {
    return address(proposal);
  }

  function _pool() internal pure override returns (IPool) {
    return AaveV3Linea.POOL;
  }

  function _aclManager() internal pure override returns (IACLManager) {
    return AaveV3Linea.ACL_MANAGER;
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
    return AaveV3LineaAssets.USDC_UNDERLYING;
  }
}
