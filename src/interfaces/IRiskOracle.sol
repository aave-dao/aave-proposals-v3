// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IRiskOracle
 * @notice Interface of the RiskOracle contract
 * @dev Adapted from https://github.com/aave-dao/aave-v3-risk-stewards/blob/650d51e2ec6bb1f4d9ae56da5a341436ef9bb8a1/src/contracts/dependencies/IRiskOracle.sol
 */
interface IRiskOracle {
  /**
   * @notice Adds a new type of update to the list of authorized update types.
   * @param newUpdateType New type of update to allow.
   */
  function addUpdateType(string memory newUpdateType) external;

  /**
   * @notice Publishes a new risk parameter update.
   * @param referenceId An external reference ID associated with the update.
   * @param newValue The new value of the risk parameter being updated.
   * @param updateType Type of update performed, must be previously authorized.
   * @param market Address for market of the parameter update
   * @param additionalData Additional data for the update
   */
  function publishRiskParameterUpdate(
    string memory referenceId,
    bytes memory newValue,
    string memory updateType,
    address market,
    bytes memory additionalData
  ) external;

  /**
   * @notice Adds a new sender to the list of addresses authorized to perform updates.
   * @param sender Address to be authorized.
   */
  function addAuthorizedSender(address sender) external;

  /**
   * @notice Whether an address is authorized to publish updates.
   * @param sender Address to check.
   */
  function isAuthorized(address sender) external view returns (bool);

  /**
   * @notice Returns every authorized update type.
   */
  function getAllUpdateTypes() external view returns (string[] memory);
}
