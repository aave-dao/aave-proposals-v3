// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IVotingMachine {
  event GasLimitUpdated(uint256 indexed gasLimit);

  function owner() external view returns (address);

  function getGasLimit() external view returns (uint256);

  function updateGasLimit(uint256 gasLimit) external;
}
