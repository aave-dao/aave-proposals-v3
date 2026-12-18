// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @notice The LlamaGuard Router entry points a CRE keeper route uses.
 * @dev Adapted from https://github.com/llama-risk/llamaguard-contracts/blob/148c22b109247fe8f457ee13dc9bc1ca5b26fabb/src/LlamaguardRiskOracleRouter.sol
 */
interface ILlamaguardRouter {
  function addRoute(
    bytes32 workflowId,
    address forwarder,
    address author,
    bytes10 workflowName,
    address riskOracle,
    bytes4 publishSelector,
    address agentHub,
    uint256[] calldata agentIds,
    uint64 maxReportAgeSeconds
  ) external;

  function onReport(bytes calldata metadata, bytes calldata report) external;
}
