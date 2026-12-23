// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IAaveV4ConfigEngine as IConfigEngine, IHub, ISpoke} from 'aave-address-book/AaveV4.sol';
import {EngineFlags} from 'aave-v4/config-engine/libraries/EngineFlags.sol';
import {IAssetInterestRateStrategy} from 'aave-v4/hub/interfaces/IAssetInterestRateStrategy.sol';
import {IRiskStewardV4} from 'src/interfaces/IRiskStewardV4.sol';

import {AaveV4TempoActivationTestBase} from './AaveV4TempoActivationTestBase.sol';

/**
 * @dev The Tempo risk steward once the payload has run: the Risk Council can use every update the
 *      market has a target for, within the configured bounds. That it is unusable before the
 *      payload is in AaveV4TempoPreActivationState.t.sol. The price cap and Pendle discount rate
 *      updates are left out: the market has no adapter of those kinds.
 * forge-config: default.networks.network = "tempo"
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261217_AaveV4Tempo_AaveV4TempoActivation/AaveV4TempoRiskSteward.t.sol -vv
 */
contract AaveV4TempoRiskSteward_Test is AaveV4TempoActivationTestBase {
  /// @dev OUSD caps on the Main Spoke, in whole tokens.
  uint256 internal constant ADD_CAP = 25_000_000;
  uint256 internal constant DRAW_CAP = 22_500_000;

  /// @dev The steward lets a cap move by 100% of its value per update.
  function test_riskCouncilCanUpdateCapsWithinBounds() public activated {
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(_capsUpdate({addCap: 2 * ADD_CAP, drawCap: 2 * DRAW_CAP}));

    IHub.SpokeConfig memory config = HUB.getSpokeConfig(OUSD_ID, address(SPOKE));
    assertEq(config.addCap, 2 * ADD_CAP, 'add cap');
    assertEq(config.drawCap, 2 * DRAW_CAP, 'draw cap');
    assertEq(config.riskPremiumThreshold, 1100_00, 'risk premium threshold');
    assertTrue(config.active, 'active');
    assertFalse(config.halted, 'halted');

    IRiskStewardV4.HubSpokeAssetDebounce memory debounce = RISK_STEWARD.getHubSpokeAssetDebounce({
      hub: address(HUB),
      spoke: address(SPOKE),
      asset: OUSD
    });
    assertEq(debounce.addCap, block.timestamp, 'add cap debounce');
    assertEq(debounce.drawCap, block.timestamp, 'draw cap debounce');
  }

  function test_riskCouncilCannotUpdateCapsOutOfBounds() public activated {
    IConfigEngine.SpokeConfigUpdate[] memory aboveAddCapBound = _capsUpdate({
      addCap: 2 * ADD_CAP + 1,
      drawCap: EngineFlags.KEEP_CURRENT
    });
    vm.expectRevert(IRiskStewardV4.UpdateNotInRange.selector, address(RISK_STEWARD));
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(aboveAddCapBound);

    IConfigEngine.SpokeConfigUpdate[] memory aboveDrawCapBound = _capsUpdate({
      addCap: EngineFlags.KEEP_CURRENT,
      drawCap: 2 * DRAW_CAP + 1
    });
    vm.expectRevert(IRiskStewardV4.UpdateNotInRange.selector, address(RISK_STEWARD));
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(aboveDrawCapBound);

    IHub.SpokeConfig memory config = HUB.getSpokeConfig(OUSD_ID, address(SPOKE));
    assertEq(config.addCap, ADD_CAP, 'add cap');
    assertEq(config.drawCap, DRAW_CAP, 'draw cap');
  }

  function test_riskCouncilCannotUpdateCapsBeforeCooldown() public activated {
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(_capsUpdate({addCap: 2 * ADD_CAP, drawCap: 2 * DRAW_CAP}));

    skip(36 hours - 1);
    IConfigEngine.SpokeConfigUpdate[] memory update = _capsUpdate({
      addCap: 3 * ADD_CAP,
      drawCap: EngineFlags.KEEP_CURRENT
    });
    vm.expectRevert(IRiskStewardV4.DebounceNotRespected.selector, address(RISK_STEWARD));
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(update);

    skip(1);
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(update);
    assertEq(HUB.getSpokeConfig(OUSD_ID, address(SPOKE)).addCap, 3 * ADD_CAP, 'add cap');
  }

  function test_onlyRiskCouncilCanUpdateCaps() public activated {
    IConfigEngine.SpokeConfigUpdate[] memory update = _capsUpdate({
      addCap: 2 * ADD_CAP,
      drawCap: 2 * DRAW_CAP
    });
    address[3] memory others = [SECURITY_COUNCIL, EXECUTOR, DEPLOYER];
    for (uint256 i; i < others.length; ++i) {
      vm.expectRevert(address(RISK_STEWARD));
      vm.prank(others[i]);
      RISK_STEWARD.updateHubSpokeCaps(update);
    }
  }

  /// @dev Once the Executor owns the steward, the deployer can no longer change its config.
  function test_onlyExecutorCanSetConfig() public activated {
    IRiskStewardV4.Config memory config = RISK_STEWARD.getConfig();
    address[3] memory others = [SECURITY_COUNCIL, RISK_COUNCIL, DEPLOYER];
    for (uint256 i; i < others.length; ++i) {
      vm.expectRevert(address(RISK_STEWARD));
      vm.prank(others[i]);
      RISK_STEWARD.setConfig(config);
    }

    config.hub.cap.addCap.minDelay += 1;
    vm.prank(EXECUTOR);
    RISK_STEWARD.setConfig(config);
    assertEq(abi.encode(RISK_STEWARD.getConfig()), abi.encode(config), 'config');
  }

  function test_riskCouncilCanUpdateInterestRates() public activated {
    IAssetInterestRateStrategy.InterestRateData memory expected = _interestRateData();
    expected.optimalUsageRatio += 3_00;
    expected.baseDrawnRate += 3_00;
    expected.rateGrowthBeforeOptimal += 3_00;
    expected.rateGrowthAfterOptimal += 20_00;

    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubAssetIRs(_interestRateUpdate(expected));

    assertEq(abi.encode(_interestRateData()), abi.encode(expected), 'interest rate data');

    IRiskStewardV4.HubAssetDebounce memory debounce = RISK_STEWARD.getHubAssetDebounce({
      hub: address(HUB),
      asset: OUSD
    });
    assertEq(debounce.optimalUsageRatio, block.timestamp, 'optimal usage ratio debounce');
    assertEq(debounce.baseDrawnRate, block.timestamp, 'base drawn rate debounce');
    assertEq(
      debounce.rateGrowthBeforeOptimal,
      block.timestamp,
      'rate growth before optimal debounce'
    );
    assertEq(
      debounce.rateGrowthAfterOptimal,
      block.timestamp,
      'rate growth after optimal debounce'
    );
  }

  function test_riskCouncilCannotUpdateInterestRatesOutOfBounds() public activated {
    IAssetInterestRateStrategy.InterestRateData memory current = _interestRateData();

    IAssetInterestRateStrategy.InterestRateData memory outOfBounds = _interestRateData();
    outOfBounds.optimalUsageRatio += 3_00 + 1;
    _expectUpdateNotInRange();
    RISK_STEWARD.updateHubAssetIRs(_interestRateUpdate(outOfBounds));

    outOfBounds = _interestRateData();
    outOfBounds.baseDrawnRate += 3_00 + 1;
    _expectUpdateNotInRange();
    RISK_STEWARD.updateHubAssetIRs(_interestRateUpdate(outOfBounds));

    outOfBounds = _interestRateData();
    outOfBounds.rateGrowthBeforeOptimal += 3_00 + 1;
    _expectUpdateNotInRange();
    RISK_STEWARD.updateHubAssetIRs(_interestRateUpdate(outOfBounds));

    outOfBounds = _interestRateData();
    outOfBounds.rateGrowthAfterOptimal += 20_00 + 1;
    _expectUpdateNotInRange();
    RISK_STEWARD.updateHubAssetIRs(_interestRateUpdate(outOfBounds));

    assertEq(abi.encode(_interestRateData()), abi.encode(current), 'interest rate data');
  }

  function test_riskCouncilCanUpdateCollateralRisk() public activated {
    uint256 collateralRisk = uint256(SPOKE.getReserveConfig(CBBTC_ID).collateralRisk) + 300_00;

    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateReserveConfigs(_collateralRiskUpdate(collateralRisk));

    assertEq(SPOKE.getReserveConfig(CBBTC_ID).collateralRisk, collateralRisk, 'collateral risk');
    assertEq(
      RISK_STEWARD
        .getSpokeReserveDebounce({spoke: address(SPOKE), hub: address(HUB), asset: CBBTC})
        .collateralRisk,
      block.timestamp,
      'collateral risk debounce'
    );
  }

  function test_riskCouncilCannotUpdateCollateralRiskOutOfBounds() public activated {
    uint256 current = SPOKE.getReserveConfig(CBBTC_ID).collateralRisk;

    _expectUpdateNotInRange();
    RISK_STEWARD.updateReserveConfigs(_collateralRiskUpdate(current + 300_00 + 1));

    assertEq(SPOKE.getReserveConfig(CBBTC_ID).collateralRisk, current, 'collateral risk');
  }

  function test_riskCouncilCanUpdateDynamicReserveConfig() public activated {
    uint32 key = SPOKE.getReserve(CBBTC_ID).dynamicConfigKey;
    ISpoke.DynamicReserveConfig memory current = SPOKE.getDynamicReserveConfig(CBBTC_ID, key);
    uint256 collateralFactor = uint256(current.collateralFactor) + 50;
    uint256 maxLiquidationBonus = uint256(current.maxLiquidationBonus) + 50;

    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateDynamicReserveConfigs(
      _dynamicConfigUpdate({
        key: key,
        collateralFactor: collateralFactor,
        maxLiquidationBonus: maxLiquidationBonus
      })
    );

    assertEq(SPOKE.getReserve(CBBTC_ID).dynamicConfigKey, key, 'dynamic config key');
    ISpoke.DynamicReserveConfig memory updated = SPOKE.getDynamicReserveConfig(CBBTC_ID, key);
    assertEq(updated.collateralFactor, collateralFactor, 'collateral factor');
    assertEq(updated.maxLiquidationBonus, maxLiquidationBonus, 'max liquidation bonus');
    assertEq(updated.liquidationFee, current.liquidationFee, 'liquidation fee');
    _assertDynamicDebounceIsNow();
  }

  function test_riskCouncilCannotUpdateDynamicReserveConfigOutOfBounds() public activated {
    uint32 key = SPOKE.getReserve(CBBTC_ID).dynamicConfigKey;
    ISpoke.DynamicReserveConfig memory current = SPOKE.getDynamicReserveConfig(CBBTC_ID, key);

    _expectUpdateNotInRange();
    RISK_STEWARD.updateDynamicReserveConfigs(
      _dynamicConfigUpdate({
        key: key,
        collateralFactor: uint256(current.collateralFactor) + 50 + 1,
        maxLiquidationBonus: EngineFlags.KEEP_CURRENT
      })
    );

    _expectUpdateNotInRange();
    RISK_STEWARD.updateDynamicReserveConfigs(
      _dynamicConfigUpdate({
        key: key,
        collateralFactor: EngineFlags.KEEP_CURRENT,
        maxLiquidationBonus: uint256(current.maxLiquidationBonus) + 50 + 1
      })
    );

    assertEq(
      abi.encode(SPOKE.getDynamicReserveConfig(CBBTC_ID, key)),
      abi.encode(current),
      'dynamic config'
    );
  }

  function test_riskCouncilCanAddDynamicReserveConfig() public activated {
    uint32 key = SPOKE.getReserve(CBBTC_ID).dynamicConfigKey;
    ISpoke.DynamicReserveConfig memory current = SPOKE.getDynamicReserveConfig(CBBTC_ID, key);
    ISpoke.DynamicReserveConfig memory added = SPOKE.getDynamicReserveConfig(CBBTC_ID, key);
    added.collateralFactor += 5_00;
    added.maxLiquidationBonus += 50;

    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.addDynamicReserveConfigs(_dynamicConfigAddition(added));

    assertEq(SPOKE.getReserve(CBBTC_ID).dynamicConfigKey, key + 1, 'dynamic config key');
    assertEq(
      abi.encode(SPOKE.getDynamicReserveConfig(CBBTC_ID, key + 1)),
      abi.encode(added),
      'added dynamic config'
    );
    assertEq(
      abi.encode(SPOKE.getDynamicReserveConfig(CBBTC_ID, key)),
      abi.encode(current),
      'previous dynamic config'
    );
    _assertDynamicDebounceIsNow();
  }

  function test_riskCouncilCannotAddDynamicReserveConfigOutOfBounds() public activated {
    uint32 key = SPOKE.getReserve(CBBTC_ID).dynamicConfigKey;

    ISpoke.DynamicReserveConfig memory outOfBounds = SPOKE.getDynamicReserveConfig(CBBTC_ID, key);
    outOfBounds.collateralFactor += 5_00 + 1;
    _expectUpdateNotInRange();
    RISK_STEWARD.addDynamicReserveConfigs(_dynamicConfigAddition(outOfBounds));

    outOfBounds = SPOKE.getDynamicReserveConfig(CBBTC_ID, key);
    outOfBounds.maxLiquidationBonus += 50 + 1;
    _expectUpdateNotInRange();
    RISK_STEWARD.addDynamicReserveConfigs(_dynamicConfigAddition(outOfBounds));

    assertEq(SPOKE.getReserve(CBBTC_ID).dynamicConfigKey, key, 'dynamic config key');
  }

  /// @dev The health factor bounds are relative: 5% of the current value.
  function test_riskCouncilCanUpdateLiquidationConfig() public activated {
    ISpoke.LiquidationConfig memory current = SPOKE.getLiquidationConfig();
    uint256 targetHealthFactor = _increasedBy5Percent(current.targetHealthFactor);
    uint256 healthFactorForMaxBonus = _increasedBy5Percent(current.healthFactorForMaxBonus);
    uint256 liquidationBonusFactor = uint256(current.liquidationBonusFactor) + 5_00;

    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateSpokeLiquidationConfigs(
      _liquidationConfigUpdate({
        targetHealthFactor: targetHealthFactor,
        healthFactorForMaxBonus: healthFactorForMaxBonus,
        liquidationBonusFactor: liquidationBonusFactor
      })
    );

    ISpoke.LiquidationConfig memory updated = SPOKE.getLiquidationConfig();
    assertEq(updated.targetHealthFactor, targetHealthFactor, 'target health factor');
    assertEq(
      updated.healthFactorForMaxBonus,
      healthFactorForMaxBonus,
      'health factor for max bonus'
    );
    assertEq(updated.liquidationBonusFactor, liquidationBonusFactor, 'liquidation bonus factor');

    IRiskStewardV4.SpokeLiquidationDebounce memory debounce = RISK_STEWARD
      .getSpokeLiquidationDebounce(address(SPOKE));
    assertEq(debounce.targetHealthFactor, block.timestamp, 'target health factor debounce');
    assertEq(
      debounce.healthFactorForMaxBonus,
      block.timestamp,
      'health factor for max bonus debounce'
    );
    assertEq(debounce.liquidationBonusFactor, block.timestamp, 'liquidation bonus factor debounce');
  }

  function test_riskCouncilCannotUpdateLiquidationConfigOutOfBounds() public activated {
    ISpoke.LiquidationConfig memory current = SPOKE.getLiquidationConfig();

    _expectUpdateNotInRange();
    RISK_STEWARD.updateSpokeLiquidationConfigs(
      _liquidationConfigUpdate({
        targetHealthFactor: _increasedBy5Percent(current.targetHealthFactor) + 1,
        healthFactorForMaxBonus: EngineFlags.KEEP_CURRENT,
        liquidationBonusFactor: EngineFlags.KEEP_CURRENT
      })
    );

    _expectUpdateNotInRange();
    RISK_STEWARD.updateSpokeLiquidationConfigs(
      _liquidationConfigUpdate({
        targetHealthFactor: EngineFlags.KEEP_CURRENT,
        healthFactorForMaxBonus: _increasedBy5Percent(current.healthFactorForMaxBonus) + 1,
        liquidationBonusFactor: EngineFlags.KEEP_CURRENT
      })
    );

    _expectUpdateNotInRange();
    RISK_STEWARD.updateSpokeLiquidationConfigs(
      _liquidationConfigUpdate({
        targetHealthFactor: EngineFlags.KEEP_CURRENT,
        healthFactorForMaxBonus: EngineFlags.KEEP_CURRENT,
        liquidationBonusFactor: uint256(current.liquidationBonusFactor) + 5_00 + 1
      })
    );

    assertEq(abi.encode(SPOKE.getLiquidationConfig()), abi.encode(current), 'liquidation config');
  }

  function _increasedBy5Percent(uint256 value) internal pure returns (uint256) {
    return value + (value * 5_00) / 100_00;
  }

  function _expectUpdateNotInRange() internal {
    vm.expectRevert(IRiskStewardV4.UpdateNotInRange.selector, address(RISK_STEWARD));
    vm.prank(RISK_COUNCIL);
  }

  function _assertDynamicDebounceIsNow() internal view {
    IRiskStewardV4.SpokeDynamicDebounce memory debounce = RISK_STEWARD.getSpokeDynamicDebounce({
      spoke: address(SPOKE),
      hub: address(HUB),
      asset: CBBTC
    });
    assertEq(debounce.collateralFactor, block.timestamp, 'collateral factor debounce');
    assertEq(debounce.maxLiquidationBonus, block.timestamp, 'max liquidation bonus debounce');
  }

  function _interestRateData()
    internal
    view
    returns (IAssetInterestRateStrategy.InterestRateData memory)
  {
    return
      IAssetInterestRateStrategy(HUB.getAssetConfig(OUSD_ID).irStrategy).getInterestRateData(
        OUSD_ID
      );
  }

  function _interestRateUpdate(
    IAssetInterestRateStrategy.InterestRateData memory irData
  ) internal pure returns (IConfigEngine.AssetConfigUpdate[] memory updates) {
    updates = new IConfigEngine.AssetConfigUpdate[](1);
    updates[0] = IConfigEngine.AssetConfigUpdate({
      hubConfigurator: HUB_CONFIGURATOR,
      hub: address(HUB),
      underlying: OUSD,
      liquidityFee: EngineFlags.KEEP_CURRENT,
      feeReceiver: EngineFlags.KEEP_CURRENT_ADDRESS,
      irStrategy: EngineFlags.KEEP_CURRENT_ADDRESS,
      irData: irData,
      reinvestmentController: EngineFlags.KEEP_CURRENT_ADDRESS
    });
  }

  function _collateralRiskUpdate(
    uint256 collateralRisk
  ) internal pure returns (IConfigEngine.ReserveConfigUpdate[] memory updates) {
    updates = new IConfigEngine.ReserveConfigUpdate[](1);
    updates[0] = IConfigEngine.ReserveConfigUpdate({
      spokeConfigurator: SPOKE_CONFIGURATOR,
      spoke: address(SPOKE),
      hub: address(HUB),
      underlying: CBBTC,
      priceSource: EngineFlags.KEEP_CURRENT_ADDRESS,
      collateralRisk: collateralRisk,
      paused: EngineFlags.KEEP_CURRENT,
      frozen: EngineFlags.KEEP_CURRENT,
      borrowable: EngineFlags.KEEP_CURRENT,
      receiveSharesEnabled: EngineFlags.KEEP_CURRENT
    });
  }

  function _dynamicConfigUpdate(
    uint32 key,
    uint256 collateralFactor,
    uint256 maxLiquidationBonus
  ) internal pure returns (IConfigEngine.DynamicReserveConfigUpdate[] memory updates) {
    updates = new IConfigEngine.DynamicReserveConfigUpdate[](1);
    updates[0] = IConfigEngine.DynamicReserveConfigUpdate({
      spokeConfigurator: SPOKE_CONFIGURATOR,
      spoke: address(SPOKE),
      hub: address(HUB),
      underlying: CBBTC,
      dynamicConfigKey: key,
      collateralFactor: collateralFactor,
      maxLiquidationBonus: maxLiquidationBonus,
      liquidationFee: EngineFlags.KEEP_CURRENT
    });
  }

  function _dynamicConfigAddition(
    ISpoke.DynamicReserveConfig memory dynamicConfig
  ) internal pure returns (IConfigEngine.DynamicReserveConfigAddition[] memory additions) {
    additions = new IConfigEngine.DynamicReserveConfigAddition[](1);
    additions[0] = IConfigEngine.DynamicReserveConfigAddition({
      spokeConfigurator: SPOKE_CONFIGURATOR,
      spoke: address(SPOKE),
      hub: address(HUB),
      underlying: CBBTC,
      dynamicConfig: dynamicConfig
    });
  }

  function _liquidationConfigUpdate(
    uint256 targetHealthFactor,
    uint256 healthFactorForMaxBonus,
    uint256 liquidationBonusFactor
  ) internal pure returns (IConfigEngine.LiquidationConfigUpdate[] memory updates) {
    updates = new IConfigEngine.LiquidationConfigUpdate[](1);
    updates[0] = IConfigEngine.LiquidationConfigUpdate({
      spokeConfigurator: SPOKE_CONFIGURATOR,
      spoke: address(SPOKE),
      targetHealthFactor: targetHealthFactor,
      healthFactorForMaxBonus: healthFactorForMaxBonus,
      liquidationBonusFactor: liquidationBonusFactor
    });
  }
}
