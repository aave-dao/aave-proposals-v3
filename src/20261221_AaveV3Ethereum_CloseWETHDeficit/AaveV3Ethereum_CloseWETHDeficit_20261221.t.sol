// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {MiscEthereum} from 'aave-address-book/MiscEthereum.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Ethereum_CloseWETHDeficit_20261221} from './AaveV3Ethereum_CloseWETHDeficit_20261221.sol';

/**
 * @dev Test for AaveV3Ethereum_CloseWETHDeficit_20261221
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261221_AaveV3Ethereum_CloseWETHDeficit/AaveV3Ethereum_CloseWETHDeficit_20261221.t.sol -vv
 */
contract AaveV3Ethereum_CloseWETHDeficit_20261221_Test is ProtocolV3TestBase {
  AaveV3Ethereum_CloseWETHDeficit_20261221 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26680479);
    proposal = new AaveV3Ethereum_CloseWETHDeficit_20261221();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest('AaveV3Ethereum_CloseWETHDeficit_20261221', AaveV3Ethereum.POOL, address(proposal));
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Ethereum.POOL, address(proposal), updatedAssets);
  }

  function test_wrapEth() public {
    uint256 ethBalanceBefore = address(AaveV3Ethereum.COLLECTOR).balance;
    uint256 wethBalanceBefore = IERC20(AaveV3EthereumAssets.WETH_UNDERLYING).balanceOf(
      address(AaveV3Ethereum.COLLECTOR)
    );
    assertGt(ethBalanceBefore, 0, 'collector should hold ETH to wrap');

    vm.expectEmit(AaveV3EthereumAssets.WETH_UNDERLYING);
    emit IERC20.Transfer(
      GovernanceV3Ethereum.EXECUTOR_LVL_1,
      address(AaveV3Ethereum.COLLECTOR),
      ethBalanceBefore
    );

    executePayload(vm, address(proposal));

    assertEq(address(AaveV3Ethereum.COLLECTOR).balance, 0, 'collector should hold no ETH');
    assertEq(
      IERC20(AaveV3EthereumAssets.WETH_UNDERLYING).balanceOf(address(AaveV3Ethereum.COLLECTOR)),
      wethBalanceBefore + ethBalanceBefore,
      'collector should hold the wrapped ETH as WETH'
    );
    assertEq(
      IERC20(AaveV3EthereumAssets.WETH_UNDERLYING).balanceOf(GovernanceV3Ethereum.EXECUTOR_LVL_1),
      0,
      'executor should hold no WETH'
    );
  }

  function test_ahabWbtcAllowance() public {
    assertEq(
      IERC20(AaveV3EthereumAssets.WBTC_UNDERLYING).allowance(
        address(AaveV3Ethereum.COLLECTOR),
        MiscEthereum.AHAB_SAFE
      ),
      0,
      'Ahab should have no WBTC allowance before execution'
    );

    uint256 allowance = proposal.AHAB_WBTC_ALLOWANCE();
    assertEq(allowance, 30e8, 'allowance should be 30 WBTC');

    vm.expectEmit(AaveV3EthereumAssets.WBTC_UNDERLYING);
    emit IERC20.Approval(address(AaveV3Ethereum.COLLECTOR), MiscEthereum.AHAB_SAFE, allowance);

    executePayload(vm, address(proposal));

    assertEq(
      IERC20(AaveV3EthereumAssets.WBTC_UNDERLYING).allowance(
        address(AaveV3Ethereum.COLLECTOR),
        MiscEthereum.AHAB_SAFE
      ),
      allowance,
      'unexpected Ahab WBTC allowance'
    );
  }
}
