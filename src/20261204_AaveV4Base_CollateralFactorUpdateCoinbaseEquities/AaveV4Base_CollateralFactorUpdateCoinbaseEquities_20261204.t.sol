// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {AaveV4BaseSpokes, AaveV4BaseHubs, AaveV4BaseAssets} from 'aave-address-book/AaveV4Base.sol';
import {IHub} from 'aave-v4/hub/interfaces/IHub.sol';
import {ISpoke} from 'aave-v4/spoke/interfaces/ISpoke.sol';

import 'forge-std/Test.sol';
import {ProtocolV4TestBaseBase} from 'aave-helpers/src/v4-protocol-test/ProtocolV4TestBaseBase.sol';
import {AaveV4Base_CollateralFactorUpdateCoinbaseEquities_20261204} from './AaveV4Base_CollateralFactorUpdateCoinbaseEquities_20261204.sol';

/**
 * @dev Test for AaveV4Base_CollateralFactorUpdateCoinbaseEquities_20261204
 * Uses the native Base EVM on Cobalt. Payload execution stays isolated for gas checks.
 * E2E isolation is disabled to avoid L1 data fees for unfunded pranked callers.
 * forge-config: default.networks.network = "base"
 * forge-config: default.hardfork = "base:cobalt"
 * forge-config: default.isolate = false
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261204_AaveV4Base_CollateralFactorUpdateCoinbaseEquities/AaveV4Base_CollateralFactorUpdateCoinbaseEquities_20261204.t.sol -vv
 */
