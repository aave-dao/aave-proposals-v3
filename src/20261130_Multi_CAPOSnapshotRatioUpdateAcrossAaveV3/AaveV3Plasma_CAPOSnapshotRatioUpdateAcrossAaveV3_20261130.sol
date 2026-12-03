// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3PlasmaAssets} from 'aave-address-book/AaveV3Plasma.sol';
import {CAPOUpdateBasePayload} from 'src/helpers/capo/CAPOUpdateBasePayload.sol';

/**
 * @title CAPO SnapshotRatio Update Across Aave V3: November 2026
 * @author LlamaRisk (implemented by Aave Labs)
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3-november-2026/25837
 */
contract AaveV3Plasma_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 is CAPOUpdateBasePayload {
  uint104 public constant sUSDe_SNAPSHOT_RATIO = 1257730275074529440;
  uint48 public constant sUSDe_SNAPSHOT_TIMESTAMP = 1794497440;

  uint104 public constant syrupUSDT_SNAPSHOT_RATIO = 1152446129839448695;
  uint48 public constant syrupUSDT_SNAPSHOT_TIMESTAMP = 1794583851;

  function execute() external {
    _updateCapParameters(
      AaveV3PlasmaAssets.sUSDe_ORACLE,
      sUSDe_SNAPSHOT_RATIO,
      sUSDe_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3PlasmaAssets.syrupUSDT_ORACLE,
      syrupUSDT_SNAPSHOT_RATIO,
      syrupUSDT_SNAPSHOT_TIMESTAMP
    );
  }
}
