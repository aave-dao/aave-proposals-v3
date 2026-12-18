// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3LineaAssets} from 'aave-address-book/AaveV3Linea.sol';
import {CAPOUpdateBasePayload} from 'src/helpers/capo/CAPOUpdateBasePayload.sol';

/**
 * @title CAPO SnapshotRatio Update Across Aave V3: November 2026
 * @author LlamaRisk (implemented by Aave Labs)
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3-november-2026/25837
 */
contract AaveV3Linea_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 is CAPOUpdateBasePayload {
  uint104 public constant ezETH_SNAPSHOT_RATIO = 1089063045408872681;
  uint48 public constant ezETH_SNAPSHOT_TIMESTAMP = 1794514538;

  uint104 public constant wstETH_SNAPSHOT_RATIO = 1249055743642801344;
  uint48 public constant wstETH_SNAPSHOT_TIMESTAMP = 1794514542;

  function execute() external {
    _updateCapParameters(
      AaveV3LineaAssets.ezETH_ORACLE,
      ezETH_SNAPSHOT_RATIO,
      ezETH_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3LineaAssets.wstETH_ORACLE,
      wstETH_SNAPSHOT_RATIO,
      wstETH_SNAPSHOT_TIMESTAMP
    );
  }
}
