// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3BaseAssets} from 'aave-address-book/AaveV3Base.sol';
import {CAPOUpdateBasePayload} from 'src/helpers/capo/CAPOUpdateBasePayload.sol';

/**
 * @title CAPO SnapshotRatio Update Across Aave V3: November 2026
 * @author LlamaRisk (implemented by Aave Labs)
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3-november-2026/25837
 */
contract AaveV3Base_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 is CAPOUpdateBasePayload {
  uint104 public constant cbETH_SNAPSHOT_RATIO = 1143957809660634204;
  uint48 public constant cbETH_SNAPSHOT_TIMESTAMP = 1794585495;

  uint104 public constant weETH_SNAPSHOT_RATIO = 1107994252142483435;
  uint48 public constant weETH_SNAPSHOT_TIMESTAMP = 1794585511;

  uint104 public constant wstETH_SNAPSHOT_RATIO = 1249055743642801344;
  uint48 public constant wstETH_SNAPSHOT_TIMESTAMP = 1794585523;

  function execute() external {
    _updateCapParameters(
      AaveV3BaseAssets.cbETH_ORACLE,
      cbETH_SNAPSHOT_RATIO,
      cbETH_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3BaseAssets.weETH_ORACLE,
      weETH_SNAPSHOT_RATIO,
      weETH_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3BaseAssets.wstETH_ORACLE,
      wstETH_SNAPSHOT_RATIO,
      wstETH_SNAPSHOT_TIMESTAMP
    );
  }
}
