// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3MonadAssets} from 'aave-address-book/AaveV3Monad.sol';
import {CAPOUpdateBasePayload} from 'src/helpers/capo/CAPOUpdateBasePayload.sol';

/**
 * @title CAPO SnapshotRatio Update Across Aave V3: November 2026
 * @author LlamaRisk (implemented by Aave Labs)
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3-november-2026/25837
 */
contract AaveV3Monad_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 is CAPOUpdateBasePayload {
  uint104 public constant sUSDe_SNAPSHOT_RATIO = 1257934299434487912;
  uint48 public constant sUSDe_SNAPSHOT_TIMESTAMP = 1794588022;

  uint104 public constant weETH_SNAPSHOT_RATIO = 1107994252142483435;
  uint48 public constant weETH_SNAPSHOT_TIMESTAMP = 1794588031;

  uint104 public constant wstETH_SNAPSHOT_RATIO = 1249055743642801344;
  uint48 public constant wstETH_SNAPSHOT_TIMESTAMP = 1794588033;

  function execute() external {
    _updateCapParameters(
      AaveV3MonadAssets.sUSDe_ORACLE,
      sUSDe_SNAPSHOT_RATIO,
      sUSDe_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3MonadAssets.weETH_ORACLE,
      weETH_SNAPSHOT_RATIO,
      weETH_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3MonadAssets.wstETH_ORACLE,
      wstETH_SNAPSHOT_RATIO,
      wstETH_SNAPSHOT_TIMESTAMP
    );
  }
}
