// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {ICollector} from 'aave-v3-origin/contracts/treasury/ICollector.sol';
import {IsGho} from './IsGho.sol';

/**
 * @title IsGhoSteward Interface
 * @notice Interface for the sGHO steward contract, which manages the `targetRate` and `supplyCap` of the sGHO contract
 * and funds it with GHO from the collector.
 * @dev Adapted from https://github.com/aave-dao/gho-origin/blob/4053331f13a2b76b254c47e2f1bfdb15609b400b/src/contracts/misc/interfaces/IsGhoSteward.sol
 */
interface IsGhoSteward {
  /**
   * @notice Emitted when a `targetRate` update is scheduled.
   * @param caller Message sender, who initiated the update
   * @param targetRate Target rate scheduled in `sGHO`, in basis points
   * @param effectiveAt Timestamp at which the target rate takes effect on `sGHO`
   */
  event TargetRateScheduled(address indexed caller, uint16 targetRate, uint40 effectiveAt);

  /**
   * @notice Emitted when a scheduled `targetRate` update is cancelled.
   * @param caller Message sender, who initiated the cancellation
   */
  event TargetRateCancelled(address indexed caller);

  /**
   * @notice Emitted when the `supplyCap` is updated.
   * @param caller Message sender, who initiated the update
   * @param supplyCap Supply Cap set in `sGHO` after update, in whole assets (not scaled by decimals)
   */
  event SupplyCapUpdated(address indexed caller, uint256 supplyCap);

  /**
   * @notice Emitted when `sGHO` is funded with GHO from the collector.
   * @param caller Message sender, who initiated the funding
   * @param source Token taken from the collector: GHO, a GHO aToken or a GHO ERC4626 vault share
   * @param ghoAmount Amount of GHO sent to `sGHO`, expressed in asset units
   */
  event SGhoFunded(address indexed caller, address indexed source, uint256 ghoAmount);

  /**
   * @notice Emitted when the maximum funding amount is updated.
   * @param caller Message sender, who initiated the update
   * @param maxFundingAmount New maximum amount of GHO per funding, expressed in asset units
   */
  event MaxFundingAmountUpdated(address indexed caller, uint256 maxFundingAmount);

  /**
   * @notice Thrown when a zero address is provided.
   */
  error ZeroAddress();

  /**
   * @notice Thrown when the funding amount is zero.
   */
  error InvalidAmount();

  /**
   * @notice Thrown when an update is made before its minimum delay has passed since the last one.
   */
  error DebounceNotRespected();

  /**
   * @notice Thrown when a target rate update is scheduled less than `MINIMUM_RATE_DELAY` ahead.
   */
  error EffectiveTimestampTooSoon();

  /**
   * @notice Thrown when an update exceeds its maximum allowed change.
   */
  error UpdateNotInRange();

  /**
   * @notice Thrown when the funding amount exceeds the maximum funding amount.
   * @param maxFundingAmount The maximum amount of GHO per funding, expressed in asset units
   */
  error FundingAmountExceeded(uint256 maxFundingAmount);

  /**
   * @notice Thrown when the aToken or vault does not redeem for GHO, or is `sGHO` itself.
   */
  error InvalidFundingSource();

  /**
   * @notice Thrown when `sGHO` receives less GHO than the amount funded.
   */
  error FundingNotReceived();

  /**
   * @notice Thrown when the aToken or vault burns more than the collector sent to this contract.
   */
  error FundingSourceOverdrawn();

  /**
   * @notice Thrown when the maximum funding amount is already set to the given value.
   */
  error MaxFundingAmountUnchanged();

  /**
   * @notice Thrown when the given target rate is already the current target rate.
   */
  error RateUnchanged();

  /**
   * @notice Thrown when the supply cap is already set to the given value.
   */
  error SupplyCapUnchanged();

  /**
   * @notice Updates `targetRate` on `sGHO`, effective at `effectiveAt`.
   * @dev Only callable by `RATE_MANAGER_ROLE`.
   * @dev Reverts with `RateUnchanged` if `targetRate` is already the current target rate.
   * @dev Reverts with `EffectiveTimestampTooSoon` if `effectiveAt` is less than `MINIMUM_RATE_DELAY` ahead.
   * @dev Overwrites a scheduled update that is not yet effective.
   * @param targetRate New annual rate, in basis points
   * @param effectiveAt Timestamp at which the rate takes effect
   */
  function setTargetRate(uint16 targetRate, uint40 effectiveAt) external;

  /**
   * @notice Cancels the scheduled `targetRate` update on `sGHO`.
   * @dev Only callable by `RATE_MANAGER_ROLE`.
   * @dev Reverts if no update is scheduled or it is already effective.
   */
  function cancelTargetRate() external;

