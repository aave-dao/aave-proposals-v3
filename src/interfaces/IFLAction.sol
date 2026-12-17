// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IFLAction
 * @notice DeFi Saver flash loan action
 */
interface IFLAction {
  function registry() external view returns (address);
}
