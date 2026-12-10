// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {IPool, IACLManager} from 'aave-address-book/AaveV3.sol';

import {DeFiSaverFlashBorrowerBaseTest} from './DeFiSaverFlashBorrowerBaseTest.sol';
import {AaveV3Ethereum_WhitelistDeFiSaverFlashBorrowers_20261209} from './AaveV3Ethereum_WhitelistDeFiSaverFlashBorrowers_20261209.sol';

/**
 * @dev Test for AaveV3Ethereum_WhitelistDeFiSaverFlashBorrowers_20261209
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/AaveV3Ethereum_WhitelistDeFiSaverFlashBorrowers_20261209.t.sol -vv
 */
contract AaveV3Ethereum_WhitelistDeFiSaverFlashBorrowers_20261209_Test is
  DeFiSaverFlashBorrowerBaseTest
{
  // https://etherscan.io/address/0x287778F121F134C66212FB16c9b53eC991D32f5b
  address internal constant DFS_REGISTRY = 0x287778F121F134C66212FB16c9b53eC991D32f5b;

  AaveV3Ethereum_WhitelistDeFiSaverFlashBorrowers_20261209 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26592352);
    proposal = new AaveV3Ethereum_WhitelistDeFiSaverFlashBorrowers_20261209();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Ethereum_WhitelistDeFiSaverFlashBorrowers_20261209',
      AaveV3Ethereum.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Ethereum.POOL, address(proposal), updatedAssets);
  }

  function _payload() internal view override returns (address) {
    return address(proposal);
  }

  function _pool() internal pure override returns (IPool) {
    return AaveV3Ethereum.POOL;
  }

  function _aclManager() internal pure override returns (IACLManager) {
    return AaveV3Ethereum.ACL_MANAGER;
  }

  function _flAction() internal view override returns (address) {
    return proposal.FL_ACTION();
  }

  function _deprecatedFlashBorrowers()
    internal
    view
    override
    returns (address[] memory deprecated)
  {
    deprecated = new address[](2);
    deprecated[0] = proposal.DEPRECATED_FL_AAVE_V3();
    deprecated[1] = proposal.DEPRECATED_FL_ACTION();
  }

  function _dfsRegistry() internal pure override returns (address) {
    return DFS_REGISTRY;
  }

  function _flashLoanAsset() internal pure override returns (address) {
    return AaveV3EthereumAssets.USDC_UNDERLYING;
  }
}
