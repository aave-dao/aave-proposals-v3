// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title ICapsReducerOracle
 * @author LlamaRisk
 * @notice Getter of the LlamaGuard Caps reducer oracle (`CapsReducerOracle`) used by the activation tests.
 *         Source: llama-risk/llamaguard-contracts, src/caps-oracle.
 */
interface ICapsReducerOracle {
  function RVM() external view returns (address);
}
