// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @dev The LlamaGuard Router entry points a CRE keeper route uses.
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
