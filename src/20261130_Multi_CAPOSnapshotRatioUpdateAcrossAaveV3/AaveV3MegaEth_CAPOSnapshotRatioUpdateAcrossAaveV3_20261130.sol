// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3MegaEthAssets} from 'aave-address-book/AaveV3MegaEth.sol';
import {CAPOUpdateBasePayload} from 'src/helpers/capo/CAPOUpdateBasePayload.sol';

/**
 * @title CAPO SnapshotRatio Update Across Aave V3: November 2026
 * @author LlamaRisk (implemented by Aave Labs)
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3-november-2026/25837
 */
contract AaveV3MegaEth_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 is CAPOUpdateBasePayload {
  uint104 public constant wstETH_SNAPSHOT_RATIO = 1249055743642801344;
  uint48 public constant wstETH_SNAPSHOT_TIMESTAMP = 1794590841;

  function execute() external {
    _updateCapParameters(
      AaveV3MegaEthAssets.wstETH_ORACLE,
      wstETH_SNAPSHOT_RATIO,
      wstETH_SNAPSHOT_TIMESTAMP
    );
  }
}
