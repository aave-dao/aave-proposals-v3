// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {AaveV4EthereumHubs, AaveV4EthereumAssets} from 'aave-address-book/AaveV4Ethereum.sol';
import {IHub} from 'aave-v4/hub/interfaces/IHub.sol';
import {IAssetInterestRateStrategy} from 'aave-v4/hub/interfaces/IAssetInterestRateStrategy.sol';

import 'forge-std/Test.sol';
import {ProtocolV4TestBaseEthereum} from 'aave-helpers/src/v4-protocol-test/ProtocolV4TestBaseEthereum.sol';
import {AaveV4Ethereum_VolatileAssetInterestRateAdjustments_20261216} from './AaveV4Ethereum_VolatileAssetInterestRateAdjustments_20261216.sol';

/**
 * @dev Test for AaveV4Ethereum_VolatileAssetInterestRateAdjustments_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_Multi_VolatileAssetInterestRateAdjustments/AaveV4Ethereum_VolatileAssetInterestRateAdjustments_20261216.t.sol -vv
 */
contract AaveV4Ethereum_VolatileAssetInterestRateAdjustments_20261216_Test is
  ProtocolV4TestBaseEthereum
{
  uint16 internal constant EXPECTED_OPTIMAL_USAGE_RATIO = 60_00;
  uint32 internal constant EXPECTED_BASE_DRAWN_RATE = 1_00;
  uint32 internal constant EXPECTED_RATE_GROWTH_BEFORE_OPTIMAL = 4_00;
  uint32 internal constant EXPECTED_RATE_GROWTH_AFTER_OPTIMAL = 45_00;

  AaveV4Ethereum_VolatileAssetInterestRateAdjustments_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26642588);
    proposal = new AaveV4Ethereum_VolatileAssetInterestRateAdjustments_20261216();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest('AaveV4Ethereum_VolatileAssetInterestRateAdjustments_20261216', address(proposal));
  }

  function test_hubAssetConfigUpdate_CORE_HUB_cirBTC() public {
    IHub hub = IHub(address(AaveV4EthereumHubs.CORE_HUB));
    uint256 assetId = hub.getAssetId(AaveV4EthereumAssets.cirBTC_UNDERLYING);
    IHub.AssetConfig memory before = hub.getAssetConfig(assetId);
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub.AssetConfig memory cfg = hub.getAssetConfig(assetId);
    assertEq(uint256(cfg.liquidityFee), uint256(before.liquidityFee), 'liquidityFee unchanged');
    assertEq(cfg.feeReceiver, before.feeReceiver, 'feeReceiver unchanged');
    assertEq(cfg.irStrategy, before.irStrategy, 'irStrategy unchanged');
    assertEq(
      cfg.reinvestmentController,
      before.reinvestmentController,
      'reinvestmentController unchanged'
    );
    IAssetInterestRateStrategy.InterestRateData memory ir = IAssetInterestRateStrategy(
      cfg.irStrategy
    ).getInterestRateData(assetId);
    assertEq(ir.optimalUsageRatio, EXPECTED_OPTIMAL_USAGE_RATIO, 'optimalUsageRatio');
    assertEq(ir.baseDrawnRate, EXPECTED_BASE_DRAWN_RATE, 'baseDrawnRate');
    assertEq(ir.rateGrowthBeforeOptimal, EXPECTED_RATE_GROWTH_BEFORE_OPTIMAL, 'slope1');
    assertEq(ir.rateGrowthAfterOptimal, EXPECTED_RATE_GROWTH_AFTER_OPTIMAL, 'slope2');
  }
}
