// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3EthereumLidoAssets} from 'aave-address-book/AaveV3EthereumLido.sol';
import {CAPOUpdateBasePayload} from 'src/helpers/capo/CAPOUpdateBasePayload.sol';

/**
 * @title CAPO SnapshotRatio Update Across Aave V3: November 2026
 * @author LlamaRisk (implemented by Aave Labs)
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3-november-2026/25837
 */
contract AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 is CAPOUpdateBasePayload {
  uint104 public constant tETH_SNAPSHOT_RATIO = 1008036065750874415;
  uint48 public constant tETH_SNAPSHOT_TIMESTAMP = 1794499079;

  function execute() external {
    _updateCapParameters(
      AaveV3EthereumLidoAssets.tETH_ORACLE, // shared with Ethereum Core
      tETH_SNAPSHOT_RATIO,
      tETH_SNAPSHOT_TIMESTAMP
    );
  }
}
