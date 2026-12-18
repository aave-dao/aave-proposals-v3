// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IFLAction
 * @notice DeFi Saver flash loan action
 * @dev Adapted from https://github.com/defisaver/defisaver-v3-contracts/blob/25b9372677ce6c8d77cd4d76e266332896115eb5/contracts/actions/ActionBase.sol
 */
interface IFLAction {
  function registry() external view returns (address);
}
