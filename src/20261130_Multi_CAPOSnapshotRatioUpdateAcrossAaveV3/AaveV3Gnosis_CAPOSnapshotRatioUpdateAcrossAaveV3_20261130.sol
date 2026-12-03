// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3GnosisAssets} from 'aave-address-book/AaveV3Gnosis.sol';
import {CAPOUpdateBasePayload} from 'src/helpers/capo/CAPOUpdateBasePayload.sol';

/**
 * @title CAPO SnapshotRatio Update Across Aave V3: November 2026
 * @author LlamaRisk (implemented by Aave Labs)
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3-november-2026/25837
 */
contract AaveV3Gnosis_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 is CAPOUpdateBasePayload {
  uint104 public constant sDAI_SNAPSHOT_RATIO = 1266494244810519454;
  uint48 public constant sDAI_SNAPSHOT_TIMESTAMP = 1794591825;

  uint104 public constant wstETH_SNAPSHOT_RATIO = 1249055743642801344;
  uint48 public constant wstETH_SNAPSHOT_TIMESTAMP = 1794591840;

  function execute() external {
    _updateCapParameters(
      AaveV3GnosisAssets.sDAI_ORACLE,
      sDAI_SNAPSHOT_RATIO,
      sDAI_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3GnosisAssets.wstETH_ORACLE,
      wstETH_SNAPSHOT_RATIO,
      wstETH_SNAPSHOT_TIMESTAMP
    );
  }
}
