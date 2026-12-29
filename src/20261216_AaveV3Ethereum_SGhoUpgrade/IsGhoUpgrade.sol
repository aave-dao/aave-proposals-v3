// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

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
