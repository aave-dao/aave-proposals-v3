// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IOwnable} from 'aave-address-book/common/IOwnable.sol';
import {IHub, ISpoke, IBasicInterestRateStrategy} from 'aave-address-book/AaveV4.sol';
import {AggregatorInterface} from 'aave-v3-origin/contracts/dependencies/chainlink/AggregatorInterface.sol';
import {IAccessManaged} from 'aave-v4/dependencies/openzeppelin/IAccessManaged.sol';
import {IAssetInterestRateStrategy} from 'aave-v4/hub/interfaces/IAssetInterestRateStrategy.sol';
import {IPositionManagerBase} from 'aave-v4/position-manager/interfaces/IPositionManagerBase.sol';
import {Roles} from 'aave-v4/deployments/utils/libraries/Roles.sol';
import {RiskStewardV4Config} from 'src/helpers/risk-stewards/RiskStewardV4Config.sol';
import {IOwnable2Step} from 'src/interfaces/IOwnable2Step.sol';
import {ISafe} from 'src/interfaces/ISafe.sol';

import {AaveV4TempoSpokePriceFeeds, AaveV4TempoIRStrategies, AaveV4TempoPositionManagers, AaveV4TempoExternalLibraries, AaveV4TempoAssets} from './AaveV4Tempo.sol';
import {MiscTempo} from './MiscTempo.sol';
import {AaveV4TempoPreActivation} from './AaveV4TempoPreActivation.sol';
import {AaveV4TempoActivationTestBase} from './AaveV4TempoActivationTestBase.sol';

/**
 * @dev The Tempo market once the payload has run: roles, owners, the risk steward and every
 *      parameter of the Core Hub, the Main Spoke and the OUSD TokenizationSpoke, against the values
 *      of AaveV4TempoActivation.md. The OUSD TokenizationSpoke is still halted.
 * forge-config: default.networks.network = "tempo"
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261217_AaveV4Tempo_AaveV4TempoActivation/AaveV4TempoEndState.t.sol -vv
 */
