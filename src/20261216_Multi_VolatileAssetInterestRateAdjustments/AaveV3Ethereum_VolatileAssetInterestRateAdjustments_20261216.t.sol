// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {IPoolDataProvider} from 'aave-address-book/AaveV3.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Ethereum_VolatileAssetInterestRateAdjustments_20261216} from './AaveV3Ethereum_VolatileAssetInterestRateAdjustments_20261216.sol';
import {VolatileAssetRateChecks} from './VolatileAssetRateChecks.sol';

/**
 * @dev Test for AaveV3Ethereum_VolatileAssetInterestRateAdjustments_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV3Ethereum_VolatileAssetInterestRateAdjustments_20261216.t.sol -vv
 */
contract AaveV3Ethereum_VolatileAssetInterestRateAdjustments_20261216_Test is
  ProtocolV3TestBase,
  VolatileAssetRateChecks
{
  AaveV3Ethereum_VolatileAssetInterestRateAdjustments_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26642588);
    proposal = new AaveV3Ethereum_VolatileAssetInterestRateAdjustments_20261216();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Ethereum_VolatileAssetInterestRateAdjustments_20261216',
      AaveV3Ethereum.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Ethereum.POOL, address(proposal), updatedAssets);
  }

  function _dataProvider() internal pure override returns (IPoolDataProvider) {
    return AaveV3Ethereum.AAVE_PROTOCOL_DATA_PROVIDER;
  }

  /// @dev expected values are the forum "Current" and "Recommended" columns: [uOptimal, base, slope1, slope2] in bps
  function test_interestRates() public {
    _assertRates(AaveV3EthereumAssets.LINK_UNDERLYING, 'LINK', [uint256(45_00), 0, 7_00, 300_00]);
    _assertRates(AaveV3EthereumAssets.cbBTC_UNDERLYING, 'cbBTC', [uint256(80_00), 25, 4_00, 60_00]);
    _assertRates(
      AaveV3EthereumAssets.cirBTC_UNDERLYING,
      'cirBTC',
      [uint256(80_00), 25, 4_00, 60_00]
    );
    _assertRates(AaveV3EthereumAssets.WBTC_UNDERLYING, 'WBTC', [uint256(80_00), 25, 2_50, 300_00]);
    _assertRates(AaveV3EthereumAssets.FBTC_UNDERLYING, 'FBTC', [uint256(45_00), 50, 4_00, 300_00]);
    _assertRates(AaveV3EthereumAssets.LBTC_UNDERLYING, 'LBTC', [uint256(45_00), 0, 4_00, 300_00]);
    _assertRates(AaveV3EthereumAssets.tBTC_UNDERLYING, 'tBTC', [uint256(80_00), 25, 4_00, 60_00]);
    _assertRates(AaveV3EthereumAssets.UNI_UNDERLYING, 'UNI', [uint256(45_00), 0, 7_00, 300_00]);
    _assertRates(
      AaveV3EthereumAssets.ONE_INCH_UNDERLYING,
      'ONE_INCH',
      [uint256(45_00), 0, 9_00, 300_00]
    );
    _assertRates(AaveV3EthereumAssets.BAL_UNDERLYING, 'BAL', [uint256(45_00), 20_00, 15_00, 40_00]);
    _assertRates(AaveV3EthereumAssets.CRV_UNDERLYING, 'CRV', [uint256(45_00), 3_00, 10_00, 150_00]);
    _assertRates(AaveV3EthereumAssets.ENS_UNDERLYING, 'ENS', [uint256(45_00), 0, 9_00, 300_00]);
    _assertRates(AaveV3EthereumAssets.FXS_UNDERLYING, 'FXS', [uint256(45_00), 20_00, 9_00, 40_00]);
    _assertRates(AaveV3EthereumAssets.KNC_UNDERLYING, 'KNC', [uint256(45_00), 20_00, 9_00, 40_00]);
    _assertRates(AaveV3EthereumAssets.LDO_UNDERLYING, 'LDO', [uint256(45_00), 0, 7_00, 300_00]);
    _assertRates(AaveV3EthereumAssets.MKR_UNDERLYING, 'MKR', [uint256(45_00), 0, 7_00, 300_00]);
    _assertRates(AaveV3EthereumAssets.RPL_UNDERLYING, 'RPL', [uint256(80_00), 5_00, 8_50, 100_00]);
    _assertRates(AaveV3EthereumAssets.SNX_UNDERLYING, 'SNX', [uint256(45_00), 6_00, 15_00, 150_00]);
    _assertRates(AaveV3EthereumAssets.STG_UNDERLYING, 'STG', [uint256(45_00), 20_00, 7_00, 40_00]);

    executePayload(vm, address(proposal));

    _assertRates(
      AaveV3EthereumAssets.LINK_UNDERLYING,
      'LINK',
      [uint256(45_00), 10_00, 2_50, 62_50]
    );
    _assertRates(
      AaveV3EthereumAssets.cbBTC_UNDERLYING,
      'cbBTC',
      [uint256(60_00), 1_00, 4_00, 45_00]
    );
    _assertRates(
      AaveV3EthereumAssets.cirBTC_UNDERLYING,
      'cirBTC',
      [uint256(60_00), 1_00, 4_00, 45_00]
    );
    _assertRates(AaveV3EthereumAssets.WBTC_UNDERLYING, 'WBTC', [uint256(60_00), 1_00, 4_00, 45_00]);
    _assertRates(
      AaveV3EthereumAssets.FBTC_UNDERLYING,
      'FBTC',
      [uint256(60_00), 16_00, 1_50, 32_50]
    );
    _assertRates(
      AaveV3EthereumAssets.LBTC_UNDERLYING,
      'LBTC',
      [uint256(60_00), 16_00, 1_50, 32_50]
    );
    _assertRates(
      AaveV3EthereumAssets.tBTC_UNDERLYING,
      'tBTC',
      [uint256(60_00), 16_00, 1_50, 32_50]
    );
    _assertRates(AaveV3EthereumAssets.UNI_UNDERLYING, 'UNI', [uint256(45_00), 20_00, 2_50, 52_50]);
    _assertRates(
      AaveV3EthereumAssets.ONE_INCH_UNDERLYING,
      'ONE_INCH',
      [uint256(35_00), 30_00, 5_00, 65_00]
    );
    _assertRates(AaveV3EthereumAssets.BAL_UNDERLYING, 'BAL', [uint256(35_00), 30_00, 5_00, 65_00]);
    _assertRates(AaveV3EthereumAssets.CRV_UNDERLYING, 'CRV', [uint256(35_00), 30_00, 5_00, 65_00]);
    _assertRates(AaveV3EthereumAssets.ENS_UNDERLYING, 'ENS', [uint256(35_00), 30_00, 5_00, 65_00]);
    _assertRates(AaveV3EthereumAssets.FXS_UNDERLYING, 'FXS', [uint256(35_00), 30_00, 5_00, 65_00]);
    _assertRates(AaveV3EthereumAssets.KNC_UNDERLYING, 'KNC', [uint256(35_00), 30_00, 5_00, 65_00]);
    _assertRates(AaveV3EthereumAssets.LDO_UNDERLYING, 'LDO', [uint256(35_00), 30_00, 5_00, 65_00]);
    _assertRates(AaveV3EthereumAssets.MKR_UNDERLYING, 'MKR', [uint256(35_00), 30_00, 5_00, 65_00]);
    _assertRates(AaveV3EthereumAssets.RPL_UNDERLYING, 'RPL', [uint256(35_00), 30_00, 5_00, 65_00]);
    _assertRates(AaveV3EthereumAssets.SNX_UNDERLYING, 'SNX', [uint256(35_00), 30_00, 5_00, 65_00]);
    _assertRates(AaveV3EthereumAssets.STG_UNDERLYING, 'STG', [uint256(35_00), 30_00, 5_00, 65_00]);
  }
}
