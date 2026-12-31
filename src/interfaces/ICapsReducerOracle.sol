// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title ICapsReducerOracle
 * @author LlamaRisk
 * @notice Getter of the LlamaGuard Caps reducer oracle (`CapsReducerOracle`) used by the activation tests.
 * @dev Adapted from https://github.com/llama-risk/llamaguard-contracts/blob/148c22b109247fe8f457ee13dc9bc1ca5b26fabb/src/caps-oracle/interfaces/ICapsReducerOracle.sol
 */
interface ICapsReducerOracle {
  function RVM() external view returns (address);
}
