// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IDFSRegistry
 * @notice DeFi Saver registry that maps contract ids to their current addresses
 */
interface IDFSRegistry {
  function getAddr(bytes4 id) external view returns (address);
}
