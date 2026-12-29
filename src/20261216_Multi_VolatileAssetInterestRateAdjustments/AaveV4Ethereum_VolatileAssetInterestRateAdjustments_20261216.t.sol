// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {AaveV4EthereumHubs, AaveV4EthereumAssets, AaveV4EthereumSpokes, AaveV4EthereumIRStrategies} from 'aave-address-book/AaveV4Ethereum.sol';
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
  uint16 internal constant EXPECTED_LIQUIDITY_FEE = 20_00;

  uint16 internal constant BEFORE_OPTIMAL_USAGE_RATIO = 80_00;
  uint32 internal constant BEFORE_BASE_DRAWN_RATE = 25;
  uint32 internal constant BEFORE_RATE_GROWTH_BEFORE_OPTIMAL = 4_00;
  uint32 internal constant BEFORE_RATE_GROWTH_AFTER_OPTIMAL = 60_00;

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

    _assertConfig(hub, assetId);
    _assertRates(
      hub,
      assetId,
      BEFORE_OPTIMAL_USAGE_RATIO,
      BEFORE_BASE_DRAWN_RATE,
      BEFORE_RATE_GROWTH_BEFORE_OPTIMAL,
      BEFORE_RATE_GROWTH_AFTER_OPTIMAL
    );

    GovV3Helpers.executePayload(vm, address(proposal));

    _assertConfig(hub, assetId);
    _assertRates(
      hub,
      assetId,
      EXPECTED_OPTIMAL_USAGE_RATIO,
      EXPECTED_BASE_DRAWN_RATE,
      EXPECTED_RATE_GROWTH_BEFORE_OPTIMAL,
      EXPECTED_RATE_GROWTH_AFTER_OPTIMAL
    );
  }

  function _assertConfig(IHub hub, uint256 assetId) internal view {
    IHub.AssetConfig memory cfg = hub.getAssetConfig(assetId);
    assertEq(cfg.liquidityFee, EXPECTED_LIQUIDITY_FEE, 'liquidityFee');
    assertEq(cfg.feeReceiver, address(AaveV4EthereumSpokes.TREASURY_SPOKE), 'feeReceiver');
    assertEq(
      cfg.irStrategy,
      address(AaveV4EthereumIRStrategies.CORE_cirBTC_IR_STRATEGY),
      'irStrategy'
    );
    assertEq(cfg.reinvestmentController, address(0), 'reinvestmentController');
  }

  function _assertRates(
    IHub hub,
    uint256 assetId,
    uint16 optimalUsageRatio,
    uint32 baseDrawnRate,
    uint32 rateGrowthBeforeOptimal,
    uint32 rateGrowthAfterOptimal
  ) internal view {
    IAssetInterestRateStrategy.InterestRateData memory ir = IAssetInterestRateStrategy(
      hub.getAssetConfig(assetId).irStrategy
    ).getInterestRateData(assetId);
    assertEq(ir.optimalUsageRatio, optimalUsageRatio, 'optimalUsageRatio');
    assertEq(ir.baseDrawnRate, baseDrawnRate, 'baseDrawnRate');
    assertEq(ir.rateGrowthBeforeOptimal, rateGrowthBeforeOptimal, 'slope1');
    assertEq(ir.rateGrowthAfterOptimal, rateGrowthAfterOptimal, 'slope2');
  }
}
