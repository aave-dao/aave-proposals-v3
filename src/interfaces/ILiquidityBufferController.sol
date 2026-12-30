// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

/**
 * @title ILiquidityBufferController
 * @author TokenLogic
 * @notice Defines the subset of the LiquidityBufferController interface used by governance payloads.
 * The controller manages idle liquidity of an Aave V4 Hub asset (USDC): it sweeps idle
 * liquidity above a liquid buffer into Circle Gateway and reclaims it to the Hub on demand.
 * @dev Source: https://github.com/aave-dao/circle-liquidity-buffer-controller
 */
interface ILiquidityBufferController {
  /**
   * @notice Sweeps an amount of idle USDC from the Hub into Circle Gateway
   * @dev Only callable by KEEPER_ROLE, while not paused, and once `getSweepMinDelay()` has elapsed
   * since the last sweep
   * @param amount The amount of USDC to sweep
   */
  function sweepExcess(uint256 amount) external;

  /**
   * @notice Pauses the controller
   * @dev Only callable by PAUSER_ROLE
   */
  function pause() external;

  /**
   * @notice Unpauses the controller
   * @dev Only callable by DEFAULT_ADMIN_ROLE
   */
  function unpause() external;

  /**
   * @notice Grants a role to an account
   * @dev Only callable by the admin of the role (DEFAULT_ADMIN_ROLE)
   * @param role The identifier of the role
   * @param account The account to grant the role to
   */
  function grantRole(bytes32 role, address account) external;

  /**
   * @notice Revokes a role from an account
   * @dev Only callable by the admin of the role (DEFAULT_ADMIN_ROLE)
   * @param role The identifier of the role
   * @param account The account to revoke the role from
   */
  function revokeRole(bytes32 role, address account) external;

  /**
   * @notice Returns whether an account has been granted a role
   * @param role The identifier of the role
   * @param account The account to check
   * @return True if the account holds the role, false otherwise
   */
  function hasRole(bytes32 role, address account) external view returns (bool);

  /**
   * @notice Returns whether the controller is paused
   * @return True if paused, false otherwise
   */
  function paused() external view returns (bool);

  /**
   * @notice Returns the identifier of the admin role
   * @return The bytes32 id of DEFAULT_ADMIN_ROLE
   */
  function DEFAULT_ADMIN_ROLE() external view returns (bytes32);

  /**
   * @notice Returns the identifier of the keeper role, allowed to sweep, replenish and sign burn intents
   * @return The bytes32 id of KEEPER_ROLE
   */
  function KEEPER_ROLE() external view returns (bytes32);

  /**
   * @notice Returns the identifier of the pauser role
   * @return The bytes32 id of PAUSER_ROLE
   */
  function PAUSER_ROLE() external view returns (bytes32);

  /**
   * @notice Returns the address of the Circle Gateway wallet
   * @return The address of the Gateway wallet
   */
  function GATEWAY_WALLET() external view returns (address);

  /**
   * @notice Returns the address of the Circle Gateway minter
   * @return The address of the Gateway minter
   */
  function GATEWAY_MINTER() external view returns (address);

  /**
   * @notice Returns the address of the Hub the controller sweeps from
   * @return The address of the Hub
   */
  function HUB() external view returns (address);

  /**
   * @notice Returns the address of the USDC token
   * @return The address of USDC
   */
  function USDC() external view returns (address);

  /**
   * @notice Returns the identifier of the USDC asset on the Hub
   * @return The asset id
   */
  function ASSET_ID() external view returns (uint256);

  /**
   * @notice Returns the amount currently available to sweep
   * @return The sweepable excess (in USDC)
   */
  function getSweepableExcess() external view returns (uint256);

  /**
   * @notice Returns the amount currently swept into Circle Gateway
   * @return The swept amount (in USDC)
   */
  function getSweptAmount() external view returns (uint256);

  /**
   * @notice Returns the minimum delay between sweeps
   * @return The minimum delay (in seconds)
   */
  function getSweepMinDelay() external view returns (uint256);

  /**
   * @notice Returns the maximum fee payable to the Gateway operator on a withdrawal
   * @return The maximum fee (in USDC)
   */
  function getMaxFee() external view returns (uint256);

  /**
   * @notice Returns the absolute exposure cap
   * @dev Can be set to zero to sunset the controller
   * @return The exposure cap (in USDC)
   */
  function getExposureCapAbs() external view returns (uint256);

  /**
   * @notice Returns the relative exposure cap
   * @return The exposure cap (in BPS of supplied assets)
   */
  function getExposureCapBps() external view returns (uint256);

  /**
   * @notice Returns the share of Hub liquidity that must remain idle
   * @return The liquid buffer (in BPS)
   */
  function getLiquidBufferBps() external view returns (uint256);
}
