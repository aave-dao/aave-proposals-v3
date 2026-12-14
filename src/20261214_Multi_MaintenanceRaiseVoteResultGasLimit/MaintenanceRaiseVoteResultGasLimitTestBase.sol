// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IPool} from 'aave-address-book/AaveV3.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {IVotingMachine} from 'src/interfaces/IVotingMachine.sol';

interface IGasLimitProposal is IProposalGenericExecutor {
  function NEW_GAS_LIMIT() external view returns (uint256);
}

abstract contract MaintenanceRaiseVoteResultGasLimitTestBase is ProtocolV3TestBase {
  uint256 internal constant CURRENT_GAS_LIMIT = 250_000;
  uint256 internal constant EXPECTED_GAS_LIMIT = 600_000;

  IGasLimitProposal internal proposal;

  function _createFork() internal virtual;

  function _deployProposal() internal virtual returns (IGasLimitProposal);

  function _POOL() internal pure virtual returns (IPool);

  function _VOTING_MACHINE() internal pure virtual returns (IVotingMachine);

  function _EXECUTOR_LVL_1() internal pure virtual returns (address);

  function _reportName() internal pure virtual returns (string memory);

  function setUp() public {
    _createFork();
    proposal = _deployProposal();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(_reportName(), _POOL(), address(proposal));
  }

  function test_gasLimitUpdated() public {
    IVotingMachine votingMachine = _VOTING_MACHINE();
    assertEq(votingMachine.owner(), _EXECUTOR_LVL_1());
    assertEq(votingMachine.getGasLimit(), CURRENT_GAS_LIMIT);
    assertEq(proposal.NEW_GAS_LIMIT(), EXPECTED_GAS_LIMIT);

    vm.expectEmit(address(votingMachine));
    emit IVotingMachine.GasLimitUpdated(EXPECTED_GAS_LIMIT);
    executePayload(vm, address(proposal));

    assertEq(votingMachine.getGasLimit(), EXPECTED_GAS_LIMIT);
  }
}
