// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovernanceV3Avalanche} from 'aave-address-book/GovernanceV3Avalanche.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {IVotingMachine} from 'src/interfaces/IVotingMachine.sol';

/**
 * @title Maintenance: Raise Vote Result Gas Limit on Avalanche and Polygon Voting Machines
 * @author Aave Labs
 * - Snapshot: direct-to-aip
 * - Discussion: https://governance.aave.com/t/TODO
 */
contract AaveV3Avalanche_MaintenanceRaiseVoteResultGasLimit_20261214 is IProposalGenericExecutor {
  uint256 public constant NEW_GAS_LIMIT = 600_000;

  function execute() external {
    IVotingMachine(GovernanceV3Avalanche.VOTING_MACHINE).updateGasLimit(NEW_GAS_LIMIT);
  }
}
