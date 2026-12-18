// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IVotingMachine
 * @author BGD Labs
 * @notice Interface of the governance v3 VotingMachine contract
 * @dev Adapted from https://github.com/aave-dao/aave-governance-v3/blob/497226efad1ca3723074034c8341fb90931fc2b2/src/contracts/voting/interfaces/IVotingMachine.sol
 * @dev Adapted from https://github.com/aave-dao/aave-governance-v3/blob/497226efad1ca3723074034c8341fb90931fc2b2/src/contracts/voting/interfaces/IVotingMachineWithProofs.sol
 */
interface IVotingMachine {
  struct ProposalWithoutVotes {
    uint256 id;
    bool sentToGovernance;
    uint40 startTime;
    uint40 endTime;
    uint40 votingClosedAndSentTimestamp;
    uint128 forVotes;
    uint128 againstVotes;
    uint256 creationBlockNumber;
    uint256 votingClosedAndSentBlockNumber;
  }

  event GasLimitUpdated(uint256 indexed gasLimit);

  function owner() external view returns (address);

  function getGasLimit() external view returns (uint256);

  function updateGasLimit(uint256 gasLimit) external;

  function getProposalById(uint256 proposalId) external view returns (ProposalWithoutVotes memory);

  function closeAndSendVote(uint256 proposalId) external;
}
