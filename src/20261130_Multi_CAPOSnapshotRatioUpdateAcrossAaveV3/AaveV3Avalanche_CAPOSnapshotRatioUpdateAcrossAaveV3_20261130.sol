// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3AvalancheAssets} from 'aave-address-book/AaveV3Avalanche.sol';
import {CAPOUpdateBasePayload} from 'src/helpers/capo/CAPOUpdateBasePayload.sol';

/**
 * @title CAPO SnapshotRatio Update Across Aave V3: November 2026
 * @author LlamaRisk (implemented by Aave Labs)
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3-november-2026/25837
 */
contract AaveV3Avalanche_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 is CAPOUpdateBasePayload {
  uint104 public constant sAVAX_SNAPSHOT_RATIO = 1294427577102247540;
  uint48 public constant sAVAX_SNAPSHOT_TIMESTAMP = 1794497185;

  uint104 public constant sUSDe_SNAPSHOT_RATIO = 1257748665809615287;
  uint48 public constant sUSDe_SNAPSHOT_TIMESTAMP = 1794497202;

  function execute() external {
    _updateCapParameters(
      AaveV3AvalancheAssets.sAVAX_ORACLE,
      sAVAX_SNAPSHOT_RATIO,
      sAVAX_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3AvalancheAssets.sUSDe_ORACLE,
      sUSDe_SNAPSHOT_RATIO,
      sUSDe_SNAPSHOT_TIMESTAMP
    );
  }
}
