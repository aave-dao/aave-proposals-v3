// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Arbitrum, AaveV3ArbitrumAssets} from 'aave-address-book/AaveV3Arbitrum.sol';
import {MiscArbitrum} from 'aave-address-book/MiscArbitrum.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Arbitrum_November2026FundingUpdate_20261118} from './AaveV3Arbitrum_November2026FundingUpdate_20261118.sol';

/**
 * @dev Test for AaveV3Arbitrum_November2026FundingUpdate_20261118
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261118_Multi_November2026FundingUpdate/AaveV3Arbitrum_November2026FundingUpdate_20261118.t.sol -vv
 */
contract AaveV3Arbitrum_November2026FundingUpdate_20261118_Test is ProtocolV3TestBase {
  AaveV3Arbitrum_November2026FundingUpdate_20261118 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('arbitrum'), 527804174);
    proposal = new AaveV3Arbitrum_November2026FundingUpdate_20261118();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Arbitrum_November2026FundingUpdate_20261118',
      AaveV3Arbitrum.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Arbitrum.POOL, address(proposal), updatedAssets);
  }

  function test_afcAllowances() public {
    address[5] memory tokens = [
      AaveV3ArbitrumAssets.GHO_UNDERLYING,
      AaveV3ArbitrumAssets.WETH_UNDERLYING,
      AaveV3ArbitrumAssets.WETH_A_TOKEN,
      AaveV3ArbitrumAssets.rETH_A_TOKEN,
      AaveV3ArbitrumAssets.wstETH_A_TOKEN
    ];
    uint256[5] memory allowances = [
      proposal.AFC_GHO_ALLOWANCE(),
      proposal.AFC_WETH_ALLOWANCE(),
      proposal.AFC_AWETH_ALLOWANCE(),
      proposal.AFC_ARETH_ALLOWANCE(),
      proposal.AFC_AWSTETH_ALLOWANCE()
    ];

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Arbitrum.COLLECTOR), MiscArbitrum.AFC_SAFE),
        0,
        'AFC should have no allowance before execution'
      );
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Arbitrum.COLLECTOR), MiscArbitrum.AFC_SAFE),
        allowances[i],
        'unexpected AFC allowance'
      );
    }
  }

  function test_wrapEth() public {
    uint256 ethBalanceBefore = address(AaveV3Arbitrum.COLLECTOR).balance;
    uint256 wethBalanceBefore = IERC20(AaveV3ArbitrumAssets.WETH_UNDERLYING).balanceOf(
      address(AaveV3Arbitrum.COLLECTOR)
    );
    assertGt(ethBalanceBefore, 0, 'collector should hold ETH to wrap');

    executePayload(vm, address(proposal));

    assertEq(address(AaveV3Arbitrum.COLLECTOR).balance, 0, 'collector should hold no ETH');
    assertEq(
      IERC20(AaveV3ArbitrumAssets.WETH_UNDERLYING).balanceOf(address(AaveV3Arbitrum.COLLECTOR)),
      wethBalanceBefore + ethBalanceBefore,
      'collector should hold the wrapped ETH as WETH'
    );
    assertLe(
      IERC20(AaveV3ArbitrumAssets.WETH_UNDERLYING).balanceOf(address(AaveV3Arbitrum.COLLECTOR)),
      proposal.AFC_WETH_ALLOWANCE(),
      'WETH allowance should cover the wrapped balance'
    );
  }
}
