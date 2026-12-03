// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3OptimismAssets} from 'aave-address-book/AaveV3Optimism.sol';
import {CAPOUpdateBasePayload} from 'src/helpers/capo/CAPOUpdateBasePayload.sol';

/**
 * @title CAPO SnapshotRatio Update Across Aave V3: November 2026
 * @author LlamaRisk (implemented by Aave Labs)
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3-november-2026/25837
 */
contract AaveV3Optimism_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 is CAPOUpdateBasePayload {
  uint104 public constant wstETH_SNAPSHOT_RATIO = 1249147186214455561;
  uint48 public constant wstETH_SNAPSHOT_TIMESTAMP = 1794584773;

  function execute() external {
    _updateCapParameters(
      AaveV3OptimismAssets.wstETH_ORACLE,
      wstETH_SNAPSHOT_RATIO,
      wstETH_SNAPSHOT_TIMESTAMP
    );
  }
}
