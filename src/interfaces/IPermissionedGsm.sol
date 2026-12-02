// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IGsm} from './IGsm.sol';

/**
 * @title IPermissionedGsm
 * @author Aave
 * @notice Defines the access restriction behaviour of the GHO Stability Module
 * @dev Adapted from https://github.com/aave-dao/gho-origin/blob/d75ce6c5c57bcb65cf634682adb80b694e0b897e/src/contracts/facilitators/gsm/interfaces/IPermissionedGsm.sol
 */
interface IPermissionedGsm is IGsm {
  function setBuyAccessOpen(bool open) external;

  function setSellAccessOpen(bool open) external;

  function getIsBuyAccessOpen() external view returns (bool);

  function getIsSellAccessOpen() external view returns (bool);

  function BUY_ASSET_ROLE() external pure returns (bytes32);

  function SELL_ASSET_ROLE() external pure returns (bytes32);

  function SWAP_ACCESS_MANAGER_ROLE() external pure returns (bytes32);
}
