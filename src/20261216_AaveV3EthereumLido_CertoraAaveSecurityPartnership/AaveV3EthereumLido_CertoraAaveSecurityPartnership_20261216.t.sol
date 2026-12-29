// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3EthereumLido, AaveV3EthereumLidoAssets} from 'aave-address-book/AaveV3EthereumLido.sol';
import {ICollector} from 'aave-v3-origin/contracts/treasury/ICollector.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3EthereumLido_CertoraAaveSecurityPartnership_20261216} from './AaveV3EthereumLido_CertoraAaveSecurityPartnership_20261216.sol';

/**
 * @dev Test for AaveV3EthereumLido_CertoraAaveSecurityPartnership_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_AaveV3EthereumLido_CertoraAaveSecurityPartnership/AaveV3EthereumLido_CertoraAaveSecurityPartnership_20261216.t.sol -vv
 */
contract AaveV3EthereumLido_CertoraAaveSecurityPartnership_20261216_Test is ProtocolV3TestBase {
  IERC20 internal constant A_GHO = IERC20(AaveV3EthereumLidoAssets.GHO_A_TOKEN);

  AaveV3EthereumLido_CertoraAaveSecurityPartnership_20261216 internal proposal;
  address internal certora;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26642844);
    proposal = new AaveV3EthereumLido_CertoraAaveSecurityPartnership_20261216();
    certora = proposal.CERTORA();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3EthereumLido_CertoraAaveSecurityPartnership_20261216',
      AaveV3EthereumLido.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3EthereumLido.POOL, address(proposal), updatedAssets);
  }

  function test_termConstants() public view {
    assertEq(proposal.TERM_END() - proposal.TERM_START(), 365 days);
    assertEq(proposal.TOTAL_AMOUNT(), 2_100_000e18);
  }

  function test_paymentAtForkBlock() public {
    assertEq(_expectedAccrued(), 215_833.266742770167427701e18);
    _assertPayment();
  }

  function test_paymentAfterDelayedExecution() public {
    vm.warp(1798761600); // 2027-01-01 00:00:00 UTC
    _assertPayment();
  }

  function test_paymentPreservesExistingAllowance() public {
    uint256 preExistingAllowance = 50_000e18;
    vm.prank(address(AaveV3EthereumLido.COLLECTOR));
    A_GHO.approve(certora, preExistingAllowance);

    uint256 expectedAccrued = _expectedAccrued();
    executePayload(vm, address(proposal));

    assertEq(
      A_GHO.allowance(address(AaveV3EthereumLido.COLLECTOR), certora),
      preExistingAllowance + expectedAccrued
    );
  }

  function test_accruedAllowanceClaimable() public {
    uint256 expectedAccrued = _expectedAccrued();
    executePayload(vm, address(proposal));

    uint256 balanceBefore = A_GHO.balanceOf(certora);
    vm.prank(certora);
    A_GHO.transferFrom(address(AaveV3EthereumLido.COLLECTOR), certora, expectedAccrued);

    assertApproxEqAbs(A_GHO.balanceOf(certora), balanceBefore + expectedAccrued, 1);
    assertEq(A_GHO.allowance(address(AaveV3EthereumLido.COLLECTOR), certora), 0);
  }

  function test_streamFullyVestedAtTermEnd() public {
    uint256 streamId = AaveV3EthereumLido.COLLECTOR.getNextStreamId();
    executePayload(vm, address(proposal));
    (, , uint256 deposit, , , , , ) = AaveV3EthereumLido.COLLECTOR.getStream(streamId);

    vm.warp(proposal.TERM_END() - 1);
    assertLt(AaveV3EthereumLido.COLLECTOR.balanceOf(streamId, certora), deposit);

    vm.warp(proposal.TERM_END() + 30 days);
    assertEq(AaveV3EthereumLido.COLLECTOR.balanceOf(streamId, certora), deposit);

    uint256 balanceBefore = A_GHO.balanceOf(certora);
    vm.prank(certora);
    AaveV3EthereumLido.COLLECTOR.withdrawFromStream(streamId, deposit);
    assertApproxEqAbs(A_GHO.balanceOf(certora), balanceBefore + deposit, 1);

    vm.expectRevert(ICollector.StreamDoesNotExist.selector);
    AaveV3EthereumLido.COLLECTOR.getStream(streamId);
  }

  function _expectedAccrued() internal view returns (uint256) {
    return
      (proposal.TOTAL_AMOUNT() * (block.timestamp - proposal.TERM_START())) /
      (proposal.TERM_END() - proposal.TERM_START());
  }

  function _assertPayment() internal {
    uint256 streamId = AaveV3EthereumLido.COLLECTOR.getNextStreamId();
    uint256 expectedAccrued = _expectedAccrued();
    uint256 allowanceBefore = A_GHO.allowance(address(AaveV3EthereumLido.COLLECTOR), certora);
    uint256 executionTime = block.timestamp;

    vm.expectRevert(ICollector.StreamDoesNotExist.selector);
    AaveV3EthereumLido.COLLECTOR.getStream(streamId);

    executePayload(vm, address(proposal));

    uint256 accrued = A_GHO.allowance(address(AaveV3EthereumLido.COLLECTOR), certora) -
      allowanceBefore;
    assertEq(accrued, expectedAccrued);

    (
      address sender,
      address recipient,
      uint256 deposit,
      address token,
      uint256 startTime,
      uint256 stopTime,
      ,

    ) = AaveV3EthereumLido.COLLECTOR.getStream(streamId);
    uint256 duration = proposal.TERM_END() - executionTime;

    assertEq(sender, address(AaveV3EthereumLido.COLLECTOR));
    assertEq(recipient, certora);
    assertEq(token, address(A_GHO));
    assertEq(startTime, executionTime);
    assertEq(stopTime, proposal.TERM_END());
    assertEq(AaveV3EthereumLido.COLLECTOR.getNextStreamId(), streamId + 1);

    // stream deposit is rounded down to a multiple of its duration by CollectorUtils
    assertEq(deposit % duration, 0);
    assertLe(accrued + deposit, proposal.TOTAL_AMOUNT());
    assertGt(accrued + deposit, proposal.TOTAL_AMOUNT() - duration);
  }
}
