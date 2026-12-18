// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title ICapsBorrowForwarder
 * @author LlamaRisk
 * @notice Getters and the borrow call of the LlamaGuard Caps borrow forwarder (`CapsBorrowForwarder`) used by the
 *         activation tests.
 * @dev Adapted from https://github.com/llama-risk/llamaguard-contracts/blob/148c22b109247fe8f457ee13dc9bc1ca5b26fabb/src/caps-oracle/interfaces/ICapsBorrowForwarder.sol
 */
interface ICapsBorrowForwarder {
  /// @notice `raiseCapAndBorrow` was called by an account outside the caller allowlist.
  error NotCaller(address caller);

  function POOL() external view returns (address);

  function CONFIG_ENGINE() external view returns (address);

  function RVM() external view returns (address);

  function isCaller(address account) external view returns (bool);

  function maxRaiseBuffers() external view returns (uint256);

  function minRaiseDelay() external view returns (uint256);

  function raiseCapAndBorrow(address asset, uint256 amount, address onBehalfOf) external;
}
