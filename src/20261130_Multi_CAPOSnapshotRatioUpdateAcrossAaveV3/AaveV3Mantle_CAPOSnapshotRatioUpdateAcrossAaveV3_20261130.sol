// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3MantleAssets} from 'aave-address-book/AaveV3Mantle.sol';
import {CAPOUpdateBasePayload} from 'src/helpers/capo/CAPOUpdateBasePayload.sol';

/**
 * @title CAPO SnapshotRatio Update Across Aave V3: November 2026
 * @author LlamaRisk (implemented by Aave Labs)
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3-november-2026/25837
 */
contract AaveV3Mantle_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 is CAPOUpdateBasePayload {
  uint104 public constant sUSDe_SNAPSHOT_RATIO = 1257728613880767476;
  uint48 public constant sUSDe_SNAPSHOT_TIMESTAMP = 1794499060;

  uint104 public constant syrupUSDT_SNAPSHOT_RATIO = 1152444458210655858;
  uint48 public constant syrupUSDT_SNAPSHOT_TIMESTAMP = 1794585472;

  function execute() external {
    _updateCapParameters(
      AaveV3MantleAssets.sUSDe_ORACLE,
      sUSDe_SNAPSHOT_RATIO,
      sUSDe_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3MantleAssets.syrupUSDT_ORACLE,
      syrupUSDT_SNAPSHOT_RATIO,
      syrupUSDT_SNAPSHOT_TIMESTAMP
    );
  }
}
