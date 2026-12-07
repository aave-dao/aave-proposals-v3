// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Mantle, AaveV3MantleAssets} from 'aave-address-book/AaveV3Mantle.sol';
import {MiscMantle} from 'aave-address-book/MiscMantle.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Mantle_November2026FundingUpdate_20261118} from './AaveV3Mantle_November2026FundingUpdate_20261118.sol';

/**
 * @dev Test for AaveV3Mantle_November2026FundingUpdate_20261118
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261118_Multi_November2026FundingUpdate/AaveV3Mantle_November2026FundingUpdate_20261118.t.sol -vv
 */
contract AaveV3Mantle_November2026FundingUpdate_20261118_Test is ProtocolV3TestBase {
  AaveV3Mantle_November2026FundingUpdate_20261118 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mantle'), 104185965);
    proposal = new AaveV3Mantle_November2026FundingUpdate_20261118();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Mantle_November2026FundingUpdate_20261118',
      AaveV3Mantle.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Mantle.POOL, address(proposal), updatedAssets);
  }

  function test_afcAllowances() public {
    address[4] memory tokens = [
      AaveV3MantleAssets.USDT0_A_TOKEN,
      AaveV3MantleAssets.WETH_A_TOKEN,
      AaveV3MantleAssets.USDe_A_TOKEN,
      AaveV3MantleAssets.USDC_A_TOKEN
    ];
    uint256[4] memory allowances = [
      proposal.AFC_USDT0_ALLOWANCE(),
      proposal.AFC_WETH_ALLOWANCE(),
      proposal.AFC_USDE_ALLOWANCE(),
      proposal.AFC_USDC_ALLOWANCE()
    ];

    for (uint256 i = 0; i < tokens.length; i++) {
      assertNotEq(
        IERC20(tokens[i]).allowance(address(AaveV3Mantle.COLLECTOR), MiscMantle.AFC_SAFE),
        allowances[i],
        'AFC allowance should change with this payload'
      );
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Mantle.COLLECTOR), MiscMantle.AFC_SAFE),
        allowances[i],
        'unexpected AFC allowance'
      );
    }
  }
}
