// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Base, AaveV3BaseAssets} from 'aave-address-book/AaveV3Base.sol';
import {MiscBase} from 'aave-address-book/MiscBase.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Base_November2026FundingUpdate_20261118} from './AaveV3Base_November2026FundingUpdate_20261118.sol';

/**
 * @dev Test for AaveV3Base_November2026FundingUpdate_20261118
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261118_Multi_November2026FundingUpdate/AaveV3Base_November2026FundingUpdate_20261118.t.sol -vv
 */
contract AaveV3Base_November2026FundingUpdate_20261118_Test is ProtocolV3TestBase {
  AaveV3Base_November2026FundingUpdate_20261118 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('base'), 64509461);
    proposal = new AaveV3Base_November2026FundingUpdate_20261118();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Base_November2026FundingUpdate_20261118',
      AaveV3Base.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Base.POOL, address(proposal), updatedAssets);
  }

  function test_afcAllowances() public {
    address[5] memory tokens = [
      AaveV3BaseAssets.WETH_UNDERLYING,
      AaveV3BaseAssets.WETH_A_TOKEN,
      AaveV3BaseAssets.weETH_A_TOKEN,
      AaveV3BaseAssets.cbETH_A_TOKEN,
      AaveV3BaseAssets.wstETH_A_TOKEN
    ];
    uint256[5] memory allowances = [
      proposal.AFC_WETH_ALLOWANCE(),
      proposal.AFC_AWETH_ALLOWANCE(),
      proposal.AFC_AWEETH_ALLOWANCE(),
      proposal.AFC_ACBETH_ALLOWANCE(),
      proposal.AFC_AWSTETH_ALLOWANCE()
    ];

    for (uint256 i = 0; i < tokens.length; i++) {
      assertNotEq(
        IERC20(tokens[i]).allowance(address(AaveV3Base.COLLECTOR), MiscBase.AFC_SAFE),
        allowances[i],
        'AFC allowance should change with this payload'
      );
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Base.COLLECTOR), MiscBase.AFC_SAFE),
        allowances[i],
        'unexpected AFC allowance'
      );
    }
  }

  function test_wrapEth() public {
    uint256 ethBalanceBefore = address(AaveV3Base.COLLECTOR).balance;
    uint256 wethBalanceBefore = IERC20(AaveV3BaseAssets.WETH_UNDERLYING).balanceOf(
      address(AaveV3Base.COLLECTOR)
    );
    assertGt(ethBalanceBefore, 0, 'collector should hold ETH to wrap');

    executePayload(vm, address(proposal));

    assertEq(address(AaveV3Base.COLLECTOR).balance, 0, 'collector should hold no ETH');
    assertEq(
      IERC20(AaveV3BaseAssets.WETH_UNDERLYING).balanceOf(address(AaveV3Base.COLLECTOR)),
      wethBalanceBefore + ethBalanceBefore,
      'collector should hold the wrapped ETH as WETH'
    );
    assertLe(
      IERC20(AaveV3BaseAssets.WETH_UNDERLYING).balanceOf(address(AaveV3Base.COLLECTOR)),
      proposal.AFC_WETH_ALLOWANCE(),
      'WETH allowance should cover the wrapped balance'
    );
  }
}
