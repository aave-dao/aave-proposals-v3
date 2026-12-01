// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Optimism, AaveV3OptimismAssets} from 'aave-address-book/AaveV3Optimism.sol';
import {MiscOptimism} from 'aave-address-book/MiscOptimism.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Optimism_November2026FundingUpdate_20261118} from './AaveV3Optimism_November2026FundingUpdate_20261118.sol';

/**
 * @dev Test for AaveV3Optimism_November2026FundingUpdate_20261118
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261118_Multi_November2026FundingUpdate/AaveV3Optimism_November2026FundingUpdate_20261118.t.sol -vv
 */
contract AaveV3Optimism_November2026FundingUpdate_20261118_Test is ProtocolV3TestBase {
  AaveV3Optimism_November2026FundingUpdate_20261118 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('optimism'), 160246727);
    proposal = new AaveV3Optimism_November2026FundingUpdate_20261118();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Optimism_November2026FundingUpdate_20261118',
      AaveV3Optimism.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Optimism.POOL, address(proposal), updatedAssets);
  }

  function test_afcAllowances() public {
    address[2] memory tokens = [
      AaveV3OptimismAssets.WETH_A_TOKEN,
      AaveV3OptimismAssets.wstETH_A_TOKEN
    ];
    uint256[2] memory allowances = [
      proposal.AFC_AWETH_ALLOWANCE(),
      proposal.AFC_AWSTETH_ALLOWANCE()
    ];

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Optimism.COLLECTOR), MiscOptimism.AFC_SAFE),
        0,
        'AFC should have no allowance before execution'
      );
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Optimism.COLLECTOR), MiscOptimism.AFC_SAFE),
        allowances[i],
        'unexpected AFC allowance'
      );
    }
  }
}
