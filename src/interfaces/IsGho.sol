// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IsGho
 * @notice Interface of the sGho vault, from `sGhoInstance` onwards.
 */
interface IsGho {
  /**
   * @notice Schedules `newRate` to take effect at `effectiveAt`, or at once if `effectiveAt` is the current timestamp.
   * @dev Only callable by `YIELD_MANAGER_ROLE`.
   * @param newRate The new target rate, in basis points.
   * @param effectiveAt The timestamp at which the new rate takes effect.
   */
  function setTargetRate(uint16 newRate, uint40 effectiveAt) external;

  /**
   * @notice Cancels the scheduled rate update.
   * @dev Only callable by `RATE_CANCELLER_ROLE`.
   */
  function cancelPendingTargetRate() external;

  /**
   * @notice Sets the supply cap.
   * @dev Only callable by `YIELD_MANAGER_ROLE`.
   * @param newSupplyCap The new supply cap, in whole GHO (not scaled by decimals).
   */
  function setSupplyCap(uint256 newSupplyCap) external;

  /**
   * @notice Returns the role that can pause and unpause the vault.
   */
  function PAUSE_GUARDIAN_ROLE() external view returns (bytes32);

  /**
   * @notice Returns the role that can rescue tokens from the vault.
   */
  function TOKEN_RESCUER_ROLE() external view returns (bytes32);

  /**
   * @notice Returns the role that can set the target rate and the supply cap.
   */
  function YIELD_MANAGER_ROLE() external view returns (bytes32);

  /**
   * @notice Returns the role that can cancel a scheduled rate update.
   */
  function RATE_CANCELLER_ROLE() external view returns (bytes32);

  /**
   * @notice Returns the target rate in force, in basis points.
   */
  function targetRate() external view returns (uint16);

  /**
   * @notice Returns the scheduled rate update and its effective timestamp, or zeros if none is pending.
   * @return newRate The scheduled target rate, in basis points.
   * @return effectiveAt The timestamp at which the scheduled rate takes effect.
   */
  function pendingTargetRate() external view returns (uint16 newRate, uint40 effectiveAt);

  /**
   * @notice Returns the timestamp of the last checkpoint.
   */
  function lastUpdate() external view returns (uint256);

  /**
   * @notice Returns the supply cap, in whole GHO (not scaled by decimals).
   */
  function supplyCap() external view returns (uint256);
}

/**
 * @title IsGhoLegacy
 * @notice Rate setter of the sGho implementation before the `sGhoInstance` upgrade.
 */
interface IsGhoLegacy {
  /**
   * @notice Sets the target rate and checkpoints the yield index.
   * @dev Only callable by `YIELD_MANAGER_ROLE`.
   * @param newRate The new target rate, in basis points.
   */
  function setTargetRate(uint16 newRate) external;
}

/**
 * @title IsGhoStoragePatch
 * @notice Storage patch that migrates the sGho storage layout before the `sGhoInstance` upgrade.
 */
interface IsGhoStoragePatch {
  /**
   * @notice Migrates the storage layout.
   * @dev Reverts unless the yield index was checkpointed in the same block.
   */
  function initialize() external;
}
