// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IDFSRegistry
 * @notice DeFi Saver registry that maps contract ids to their current addresses
 * @dev Adapted from https://github.com/defisaver/defisaver-v3-contracts/blob/25b9372677ce6c8d77cd4d76e266332896115eb5/contracts/interfaces/core/IDFSRegistry.sol
 */
interface IDFSRegistry {
  function getAddr(bytes4 id) external view returns (address);
}