  /**
   * @notice Updates `supplyCap` on `sGHO`.
   * @dev Only callable by `SUPPLY_CAP_MANAGER_ROLE`.
   * @dev Reverts with `SupplyCapUnchanged` if the supply cap is already set to the given value.
   * @dev Reverts with `DebounceNotRespected` if called within `MINIMUM_SUPPLY_CAP_DELAY` of the last supply cap update.
   * @dev Reverts with `UpdateNotInRange` if the change exceeds `MAX_SUPPLY_CAP_PERCENT_CHANGE` of the current supply cap.
   * @param supplyCap_ New `supplyCap` to set, in whole assets (not scaled by decimals).
   */
  function setSupplyCap(uint256 supplyCap_) external;

  /**
   * @notice Sends GHO held by the collector to `sGHO`.
   * @dev Only callable by `FUNDING_MANAGER_ROLE`.
   * @dev This contract needs `FUNDS_ADMIN_ROLE` on the collector.
   * @dev Reverts with `DebounceNotRespected` if called within `MINIMUM_FUNDING_DELAY` of the last funding.
   * @dev Reverts with `FundingAmountExceeded` if `ghoAmount` exceeds the maximum funding amount.
   * @param ghoAmount Amount of GHO to send, expressed in asset units
   */
  function fundSGho(uint256 ghoAmount) external;

  /**
   * @notice Withdraws GHO from an Aave pool using an aToken held by the collector, and sends it to `sGHO`.
   * @dev Same access and limits as `fundSGho`.
   * @dev Reverts with `InvalidFundingSource` if `aToken` is not the GHO aToken of its own `POOL`.
   * @dev Any unused `aToken` is returned to the collector.
   * @param aToken GHO aToken held by the collector
   * @param ghoAmount Amount of GHO to send, expressed in asset units
   */
  function fundSGhoFromAToken(address aToken, uint256 ghoAmount) external;

  /**
   * @notice Withdraws GHO from an ERC4626 vault using shares held by the collector, and sends it to `sGHO`.
   * @dev Same access and limits as `fundSGho`.
   * @dev Reverts with `InvalidFundingSource` if `vault` does not have GHO as its `asset`, or is `sGHO`.
   * @dev Any unused shares are returned to the collector.
   * @param vault ERC4626 vault with GHO as its `asset`, such as a static aToken or a tokenization spoke
   * @param ghoAmount Amount of GHO to send, expressed in asset units
   */
  function fundSGhoFromVault(address vault, uint256 ghoAmount) external;

  /**
   * @notice Updates the maximum amount of GHO per funding.
   * @dev Only callable by `DEFAULT_ADMIN_ROLE`.
   * @dev Reverts with `MaxFundingAmountUnchanged` if the value is already set.
   * @param maxFundingAmount New maximum amount of GHO per funding, expressed in asset units
   */
  function setMaxFundingAmount(uint256 maxFundingAmount) external;

  /**
   * @notice Returns the maximum amount of GHO per funding, expressed in asset units.
   */
  function getMaxFundingAmount() external view returns (uint256);

  /**
   * @notice Returns the timestamp of the last funding.
   */
  function getLastFundingTimestamp() external view returns (uint256);

  /**
   * @notice Returns the timestamp of the last supply cap update.
   */
  function getLastSupplyCapUpdateTimestamp() external view returns (uint256);

  /**
   * @notice Returns the collector funding `sGHO`.
   */
  function COLLECTOR() external view returns (ICollector);

  /**
   * @notice Returns the `sGHO` contract.
   */
  function SGHO() external view returns (IsGho);

  /**
   * @notice Returns the GHO token.
   */
  function GHO() external view returns (IERC20);

  /**
   * @notice Returns the identifier of the role that can update the `targetRate`.
   */
  function RATE_MANAGER_ROLE() external view returns (bytes32);

  /**
   * @notice Returns the identifier of the role that can update the `supplyCap`.
   */
  function SUPPLY_CAP_MANAGER_ROLE() external view returns (bytes32);

  /**
   * @notice Returns the identifier of the role that can fund `sGHO` from the collector.
   */
  function FUNDING_MANAGER_ROLE() external view returns (bytes32);

  /**
   * @notice Returns the minimum delay between two fundings, in seconds.
   */
  function MINIMUM_FUNDING_DELAY() external view returns (uint256);

  /**
   * @notice Returns the minimum delay between scheduling a target rate update and its effective timestamp, in seconds.
   */
  function MINIMUM_RATE_DELAY() external view returns (uint256);

  /**
   * @notice Returns the minimum delay between two supply cap updates, in seconds.
   */
  function MINIMUM_SUPPLY_CAP_DELAY() external view returns (uint256);

  /**
   * @notice Returns the maximum supply cap change per update, relative to the current supply cap, in basis points.
   */
  function MAX_SUPPLY_CAP_PERCENT_CHANGE() external view returns (uint256);
}