contract AaveV4Base_CollateralFactorUpdateCoinbaseEquities_20261204_Test is ProtocolV4TestBaseBase {
  struct Expected {
    address underlying;
    uint16 currentCf;
    uint16 newCf;
    uint32 maxLiquidationBonus;
  }

  uint256 internal constant FORK_BLOCK = 66006107;

  uint16 internal constant AAPLc_CURRENT_CF = 78_00;
  uint16 internal constant AMZNc_CURRENT_CF = 73_00;
  uint16 internal constant GOOGLc_CURRENT_CF = 76_00;
  uint16 internal constant MSFTc_CURRENT_CF = 79_00;
  uint16 internal constant NVDAc_CURRENT_CF = 70_00;
  uint16 internal constant SPCXc_CURRENT_CF = 55_00;

  /// @dev new collateral factor of AAPLc, AMZNc, GOOGLc, MSFTc and NVDAc
  uint16 internal constant NEW_CF = 65_00;
  uint16 internal constant SPCXc_NEW_CF = 53_00;
  /// @dev collateral factor of METAc and TSLAc, not changed by the payload
  uint16 internal constant UNCHANGED_CF = 65_00;

  uint32 internal constant MAX_LIQUIDATION_BONUS = 105_50;
  uint32 internal constant SPCXc_MAX_LIQUIDATION_BONUS = 106_50;
  uint16 internal constant LIQUIDATION_FEE = 10_00;

  /// @dev live borrower at the fork block using all eight equity collaterals
  address internal constant USER_ALL_EQUITIES = 0xC4CaF38D2bE0aC5ae5d1c256984461046A4d632e;
  /// @dev live borrower at the fork block using AAPLc only
  address internal constant USER_AAPLc_ONLY = 0xbC5Fc6c2B5F85B5040354a24777a14647095695E;

  AaveV4Base_CollateralFactorUpdateCoinbaseEquities_20261204 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('base'), FORK_BLOCK);
    proposal = new AaveV4Base_CollateralFactorUpdateCoinbaseEquities_20261204();
  }

  /**
   * @dev executes the payload with config snapshots and diff; e2e runs separately
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest({
      reportName: 'AaveV4Base_CollateralFactorUpdateCoinbaseEquities_20261204',
      payload: address(proposal),
      runE2E: false,
      testPositionManagers: false,
      runSeatbelt: false
    });
  }

  function test_e2e() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    e2eTestAllSpokes({spokes: _getSpokes(), testPositionManagers: false});
    e2eTestAllTokenizationSpokes(_getTokenizationSpokes());
  }

  function _updated() internal pure returns (Expected[6] memory) {
    return [
      Expected(AaveV4BaseAssets.AAPLc_UNDERLYING, AAPLc_CURRENT_CF, NEW_CF, MAX_LIQUIDATION_BONUS),
      Expected(AaveV4BaseAssets.AMZNc_UNDERLYING, AMZNc_CURRENT_CF, NEW_CF, MAX_LIQUIDATION_BONUS),
      Expected(
        AaveV4BaseAssets.GOOGLc_UNDERLYING,
        GOOGLc_CURRENT_CF,
        NEW_CF,
        MAX_LIQUIDATION_BONUS
      ),
      Expected(AaveV4BaseAssets.MSFTc_UNDERLYING, MSFTc_CURRENT_CF, NEW_CF, MAX_LIQUIDATION_BONUS),
      Expected(AaveV4BaseAssets.NVDAc_UNDERLYING, NVDAc_CURRENT_CF, NEW_CF, MAX_LIQUIDATION_BONUS),
      Expected(
        AaveV4BaseAssets.SPCXc_UNDERLYING,
        SPCXc_CURRENT_CF,
        SPCXc_NEW_CF,
        SPCXc_MAX_LIQUIDATION_BONUS
      )
    ];
  }

  function _equities() internal pure returns (address[8] memory) {
    return [
      AaveV4BaseAssets.AAPLc_UNDERLYING,
      AaveV4BaseAssets.AMZNc_UNDERLYING,
      AaveV4BaseAssets.GOOGLc_UNDERLYING,
      AaveV4BaseAssets.METAc_UNDERLYING,
      AaveV4BaseAssets.MSFTc_UNDERLYING,
      AaveV4BaseAssets.NVDAc_UNDERLYING,
      AaveV4BaseAssets.TSLAc_UNDERLYING,
      AaveV4BaseAssets.SPCXc_UNDERLYING
    ];
  }

  function _reserveId(address underlying) internal view returns (uint256) {
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    return
      ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE)).getReserveId(
        address(hub),
        hub.getAssetId(underlying)
      );
  }

  function test_preState() public view {
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    Expected[6] memory e = _updated();
    for (uint256 i; i < e.length; ++i) {
      uint256 reserveId = _reserveId(e[i].underlying);
      ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
      ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
        reserveId,
        reserve.dynamicConfigKey
      );
      assertEq(uint256(dyn.collateralFactor), uint256(e[i].currentCf), 'pre collateralFactor');
      assertEq(
        uint256(dyn.maxLiquidationBonus),
        uint256(e[i].maxLiquidationBonus),
        'pre maxLiquidationBonus'
      );
      assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'pre liquidationFee');
    }
  }

  /// @dev each update is a new dynamic config key; the previous key keeps its values,
  /// so existing positions stay on their current parameters until they act.
  function test_newKeyAddedAndPreviousKeyUnchanged() public {
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    Expected[6] memory e = _updated();
    uint32[6] memory oldKeys;
    ISpoke.ReserveConfig[6] memory oldCfgs;
    for (uint256 i; i < e.length; ++i) {
      uint256 reserveId = _reserveId(e[i].underlying);
      oldKeys[i] = spoke.getReserve(reserveId).dynamicConfigKey;
      oldCfgs[i] = spoke.getReserveConfig(reserveId);
    }

    GovV3Helpers.executePayload(vm, address(proposal));

    for (uint256 i; i < e.length; ++i) {
      uint256 reserveId = _reserveId(e[i].underlying);
      assertEq(
        uint256(spoke.getReserve(reserveId).dynamicConfigKey),
        uint256(oldKeys[i]) + 1,
        'new key not added'
      );
      ISpoke.DynamicReserveConfig memory prev = spoke.getDynamicReserveConfig(
        reserveId,
        oldKeys[i]
      );
      assertEq(uint256(prev.collateralFactor), uint256(e[i].currentCf), 'previous key changed');
      assertEq(
        uint256(prev.maxLiquidationBonus),
        uint256(e[i].maxLiquidationBonus),
        'previous key LB changed'
      );
      assertEq(uint256(prev.liquidationFee), uint256(LIQUIDATION_FEE), 'previous key fee changed');

      ISpoke.ReserveConfig memory cfg = spoke.getReserveConfig(reserveId);
      assertEq(
        uint256(cfg.collateralRisk),
        uint256(oldCfgs[i].collateralRisk),
        'collateralRisk changed'
      );
      assertEq(cfg.paused, oldCfgs[i].paused, 'paused changed');
      assertEq(cfg.frozen, oldCfgs[i].frozen, 'frozen changed');
      assertEq(cfg.borrowable, oldCfgs[i].borrowable, 'borrowable changed');
    }
  }

  /// @dev live borrowers at the fork block: one using all eight equity collaterals, one using
  /// AAPLc only at its current 78% CF. The update must not change their health factor or move
  /// them off their current dynamic config key.
  function test_existingPositionsUnaffected() public {
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    address[2] memory users = [USER_ALL_EQUITIES, USER_AAPLc_ONLY];
    uint256[2] memory expectedCollaterals = [uint256(8), 1];
    address[8] memory equities = _equities();
    ISpoke.UserAccountData[2] memory before;
    uint32[8][2] memory keysBefore;
    for (uint256 u; u < users.length; ++u) {
      before[u] = spoke.getUserAccountData(users[u]);
      assertGt(before[u].borrowCount, 0, 'user has no debt');
      uint256 collaterals;
      for (uint256 i; i < equities.length; ++i) {
        uint256 reserveId = _reserveId(equities[i]);
        (bool isCollateral, ) = spoke.getUserReserveStatus(reserveId, users[u]);
        if (!isCollateral) {
          continue;
        }
        ++collaterals;
        keysBefore[u][i] = spoke.getUserPosition(reserveId, users[u]).dynamicConfigKey;
      }
      assertEq(collaterals, expectedCollaterals[u], 'unexpected collateral count');
    }

    GovV3Helpers.executePayload(vm, address(proposal));

    for (uint256 u; u < users.length; ++u) {
      ISpoke.UserAccountData memory afterData = spoke.getUserAccountData(users[u]);
      assertEq(afterData.healthFactor, before[u].healthFactor, 'health factor changed');
      assertEq(
        afterData.avgCollateralFactor,
        before[u].avgCollateralFactor,
        'avg collateral factor changed'
      );
      for (uint256 i; i < equities.length; ++i) {
        uint256 reserveId = _reserveId(equities[i]);
        (bool isCollateral, ) = spoke.getUserReserveStatus(reserveId, users[u]);
        if (!isCollateral) {
          continue;
        }
        assertEq(
          uint256(spoke.getUserPosition(reserveId, users[u]).dynamicConfigKey),
          uint256(keysBefore[u][i]),
          'user moved off previous key'
        );
      }
    }
  }

  function test_untouchedReserves() public {
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    address[3] memory untouched = [
      AaveV4BaseAssets.METAc_UNDERLYING,
      AaveV4BaseAssets.TSLAc_UNDERLYING,
      AaveV4BaseAssets.USDC_UNDERLYING
    ];
    uint32[3] memory keys;
    for (uint256 i; i < untouched.length; ++i) {
      keys[i] = spoke.getReserve(_reserveId(untouched[i])).dynamicConfigKey;
    }
    uint256 reserveCount = spoke.getReserveCount();

    GovV3Helpers.executePayload(vm, address(proposal));

    assertEq(spoke.getReserveCount(), reserveCount, 'reserve count changed');
    for (uint256 i; i < untouched.length; ++i) {
      assertEq(
        uint256(spoke.getReserve(_reserveId(untouched[i])).dynamicConfigKey),
        uint256(keys[i]),
        'untouched reserve key changed'
      );
    }
    // METAc and TSLAc keep their collateral factor
    for (uint256 i; i < 2; ++i) {
      uint256 reserveId = _reserveId(untouched[i]);
      ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
        reserveId,
        spoke.getReserve(reserveId).dynamicConfigKey
      );
      assertEq(
        uint256(dyn.collateralFactor),
        uint256(UNCHANGED_CF),
        'untouched reserve CF changed'
      );
    }
  }

  function test_spokeDynamicReserveConfigAddition_MAG7_SPOKE_AAPLc() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(AaveV4BaseAssets.AAPLc_UNDERLYING);
    uint256 reserveId = spoke.getReserveId(address(hub), assetId);
    ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
    ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
      reserveId,
      reserve.dynamicConfigKey
    );
    assertEq(uint256(dyn.collateralFactor), uint256(NEW_CF), 'collateralFactor mismatch');
    assertEq(
      uint256(dyn.maxLiquidationBonus),
      uint256(MAX_LIQUIDATION_BONUS),
      'maxLiquidationBonus mismatch'
    );
    assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'liquidationFee mismatch');
  }

  function test_spokeDynamicReserveConfigAddition_MAG7_SPOKE_AMZNc() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(AaveV4BaseAssets.AMZNc_UNDERLYING);
    uint256 reserveId = spoke.getReserveId(address(hub), assetId);
    ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
    ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
      reserveId,
      reserve.dynamicConfigKey
    );
    assertEq(uint256(dyn.collateralFactor), uint256(NEW_CF), 'collateralFactor mismatch');
    assertEq(
      uint256(dyn.maxLiquidationBonus),
      uint256(MAX_LIQUIDATION_BONUS),
      'maxLiquidationBonus mismatch'
    );
    assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'liquidationFee mismatch');
  }

  function test_spokeDynamicReserveConfigAddition_MAG7_SPOKE_GOOGLc() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(AaveV4BaseAssets.GOOGLc_UNDERLYING);
    uint256 reserveId = spoke.getReserveId(address(hub), assetId);
    ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
    ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
      reserveId,
      reserve.dynamicConfigKey
    );
    assertEq(uint256(dyn.collateralFactor), uint256(NEW_CF), 'collateralFactor mismatch');
    assertEq(
      uint256(dyn.maxLiquidationBonus),
      uint256(MAX_LIQUIDATION_BONUS),
      'maxLiquidationBonus mismatch'
    );
    assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'liquidationFee mismatch');
  }

  function test_spokeDynamicReserveConfigAddition_MAG7_SPOKE_MSFTc() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(AaveV4BaseAssets.MSFTc_UNDERLYING);
    uint256 reserveId = spoke.getReserveId(address(hub), assetId);
    ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
    ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
      reserveId,
      reserve.dynamicConfigKey
    );
    assertEq(uint256(dyn.collateralFactor), uint256(NEW_CF), 'collateralFactor mismatch');
    assertEq(
      uint256(dyn.maxLiquidationBonus),
      uint256(MAX_LIQUIDATION_BONUS),
      'maxLiquidationBonus mismatch'
    );
    assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'liquidationFee mismatch');
  }

  function test_spokeDynamicReserveConfigAddition_MAG7_SPOKE_NVDAc() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(AaveV4BaseAssets.NVDAc_UNDERLYING);
    uint256 reserveId = spoke.getReserveId(address(hub), assetId);
    ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
    ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
      reserveId,
      reserve.dynamicConfigKey
    );
    assertEq(uint256(dyn.collateralFactor), uint256(NEW_CF), 'collateralFactor mismatch');
    assertEq(
      uint256(dyn.maxLiquidationBonus),
      uint256(MAX_LIQUIDATION_BONUS),
      'maxLiquidationBonus mismatch'
    );
    assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'liquidationFee mismatch');
  }

  function test_spokeDynamicReserveConfigAddition_MAG7_SPOKE_SPCXc() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(AaveV4BaseAssets.SPCXc_UNDERLYING);
    uint256 reserveId = spoke.getReserveId(address(hub), assetId);
    ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
    ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
      reserveId,
      reserve.dynamicConfigKey
    );
    assertEq(uint256(dyn.collateralFactor), uint256(SPCXc_NEW_CF), 'collateralFactor mismatch');
    assertEq(
      uint256(dyn.maxLiquidationBonus),
      uint256(SPCXc_MAX_LIQUIDATION_BONUS),
      'maxLiquidationBonus mismatch'
    );
    assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'liquidationFee mismatch');
  }
}
