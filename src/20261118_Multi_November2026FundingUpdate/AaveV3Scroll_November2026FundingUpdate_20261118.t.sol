// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Scroll, AaveV3ScrollAssets} from 'aave-address-book/AaveV3Scroll.sol';
import {MiscScroll} from 'aave-address-book/MiscScroll.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Scroll_November2026FundingUpdate_20261118} from './AaveV3Scroll_November2026FundingUpdate_20261118.sol';

/**
 * @dev Test for AaveV3Scroll_November2026FundingUpdate_20261118
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261118_Multi_November2026FundingUpdate/AaveV3Scroll_November2026FundingUpdate_20261118.t.sol -vv
 */
contract AaveV3Scroll_November2026FundingUpdate_20261118_Test is ProtocolV3TestBase {
  AaveV3Scroll_November2026FundingUpdate_20261118 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('scroll'), 36338060);
    proposal = new AaveV3Scroll_November2026FundingUpdate_20261118();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Scroll_November2026FundingUpdate_20261118',
      AaveV3Scroll.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Scroll.POOL, address(proposal), updatedAssets);
  }

  function test_afcAllowances() public {
    address[4] memory tokens = [
      AaveV3ScrollAssets.USDC_UNDERLYING,
      AaveV3ScrollAssets.WETH_UNDERLYING,
      AaveV3ScrollAssets.weETH_UNDERLYING,
      AaveV3ScrollAssets.wstETH_UNDERLYING
    ];
    uint256[4] memory allowances = [
      proposal.AFC_USDC_ALLOWANCE(),
      proposal.AFC_WETH_ALLOWANCE(),
      proposal.AFC_WEETH_ALLOWANCE(),
      proposal.AFC_WSTETH_ALLOWANCE()
    ];

    for (uint256 i = 0; i < tokens.length; i++) {
      assertNotEq(
        IERC20(tokens[i]).allowance(address(AaveV3Scroll.COLLECTOR), MiscScroll.AFC_SAFE),
        allowances[i],
        'AFC allowance should change with this payload'
      );
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Scroll.COLLECTOR), MiscScroll.AFC_SAFE),
        allowances[i],
        'unexpected AFC allowance'
      );
    }
  }
}
