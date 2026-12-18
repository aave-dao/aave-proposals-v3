// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {CAPOUpdateBasePayload} from 'src/helpers/capo/CAPOUpdateBasePayload.sol';

/**
 * @title CAPO SnapshotRatio Update Across Aave V3: November 2026
 * @author LlamaRisk (implemented by Aave Labs)
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-capo-snapshotratio-update-across-aave-v3-november-2026/25837
 */
contract AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 is CAPOUpdateBasePayload {
  uint104 public constant cbETH_SNAPSHOT_RATIO = 1143957809660634204;
  uint48 public constant cbETH_SNAPSHOT_TIMESTAMP = 1794585335;

  uint104 public constant osETH_SNAPSHOT_RATIO = 1082895853418940374;
  uint48 public constant osETH_SNAPSHOT_TIMESTAMP = 1794587567;

  uint104 public constant rETH_SNAPSHOT_RATIO = 1175671207603478936;
  uint48 public constant rETH_SNAPSHOT_TIMESTAMP = 1794587567;

  uint104 public constant sUSDe_SNAPSHOT_RATIO = 1257886063370484119;
  uint48 public constant sUSDe_SNAPSHOT_TIMESTAMP = 1794499067;

  uint104 public constant syrupUSDT_SNAPSHOT_RATIO = 1152597603162979318;
  uint48 public constant syrupUSDT_SNAPSHOT_TIMESTAMP = 1794585395;

  uint104 public constant weETH_SNAPSHOT_RATIO = 1108075171945183061;
  uint48 public constant weETH_SNAPSHOT_TIMESTAMP = 1794585395;

  uint104 public constant wstETH_SNAPSHOT_RATIO = 1249147186214455561;
  uint48 public constant wstETH_SNAPSHOT_TIMESTAMP = 1794585407;

  function execute() external {
    _updateCapParameters(
      AaveV3EthereumAssets.cbETH_ORACLE,
      cbETH_SNAPSHOT_RATIO,
      cbETH_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3EthereumAssets.osETH_ORACLE,
      osETH_SNAPSHOT_RATIO,
      osETH_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3EthereumAssets.rETH_ORACLE,
      rETH_SNAPSHOT_RATIO,
      rETH_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3EthereumAssets.sUSDe_ORACLE, // shared with Ethereum Prime
      sUSDe_SNAPSHOT_RATIO,
      sUSDe_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3EthereumAssets.syrupUSDT_ORACLE,
      syrupUSDT_SNAPSHOT_RATIO,
      syrupUSDT_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3EthereumAssets.weETH_ORACLE,
      weETH_SNAPSHOT_RATIO,
      weETH_SNAPSHOT_TIMESTAMP
    );

    _updateCapParameters(
      AaveV3EthereumAssets.wstETH_ORACLE, // shared with Ethereum Prime
      wstETH_SNAPSHOT_RATIO,
      wstETH_SNAPSHOT_TIMESTAMP
    );
  }
}