contract AaveV4TempoEndState_Test is AaveV4TempoActivationTestBase {
  uint40 internal constant MAX_SPOKE_CAP = type(uint40).max;

  address internal constant RISK_COUNCIL_SIGNER_1 = 0x2B99790c35a401be873FA7Eb514D9220736BB1cA;
  address internal constant RISK_COUNCIL_SIGNER_2 = 0xb291232F480F41c75802C4a60F1D2AC03404Afef;

  function setUp() public override {
    super.setUp();
    _executeThroughSecurityCouncil(address(proposal));
  }

  function test_onlyTokenizationSpokePairHalted() public view {
    _assertHalted({tokenizationPair: true, otherPairs: false});
  }

  function test_accessManagerRoleMembers() public view {
    address steward = address(RISK_STEWARD);
    // prettier-ignore
    {
      _assertRoleMembers(Roles.ACCESS_MANAGER_ADMIN_ROLE,                  _list(SECURITY_COUNCIL, EXECUTOR));
      _assertRoleMembers(Roles.HUB_DOMAIN_ADMIN_ROLE,                      _list());
      _assertRoleMembers(Roles.HUB_CONFIGURATOR_ROLE,                      _list(address(HUB_CONFIGURATOR), SECURITY_COUNCIL));
      _assertRoleMembers(Roles.HUB_FEE_MINTER_ROLE,                        _list(SECURITY_COUNCIL));
      _assertRoleMembers(Roles.HUB_DEFICIT_ELIMINATOR_ROLE,                _list(SECURITY_COUNCIL));
      _assertRoleMembers(Roles.HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE,         _list(EXECUTOR, steward));
      _assertRoleMembers(Roles.SPOKE_DOMAIN_ADMIN_ROLE,                    _list());
      _assertRoleMembers(Roles.SPOKE_CONFIGURATOR_ROLE,                    _list(address(SPOKE_CONFIGURATOR), SECURITY_COUNCIL));
      _assertRoleMembers(Roles.SPOKE_USER_POSITION_UPDATER_ROLE,           _list(SECURITY_COUNCIL));
      _assertRoleMembers(Roles.SPOKE_CONFIGURATOR_DOMAIN_ADMIN_ROLE,       _list(EXECUTOR, SECURITY_COUNCIL, steward));
    }
  }

  function test_accessManagerIsAuthorityOfCoreContracts() public view {
    address[4] memory managed = [
      address(HUB),
      address(SPOKE),
      address(HUB_CONFIGURATOR),
      address(SPOKE_CONFIGURATOR)
    ];
    for (uint256 i; i < managed.length; ++i) {
      assertEq(IAccessManaged(managed[i]).authority(), address(ACCESS_MANAGER), 'authority');
    }
  }

  function test_proxyAdminsOwnedBySecurityCouncil() public view {
    address[4] memory proxies = [
      address(HUB),
      address(SPOKE),
      address(TOKENIZATION_SPOKE),
      TREASURY_SPOKE
    ];
    for (uint256 i; i < proxies.length; ++i) {
      assertEq(_proxyAdminOwner(proxies[i]), SECURITY_COUNCIL, 'proxy admin owner');
    }
  }

  function test_treasurySpokeGatewayAndPositionManagersOwnedBySecurityCouncil() public view {
    address[5] memory ownables = AaveV4TempoPreActivation.twoStepOwnables();
    for (uint256 i; i < ownables.length; ++i) {
      assertEq(IOwnable2Step(ownables[i]).owner(), SECURITY_COUNCIL, 'owner');
      assertEq(IOwnable2Step(ownables[i]).pendingOwner(), address(0), 'pending owner');
    }
    assertEq(IOwnable(EXECUTOR).owner(), SECURITY_COUNCIL, 'executor owner');
  }

  function test_riskSteward() public view {
    assertEq(RISK_STEWARD.owner(), EXECUTOR, 'owner');
    assertEq(RISK_STEWARD.pendingOwner(), address(0), 'pending owner');
    assertEq(RISK_STEWARD.RISK_COUNCIL(), RISK_COUNCIL, 'risk council');
    assertEq(
      abi.encode(RISK_STEWARD.getConfig()),
      abi.encode(RiskStewardV4Config.defaultConfig(HUB_CONFIGURATOR, SPOKE_CONFIGURATOR)),
      'config'
    );
  }

  function test_aclManagerRoles() public view {
    bytes32 defaultAdminRole = ACL_MANAGER.DEFAULT_ADMIN_ROLE();
    address steward = address(RISK_STEWARD);
    assertEq(
      MiscTempo.POOL_ADDRESSES_PROVIDER.getACLManager(),
      address(ACL_MANAGER),
      'ACL manager of the addresses provider'
    );

    // prettier-ignore
    {
      _assertAclRoles({account: SECURITY_COUNCIL, defaultAdmin: true,  riskAdmin: true});
      _assertAclRoles({account: EXECUTOR,         defaultAdmin: true,  riskAdmin: false});
      _assertAclRoles({account: steward,          defaultAdmin: false, riskAdmin: true});
      _assertAclRoles({account: DEPLOYER,         defaultAdmin: false, riskAdmin: false});
      _assertAclRoles({account: RISK_COUNCIL,     defaultAdmin: false, riskAdmin: false});
    }
    assertEq(ACL_MANAGER.getRoleAdmin(ACL_MANAGER.RISK_ADMIN_ROLE()), defaultAdminRole);
  }

  function test_deployerHoldsNothing() public view {
    uint64[10] memory roles = _allRoles();
    for (uint256 i; i < roles.length; ++i) {
      assertFalse(_hasRole(roles[i], DEPLOYER), 'deployer holds a role');
    }
    address[4] memory admins = AaveV4TempoPreActivation.proxyAdmins();
    for (uint256 i; i < admins.length; ++i) {
      assertNotEq(IOwnable(admins[i]).owner(), DEPLOYER, 'deployer owns a proxy admin');
    }
    address[5] memory ownables = AaveV4TempoPreActivation.twoStepOwnables();
    for (uint256 i; i < ownables.length; ++i) {
      assertNotEq(IOwnable2Step(ownables[i]).owner(), DEPLOYER, 'deployer owns a contract');
      assertNotEq(IOwnable2Step(ownables[i]).pendingOwner(), DEPLOYER, 'deployer pending owner');
    }
    assertNotEq(RISK_STEWARD.owner(), DEPLOYER, 'deployer owns the steward');
    assertNotEq(RISK_STEWARD.pendingOwner(), DEPLOYER, 'deployer pending owner of the steward');
  }

  function test_safes() public view {
    assertEq(ISafe(SECURITY_COUNCIL).getThreshold(), 5, 'Security Council threshold');
    assertEq(ISafe(SECURITY_COUNCIL).getOwners().length, 8, 'Security Council owners');
    assertEq(ISafe(RISK_COUNCIL).getThreshold(), 2, 'Risk Council threshold');
    address[] memory signers = ISafe(RISK_COUNCIL).getOwners();
    assertEq(signers.length, 2, 'Risk Council owners');
    assertTrue(
      (signers[0] == RISK_COUNCIL_SIGNER_1 && signers[1] == RISK_COUNCIL_SIGNER_2) ||
        (signers[0] == RISK_COUNCIL_SIGNER_2 && signers[1] == RISK_COUNCIL_SIGNER_1),
      'Risk Council signers'
    );
  }

  function test_hubAssets() public view {
    assertEq(HUB.getAssetCount(), ASSET_COUNT, 'asset count');
    assertEq(HUB.getAssetId(CBBTC), CBBTC_ID, 'cbBTC asset id');
    assertEq(HUB.getAssetId(OUSD), OUSD_ID, 'OUSD asset id');
    assertEq(HUB.MAX_ALLOWED_SPOKE_CAP(), MAX_SPOKE_CAP, 'max spoke cap');

    _assertHubAsset({
      assetId: CBBTC_ID,
      underlying: CBBTC,
      decimals: 6,
      irStrategy: AaveV4TempoIRStrategies.CORE_cbBTC_IR_STRATEGY,
      liquidityFee: 0,
      optimalUsageRatio: 99_00,
      baseDrawnRate: 0,
      rateGrowthBeforeOptimal: 0,
      rateGrowthAfterOptimal: 0
    });
    _assertHubAsset({
      assetId: OUSD_ID,
      underlying: OUSD,
      decimals: 6,
      irStrategy: AaveV4TempoIRStrategies.CORE_OUSD_IR_STRATEGY,
      liquidityFee: 10_00,
      optimalUsageRatio: 90_00,
      baseDrawnRate: 0,
      rateGrowthBeforeOptimal: 4_50,
      rateGrowthAfterOptimal: 20_00
    });
    assertEq(AaveV4TempoAssets.cbBTC_DECIMALS, 6, 'cbBTC decimals in the address file');
    assertEq(AaveV4TempoAssets.OUSD_DECIMALS, 6, 'OUSD decimals in the address file');
  }

  function test_spokeCapsAndRiskPremiumThresholds() public view {
    assertEq(HUB.getSpokeCount(CBBTC_ID), 2, 'cbBTC spoke count');
    assertEq(HUB.getSpokeCount(OUSD_ID), 3, 'OUSD spoke count');

    // prettier-ignore
    {
      _assertSpokeCaps({assetId: CBBTC_ID, spoke: TREASURY_SPOKE,              addCap: MAX_SPOKE_CAP, drawCap: 0,          riskPremiumThreshold: 0,       halted: false});
      _assertSpokeCaps({assetId: CBBTC_ID, spoke: address(SPOKE),              addCap: 250,           drawCap: 0,          riskPremiumThreshold: 0,       halted: false});
      _assertSpokeCaps({assetId: OUSD_ID,  spoke: TREASURY_SPOKE,              addCap: MAX_SPOKE_CAP, drawCap: 0,          riskPremiumThreshold: 0,       halted: false});
      _assertSpokeCaps({assetId: OUSD_ID,  spoke: address(SPOKE),              addCap: 25_000_000,    drawCap: 22_500_000, riskPremiumThreshold: 1100_00, halted: false});
      _assertSpokeCaps({assetId: OUSD_ID,  spoke: address(TOKENIZATION_SPOKE), addCap: 2_500_000,     drawCap: 0,          riskPremiumThreshold: 0,       halted: true});
    }
  }

  function test_reserves() public view {
    assertEq(SPOKE.getReserveCount(), ASSET_COUNT, 'reserve count');

    _assertReserve({
      reserveId: CBBTC_ID,
      underlying: CBBTC,
      collateralFactor: 78_00,
      maxLiquidationBonus: 107_77,
      liquidationFee: 10_00,
      borrowable: false
    });
    _assertReserve({
      reserveId: OUSD_ID,
      underlying: OUSD,
      collateralFactor: 0,
      maxLiquidationBonus: 100_00,
      liquidationFee: 0,
      borrowable: true
    });
  }

  function test_liquidationConfig() public view {
    ISpoke.LiquidationConfig memory config = SPOKE.getLiquidationConfig();
    assertEq(config.targetHealthFactor, 1.24e18, 'target health factor');
    assertEq(config.healthFactorForMaxBonus, 0.9e18, 'health factor for max bonus');
    assertEq(config.liquidationBonusFactor, 90_00, 'liquidation bonus factor');
  }

  function test_priceSources() public view {
    address cbBtcFeed = AaveV4TempoSpokePriceFeeds.MAIN_SPOKE_cbBTC_PRICE_FEED;
    address ousdFeed = AaveV4TempoSpokePriceFeeds.MAIN_SPOKE_OUSD_PRICE_FEED;
    assertEq(ORACLE.getReserveSource(CBBTC_ID), cbBtcFeed, 'cbBTC source');
    assertEq(ORACLE.getReserveSource(OUSD_ID), ousdFeed, 'OUSD source');
    assertEq(AggregatorInterface(cbBtcFeed).decimals(), 8, 'cbBTC feed decimals');
    assertEq(AggregatorInterface(ousdFeed).decimals(), 8, 'OUSD feed decimals');

    int256 cbBtcAnswer = AggregatorInterface(cbBtcFeed).latestAnswer();
    assertGt(cbBtcAnswer, 0, 'cbBTC answer');
    assertEq(ORACLE.getReservePrice(CBBTC_ID), uint256(cbBtcAnswer), 'cbBTC price');
    assertEq(AggregatorInterface(ousdFeed).latestAnswer(), 1e8, 'OUSD answer');
    assertEq(ORACLE.getReservePrice(OUSD_ID), 1e8, 'OUSD price');
  }

  function test_spokeAndOracleWiring() public view {
    assertEq(SPOKE.ORACLE(), address(ORACLE), 'oracle');
    assertEq(ORACLE.spoke(), address(SPOKE), 'oracle spoke');
    assertEq(ORACLE.decimals(), 8, 'oracle decimals');
    assertEq(SPOKE.MAX_USER_RESERVES_LIMIT(), 65535, 'max user reserves');
    assertEq(
      SPOKE.getLiquidationLogic(),
      AaveV4TempoExternalLibraries.LIQUIDATION_LOGIC,
      'liquidation logic'
    );
    assertEq(
      IAssetInterestRateStrategy(address(AaveV4TempoIRStrategies.CORE_OUSD_IR_STRATEGY)).HUB(),
      address(HUB),
      'interest rate strategy hub'
    );
  }

  function test_positionManagersRegisteredOnMainSpoke() public view {
    address[4] memory managers = [
      address(AaveV4TempoPositionManagers.GIVER_POSITION_MANAGER),
      address(AaveV4TempoPositionManagers.TAKER_POSITION_MANAGER),
      address(AaveV4TempoPositionManagers.CONFIG_POSITION_MANAGER),
      address(AaveV4TempoPositionManagers.SIGNATURE_GATEWAY)
    ];
    for (uint256 i; i < managers.length; ++i) {
      assertTrue(SPOKE.isPositionManagerActive(managers[i]), 'position manager not active');
      assertTrue(
        IPositionManagerBase(managers[i]).isSpokeRegistered(address(SPOKE)),
        'spoke not registered'
      );
    }
  }

  function test_tokenizationSpoke() public view {
    assertEq(TOKENIZATION_SPOKE.name(), 'Wrapped Aave Core OUSD', 'name');
    assertEq(TOKENIZATION_SPOKE.symbol(), 'waCoreOUSD', 'symbol');
    assertEq(TOKENIZATION_SPOKE.decimals(), 6, 'decimals');
    assertEq(TOKENIZATION_SPOKE.asset(), OUSD, 'asset');
    assertEq(TOKENIZATION_SPOKE.hub(), address(HUB), 'hub');
    assertEq(TOKENIZATION_SPOKE.assetId(), OUSD_ID, 'asset id');
    assertEq(TOKENIZATION_SPOKE.MAX_ALLOWED_SPOKE_CAP(), MAX_SPOKE_CAP, 'max spoke cap');
    assertFalse(HUB.isSpokeListed(CBBTC_ID, address(TOKENIZATION_SPOKE)), 'listed for cbBTC');
  }

  function _assertAclRoles(address account, bool defaultAdmin, bool riskAdmin) internal view {
    assertEq(
      ACL_MANAGER.hasRole(ACL_MANAGER.DEFAULT_ADMIN_ROLE(), account),
      defaultAdmin,
      string.concat('ACL default admin ', vm.toString(account))
    );
    assertEq(
      ACL_MANAGER.isRiskAdmin(account),
      riskAdmin,
      string.concat('ACL risk admin ', vm.toString(account))
    );
    assertFalse(ACL_MANAGER.isPoolAdmin(account), 'ACL pool admin');
    assertFalse(ACL_MANAGER.isEmergencyAdmin(account), 'ACL emergency admin');
    assertFalse(ACL_MANAGER.isAssetListingAdmin(account), 'ACL asset listing admin');
  }

  function _assertHubAsset(
    uint256 assetId,
    address underlying,
    uint8 decimals,
    IBasicInterestRateStrategy irStrategy,
    uint256 liquidityFee,
    uint256 optimalUsageRatio,
    uint256 baseDrawnRate,
    uint256 rateGrowthBeforeOptimal,
    uint256 rateGrowthAfterOptimal
  ) internal view {
    (address listedUnderlying, uint8 listedDecimals) = HUB.getAssetUnderlyingAndDecimals(assetId);
    assertEq(listedUnderlying, underlying, 'underlying');
    assertEq(listedDecimals, decimals, 'decimals');

    IHub.AssetConfig memory config = HUB.getAssetConfig(assetId);
    assertEq(config.feeReceiver, TREASURY_SPOKE, 'fee receiver');
    assertEq(config.liquidityFee, liquidityFee, 'liquidity fee');
    assertEq(config.irStrategy, address(irStrategy), 'interest rate strategy');
    assertEq(config.reinvestmentController, address(0), 'reinvestment controller');

    IAssetInterestRateStrategy.InterestRateData memory rate = IAssetInterestRateStrategy(
      config.irStrategy
    ).getInterestRateData(assetId);
    assertEq(rate.optimalUsageRatio, optimalUsageRatio, 'optimal usage ratio');
    assertEq(rate.baseDrawnRate, baseDrawnRate, 'base drawn rate');
    assertEq(rate.rateGrowthBeforeOptimal, rateGrowthBeforeOptimal, 'rate growth before optimal');
    assertEq(rate.rateGrowthAfterOptimal, rateGrowthAfterOptimal, 'rate growth after optimal');
  }

  function _assertSpokeCaps(
    uint256 assetId,
    address spoke,
    uint256 addCap,
    uint256 drawCap,
    uint256 riskPremiumThreshold,
    bool halted
  ) internal view {
    assertTrue(HUB.isSpokeListed(assetId, spoke), 'spoke not listed');
    IHub.SpokeConfig memory config = HUB.getSpokeConfig(assetId, spoke);
    assertTrue(config.active, 'active');
    assertEq(config.halted, halted, 'halted');
    assertEq(config.addCap, addCap, 'add cap');
    assertEq(config.drawCap, drawCap, 'draw cap');
    assertEq(config.riskPremiumThreshold, riskPremiumThreshold, 'risk premium threshold');
  }

  /// @dev Every reserve has no collateral risk, lets liquidators receive shares, and is neither
  /// paused nor frozen.
  function _assertReserve(
    uint256 reserveId,
    address underlying,
    uint256 collateralFactor,
    uint256 maxLiquidationBonus,
    uint256 liquidationFee,
    bool borrowable
  ) internal view {
    assertEq(SPOKE.getReserveId(address(HUB), reserveId), reserveId, 'reserve id');
    ISpoke.Reserve memory reserve = SPOKE.getReserve(reserveId);
    assertEq(reserve.underlying, underlying, 'underlying');
    assertEq(address(reserve.hub), address(HUB), 'hub');
    assertEq(reserve.assetId, reserveId, 'asset id');
    assertEq(reserve.decimals, 6, 'decimals');
    assertEq(reserve.dynamicConfigKey, 0, 'dynamic config key');

    ISpoke.ReserveConfig memory config = SPOKE.getReserveConfig(reserveId);
    assertEq(config.collateralRisk, 0, 'collateral risk');
    assertFalse(config.paused, 'paused');
    assertFalse(config.frozen, 'frozen');
    assertEq(config.borrowable, borrowable, 'borrowable');
    assertTrue(config.receiveSharesEnabled, 'receive shares');

    ISpoke.DynamicReserveConfig memory dynamicConfig = SPOKE.getDynamicReserveConfig(reserveId, 0);
    assertEq(dynamicConfig.collateralFactor, collateralFactor, 'collateral factor');
    assertEq(dynamicConfig.maxLiquidationBonus, maxLiquidationBonus, 'max liquidation bonus');
    assertEq(dynamicConfig.liquidationFee, liquidationFee, 'liquidation fee');
  }
}
