// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IsGhoSteward
 * @notice Interface of the sGhoSteward that schedules rates, sets the supply cap and funds sGho from the Collector.
 */
interface IsGhoSteward {
  /**
   * @notice Thrown when a funding comes before MINIMUM_FUNDING_DELAY has passed since the last one.
   */
  error DebounceNotRespected();

  /**
   * @notice Thrown when a funding requests more than the maximum funding amount.
   * @param maxFundingAmount The maximum amount of GHO a single funding can send, expressed in GHO base units (scaled by decimals).
   */
  error FundingAmountExceeded(uint256 maxFundingAmount);

  /**
   * @notice Schedules a target rate on sGho.
   * @dev Only callable by `RATE_MANAGER_ROLE`.
   * @param targetRate The new target rate, in basis points.
   * @param effectiveAt The timestamp at which the new rate takes effect.
   */
  function setTargetRate(uint16 targetRate, uint40 effectiveAt) external;

  /**
   * @notice Cancels the scheduled target rate on sGho.
   * @dev Only callable by `RATE_MANAGER_ROLE`.
   */
  function cancelTargetRate() external;

  /**
   * @notice Sets the supply cap on sGho.
   * @dev Only callable by `SUPPLY_CAP_MANAGER_ROLE`.
   * @param supplyCap The new supply cap, in whole GHO (not scaled by decimals).
   */
  function setSupplyCap(uint256 supplyCap) external;

  /**
   * @notice Sends `ghoAmount` of GHO from the Collector to sGho.
   * @dev Only callable by `FUNDING_MANAGER_ROLE`.
   * @param ghoAmount The amount of GHO to send, expressed in GHO base units (scaled by decimals).
   */
  function fundSGho(uint256 ghoAmount) external;

  /**
   * @notice Returns the role that can schedule and cancel target rates.
   */
  function RATE_MANAGER_ROLE() external view returns (bytes32);

  /**
   * @notice Returns the role that can set the supply cap.
   */
  function SUPPLY_CAP_MANAGER_ROLE() external view returns (bytes32);

  /**
   * @notice Returns the role that can fund sGho.
   */
  function FUNDING_MANAGER_ROLE() external view returns (bytes32);

  /**
   * @notice Returns the minimum delay between scheduling a target rate and its effective timestamp.
   */
  function MINIMUM_RATE_DELAY() external view returns (uint256);

  /**
   * @notice Returns the minimum delay between two fundings.
   */
  function MINIMUM_FUNDING_DELAY() external view returns (uint256);

  /**
   * @notice Returns the minimum delay between two supply cap updates.
   */
  function MINIMUM_SUPPLY_CAP_DELAY() external view returns (uint256);

  /**
   * @notice Returns the maximum change of the supply cap per update, in basis points of the current cap.
   */
  function MAX_SUPPLY_CAP_PERCENT_CHANGE() external view returns (uint256);

  /**
   * @notice Returns the sGho address.
   */
  function SGHO() external view returns (address);

  /**
   * @notice Returns the GHO token address.
   */
  function GHO() external view returns (address);

  /**
   * @notice Returns the Collector address.
   */
  function COLLECTOR() external view returns (address);

  /**
   * @notice Returns the maximum amount of GHO a single funding can send, expressed in GHO base units (scaled by decimals).
   */
  function getMaxFundingAmount() external view returns (uint256);
}
