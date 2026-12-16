// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Vm} from 'forge-std/Vm.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {GovernanceV3Avalanche} from 'aave-address-book/GovernanceV3Avalanche.sol';
import {IVotingMachine} from 'src/interfaces/IVotingMachine.sol';
import {VoteResultDeliveryTestBase, Envelope, Transaction} from './VoteResultDeliveryTestBase.sol';
import {AaveV3Avalanche_MaintenanceRaiseVoteResultGasLimit_20261214} from './AaveV3Avalanche_MaintenanceRaiseVoteResultGasLimit_20261214.sol';

interface ICrossChainForwarder {
  function forwardMessage(
    uint256 destinationChainId,
    address destination,
    uint256 gasLimit,
    bytes memory message
  ) external returns (bytes32, bytes32);
}

/**
 * @dev Closes the live Avalanche vote of Ethereum proposal 558, captures the a.DI transaction the
 * Avalanche CrossChainController bridges, and replays it on Ethereum under Osaka and Amsterdam.
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261214_Multi_MaintenanceRaiseVoteResultGasLimit/VoteResultDeliveryAvalanche.t.sol -vv
 */
contract VoteResultDeliveryAvalancheTest is VoteResultDeliveryTestBase {
  uint256 internal constant PROPOSAL_ID = 558;
  bytes32 internal constant FORWARDING_ATTEMPTED =
    keccak256(
      'TransactionForwardingAttempted(bytes32,bytes32,bytes,uint256,address,address,bool,bytes)'
    );

  uint256 internal avalancheFork;

  function setUp() public {
    avalancheFork = vm.createFork(vm.rpcUrl('avalanche'), 103088593);
    ethereumFork = vm.createFork(vm.rpcUrl('mainnet'), 26637500);
  }

  /// forge-config: default.hardfork = "osaka"
  function test_osaka_currentGasLimit_delivers() public {
    _checkDelivers({executePayload: false, expectedGasLimit: CURRENT_GAS_LIMIT});
  }

  /// forge-config: default.hardfork = "osaka"
  function test_osaka_newGasLimit_delivers() public {
    _checkDelivers({executePayload: true, expectedGasLimit: NEW_GAS_LIMIT});
  }

  /// forge-config: default.hardfork = "amsterdam"
  function test_amsterdam_currentGasLimit_firstConfirmationOutOfGas() public {
    _checkFirstConfirmationOutOfGas();
  }

  /// forge-config: default.hardfork = "amsterdam"
  function test_amsterdam_newGasLimit_delivers() public {
    _checkDelivers({executePayload: true, expectedGasLimit: NEW_GAS_LIMIT});
  }

  /// forge-config: default.hardfork = "amsterdam"
  function test_amsterdam_gapGasLimit_confirmsWithoutDelivery() public {
    _checkConfirmsWithoutDelivery();
  }

  function _originChainId() internal pure override returns (uint256) {
    return 43114;
  }

  function _originCrossChainController() internal pure override returns (address) {
    return GovernanceV3Avalanche.CROSS_CHAIN_CONTROLLER;
  }

  function _votingPortal() internal pure override returns (address) {
    return GovernanceV3Ethereum.VOTING_PORTAL_ETH_AVAX;
  }

  function _adapters() internal pure override returns (address[] memory adapters) {
    adapters = new address[](2);
    adapters[0] = ETH_CCIP_ADAPTER;
    adapters[1] = ETH_LZ_ADAPTER;
  }

  function _voteResult(bool executePayload) internal override returns (VoteResult memory result) {
    vm.selectFork(avalancheFork);
    IVotingMachine votingMachine = IVotingMachine(GovernanceV3Avalanche.VOTING_MACHINE);
    if (executePayload) {
      GovV3Helpers.executePayload(
        vm,
        address(new AaveV3Avalanche_MaintenanceRaiseVoteResultGasLimit_20261214())
      );
    }
    result.gasLimit = votingMachine.getGasLimit();
    result.proposalId = PROPOSAL_ID;

    uint256 voteEnd = votingMachine.getProposalById(PROPOSAL_ID).endTime;
    vm.warp(voteEnd + 1);

    vm.expectCall(
      GovernanceV3Avalanche.CROSS_CHAIN_CONTROLLER,
      abi.encodeWithSelector(
        ICrossChainForwarder.forwardMessage.selector,
        1,
        GovernanceV3Ethereum.VOTING_PORTAL_ETH_AVAX,
        result.gasLimit
      )
    );
    vm.recordLogs();
    votingMachine.closeAndSendVote(PROPOSAL_ID);
    Vm.Log[] memory logs = vm.getRecordedLogs();
    uint256 forwards;
    for (uint256 i = 0; i < logs.length; i++) {
      if (
        logs[i].emitter == GovernanceV3Avalanche.CROSS_CHAIN_CONTROLLER &&
        logs[i].topics[0] == FORWARDING_ATTEMPTED
      ) {
        // topics[3] is the indexed adapterSuccessful flag
        assertEq(logs[i].topics[3], bytes32(uint256(1)), 'forward to Ethereum failed');
        (, bytes memory encodedTransaction, , , ) = abi.decode(
          logs[i].data,
          (bytes32, bytes, uint256, address, bytes)
        );
        if (forwards == 0) result.encodedTransaction = encodedTransaction;
        assertEq(encodedTransaction, result.encodedTransaction);
        forwards++;
      }
    }
    // the Avalanche CCC forwards over its optimal bandwidth (2 of 3 adapters), matching Ethereum's required confirmations
    assertEq(forwards, _adapters().length);
    result.envelope = abi.decode(
      abi.decode(result.encodedTransaction, (Transaction)).encodedEnvelope,
      (Envelope)
    );

    vm.selectFork(ethereumFork);
    vm.warp(voteEnd + 1);
  }
}
