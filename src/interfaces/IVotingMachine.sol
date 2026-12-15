// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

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
