// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IOwnable} from 'aave-address-book/common/IOwnable.sol';
import {IHub, ISpoke, IBasicInterestRateStrategy} from 'aave-address-book/AaveV4.sol';
import {AggregatorInterface} from 'aave-v3-origin/contracts/dependencies/chainlink/AggregatorInterface.sol';
import {IAccessManaged} from 'aave-v4/dependencies/openzeppelin/IAccessManaged.sol';
import {IAssetInterestRateStrategy} from 'aave-v4/hub/interfaces/IAssetInterestRateStrategy.sol';
import {IPositionManagerBase} from 'aave-v4/position-manager/interfaces/IPositionManagerBase.sol';
import {Roles} from 'aave-v4/deployments/utils/libraries/Roles.sol';
import {IRiskStewardV4} from 'src/interfaces/IRiskStewardV4.sol';
import {IOwnable2Step} from 'src/interfaces/IOwnable2Step.sol';
import {ISafe} from 'src/interfaces/ISafe.sol';

import {AaveV4TempoSpokePriceFeeds, AaveV4TempoIRStrategies, AaveV4TempoPositionManagers, AaveV4TempoExternalLibraries, AaveV4TempoAssets} from 'aave-address-book/AaveV4Tempo.sol';
import {MiscTempo} from 'aave-address-book/MiscTempo.sol';
import {AaveV4TempoActivationTestBase} from './AaveV4TempoActivationTestBase.sol';

/**
 * @dev The expected values of the Tempo market, against AaveV4TempoActivation.md: roles, owners,
 *      the risk steward config and every parameter of the Core Hub, the Main Spoke and the OUSD
 *      TokenizationSpoke. The payload changes none of them but the steward's roles and the halted
 *      flags, which are arguments here, so the state before it and the state after it are checked
 *      against one definition.
 */
abstract contract AaveV4TempoExpectedState is AaveV4TempoActivationTestBase {
  uint40 internal constant MAX_SPOKE_CAP = type(uint40).max;

  address internal constant TREASURY_SPOKE_PROXY_ADMIN = 0x4cF54875c781eCb1A68E069C88Bc158118020b0f;
  address internal constant HUB_PROXY_ADMIN = 0xb124dF8c7c10664294D453574EB890ac5A567EA9;
  address internal constant SPOKE_PROXY_ADMIN = 0x6Fd95b697d44E31979d1fB4f9f8F4C5729556297;
  address internal constant TOKENIZATION_SPOKE_PROXY_ADMIN =
    0x25606E6792fEb4f7b6C57e0f6748FbD88454bd14;

  address internal constant TREASURY_SPOKE_IMPLEMENTATION =
    0xb47C6cdc55C467FA8559Bb8e33cE8183922bDAd1;
  address internal constant HUB_IMPLEMENTATION = 0xA16af31Fc66e7Ef1E9a9FA907153793315cf766d;
  address internal constant SPOKE_IMPLEMENTATION = 0x3647E3E7d1c4FDB93a0605D19AaF2496d3445409;
  address internal constant TOKENIZATION_SPOKE_IMPLEMENTATION =
    0x99156B15b36e87E4516672880C9694CD9a9A0C4b;

  address internal constant RISK_COUNCIL_SIGNER_1 = 0x2B99790c35a401be873FA7Eb514D9220736BB1cA;
  address internal constant RISK_COUNCIL_SIGNER_2 = 0xb291232F480F41c75802C4a60F1D2AC03404Afef;

  /// @dev `stewardGranted` is whether the payload has given the steward roles 200 and 400.
  function _assertAccessManagerRoleMembers(bool stewardGranted) internal view {
    uint64[10] memory namedRoles = [
      Roles.ACCESS_MANAGER_ADMIN_ROLE,
      Roles.HUB_DOMAIN_ADMIN_ROLE,
      Roles.HUB_CONFIGURATOR_ROLE,
      Roles.HUB_FEE_MINTER_ROLE,
      Roles.HUB_DEFICIT_ELIMINATOR_ROLE,
      Roles.HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE,
      Roles.SPOKE_DOMAIN_ADMIN_ROLE,
      Roles.SPOKE_CONFIGURATOR_ROLE,
      Roles.SPOKE_USER_POSITION_UPDATER_ROLE,
      Roles.SPOKE_CONFIGURATOR_DOMAIN_ADMIN_ROLE
    ];
    assertEq(abi.encode(namedRoles), abi.encode(_allRoles()), 'role ids');

    address steward = address(RISK_STEWARD);
    address[] memory hubConfiguratorDomainAdmins = stewardGranted
      ? _list(EXECUTOR, steward)
      : _list(EXECUTOR);
    address[] memory spokeConfiguratorDomainAdmins = stewardGranted
      ? _list(EXECUTOR, SECURITY_COUNCIL, steward)
      : _list(EXECUTOR, SECURITY_COUNCIL);
    // prettier-ignore
    {
      _assertRoleMembers(Roles.ACCESS_MANAGER_ADMIN_ROLE,                  _list(SECURITY_COUNCIL, EXECUTOR));
      _assertRoleMembers(Roles.HUB_DOMAIN_ADMIN_ROLE,                      _list());
      _assertRoleMembers(Roles.HUB_CONFIGURATOR_ROLE,                      _list(address(HUB_CONFIGURATOR), SECURITY_COUNCIL));
      _assertRoleMembers(Roles.HUB_FEE_MINTER_ROLE,                        _list(SECURITY_COUNCIL));
      _assertRoleMembers(Roles.HUB_DEFICIT_ELIMINATOR_ROLE,                _list(SECURITY_COUNCIL));
      _assertRoleMembers(Roles.HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE,         hubConfiguratorDomainAdmins);
      _assertRoleMembers(Roles.SPOKE_DOMAIN_ADMIN_ROLE,                    _list());
      _assertRoleMembers(Roles.SPOKE_CONFIGURATOR_ROLE,                    _list(address(SPOKE_CONFIGURATOR), SECURITY_COUNCIL));
      _assertRoleMembers(Roles.SPOKE_USER_POSITION_UPDATER_ROLE,           _list(SECURITY_COUNCIL));
      _assertRoleMembers(Roles.SPOKE_CONFIGURATOR_DOMAIN_ADMIN_ROLE,       spokeConfiguratorDomainAdmins);
    }
  }

  function _assertAccessManagerIsAuthorityOfCoreContracts() internal view {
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

  /// @dev In the order of `_proxies()`.
  function _assertProxyAdminsOwnedBySecurityCouncil() internal view {
    address[4] memory expected = [
      TREASURY_SPOKE_PROXY_ADMIN,
      HUB_PROXY_ADMIN,
      SPOKE_PROXY_ADMIN,
      TOKENIZATION_SPOKE_PROXY_ADMIN
    ];
    address[4] memory admins = _proxyAdmins();
    for (uint256 i; i < admins.length; ++i) {
      assertEq(admins[i], expected[i], 'proxy admin');
      assertEq(IOwnable(admins[i]).owner(), SECURITY_COUNCIL, 'proxy admin owner');
    }
  }

  /// @dev In the order of `_proxies()`.
  function _assertProxyImplementations() internal view {
    address[4] memory expected = [
      TREASURY_SPOKE_IMPLEMENTATION,
      HUB_IMPLEMENTATION,
      SPOKE_IMPLEMENTATION,
      TOKENIZATION_SPOKE_IMPLEMENTATION
    ];
    address[4] memory proxies = _proxies();
    for (uint256 i; i < proxies.length; ++i) {
      assertEq(
        address(uint160(uint256(vm.load(proxies[i], ERC1967_IMPLEMENTATION_SLOT)))),
        expected[i],
        'implementation'
      );
    }
  }

  function _assertTwoStepOwnablesAndExecutorOwnedBySecurityCouncil() internal view {
    address[5] memory ownables = _twoStepOwnables();
    for (uint256 i; i < ownables.length; ++i) {
      assertEq(IOwnable2Step(ownables[i]).owner(), SECURITY_COUNCIL, 'owner');
      assertEq(IOwnable2Step(ownables[i]).pendingOwner(), address(0), 'pending owner');
    }
    assertEq(IOwnable(EXECUTOR).owner(), SECURITY_COUNCIL, 'executor owner');
  }

  /// @dev `stewardIsRiskAdmin` is whether the payload has made the steward a risk admin.
  function _assertAclManagerRoles(bool stewardIsRiskAdmin) internal view {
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
      _assertAclRoles({account: steward,          defaultAdmin: false, riskAdmin: stewardIsRiskAdmin});
      _assertAclRoles({account: DEPLOYER,         defaultAdmin: false, riskAdmin: false});
      _assertAclRoles({account: RISK_COUNCIL,     defaultAdmin: false, riskAdmin: false});
    }
    assertEq(
      ACL_MANAGER.getRoleAdmin(ACL_MANAGER.RISK_ADMIN_ROLE()),
      ACL_MANAGER.DEFAULT_ADMIN_ROLE()
    );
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
    assertFalse(ACL_MANAGER.isBridge(account), 'ACL bridge');
    assertFalse(ACL_MANAGER.isFlashBorrower(account), 'ACL flash borrower');
  }

  /// @dev The steward's `defaultConfig`, as on Arc, with Tempo's configurators.
  function _assertRiskStewardCouncilAndConfig() internal view {
    assertEq(RISK_STEWARD.RISK_COUNCIL(), RISK_COUNCIL, 'risk council');

    IRiskStewardV4.Config memory config = RISK_STEWARD.getConfig();
    assertEq(address(config.hub.configurator), address(HUB_CONFIGURATOR), 'hub configurator');
    assertEq(address(config.spoke.configurator), address(SPOKE_CONFIGURATOR), 'spoke configurator');
    // prettier-ignore
    {
      _assertRiskParam({param: config.hub.rate.optimalUsageRatio,                  minDelay: 36 hours, maxPercentChange: 3_00,     isChangeRelative: false, label: 'optimal usage ratio'});
      _assertRiskParam({param: config.hub.rate.baseDrawnRate,                      minDelay: 36 hours, maxPercentChange: 3_00,     isChangeRelative: false, label: 'base drawn rate'});
      _assertRiskParam({param: config.hub.rate.rateGrowthBeforeOptimal,            minDelay: 36 hours, maxPercentChange: 3_00,     isChangeRelative: false, label: 'rate growth before optimal'});
      _assertRiskParam({param: config.hub.rate.rateGrowthAfterOptimal,             minDelay: 36 hours, maxPercentChange: 20_00,    isChangeRelative: false, label: 'rate growth after optimal'});
      _assertRiskParam({param: config.hub.cap.addCap,                              minDelay: 36 hours, maxPercentChange: 100_00,   isChangeRelative: true,  label: 'add cap'});
      _assertRiskParam({param: config.hub.cap.drawCap,                             minDelay: 36 hours, maxPercentChange: 100_00,   isChangeRelative: true,  label: 'draw cap'});
      _assertRiskParam({param: config.spoke.collateralRisk,                        minDelay: 36 hours, maxPercentChange: 300_00,   isChangeRelative: false, label: 'collateral risk'});
      _assertRiskParam({param: config.spoke.dynamicUpdate.collateralFactor,        minDelay: 72 hours, maxPercentChange: 50,       isChangeRelative: false, label: 'collateral factor update'});
      _assertRiskParam({param: config.spoke.dynamicUpdate.maxLiquidationBonus,     minDelay: 72 hours, maxPercentChange: 50,       isChangeRelative: false, label: 'max liquidation bonus update'});
      _assertRiskParam({param: config.spoke.dynamicAdd.collateralFactor,           minDelay: 72 hours, maxPercentChange: 5_00,     isChangeRelative: false, label: 'collateral factor addition'});
      _assertRiskParam({param: config.spoke.dynamicAdd.maxLiquidationBonus,        minDelay: 72 hours, maxPercentChange: 50,       isChangeRelative: false, label: 'max liquidation bonus addition'});
      _assertRiskParam({param: config.spoke.liquidation.targetHealthFactor,        minDelay: 72 hours, maxPercentChange: 5_00,     isChangeRelative: true,  label: 'target health factor'});
      _assertRiskParam({param: config.spoke.liquidation.healthFactorForMaxBonus,   minDelay: 72 hours, maxPercentChange: 5_00,     isChangeRelative: true,  label: 'health factor for max bonus'});
      _assertRiskParam({param: config.spoke.liquidation.liquidationBonusFactor,    minDelay: 72 hours, maxPercentChange: 5_00,     isChangeRelative: false, label: 'liquidation bonus factor'});
      _assertRiskParam({param: config.oracle.priceCapLst,                          minDelay: 72 hours, maxPercentChange: 5_00,     isChangeRelative: true,  label: 'LST price cap'});
      _assertRiskParam({param: config.oracle.priceCapStable,                       minDelay: 72 hours, maxPercentChange: 50,       isChangeRelative: true,  label: 'stable price cap'});
      _assertRiskParam({param: config.oracle.discountRatePendle,                   minDelay: 48 hours, maxPercentChange: 0.025e18, isChangeRelative: false, label: 'Pendle discount rate'});
    }
  }

  function _assertRiskParam(
    IRiskStewardV4.RiskParamConfig memory param,
    uint256 minDelay,
    uint256 maxPercentChange,
    bool isChangeRelative,
    string memory label
  ) internal pure {
    assertEq(param.minDelay, minDelay, string.concat(label, ': min delay'));
    assertEq(
      param.maxPercentChange,
      maxPercentChange,
      string.concat(label, ': max percent change')
    );
    assertEq(
      param.isChangeRelative,
      isChangeRelative,
      string.concat(label, ': is change relative')
    );
  }

  function _assertSafes() internal view {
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

  function _assertHubAssets() internal view {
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

  /// @dev `otherPairsHalted` is the flag of the four pairs the payload unhalts. The pair of the
  /// OUSD TokenizationSpoke is halted before and after it.
  function _assertSpokeCapsAndRiskPremiumThresholds(bool otherPairsHalted) internal view {
    assertEq(HUB.getSpokeCount(CBBTC_ID), 2, 'cbBTC spoke count');
    assertEq(HUB.getSpokeCount(OUSD_ID), 3, 'OUSD spoke count');

    // prettier-ignore
    {
      _assertSpokeCaps({assetId: CBBTC_ID, spoke: TREASURY_SPOKE,              addCap: MAX_SPOKE_CAP, drawCap: 0,          riskPremiumThreshold: 0,       halted: otherPairsHalted});
      _assertSpokeCaps({assetId: CBBTC_ID, spoke: address(SPOKE),              addCap: 250,           drawCap: 0,          riskPremiumThreshold: 0,       halted: otherPairsHalted});
      _assertSpokeCaps({assetId: OUSD_ID,  spoke: TREASURY_SPOKE,              addCap: MAX_SPOKE_CAP, drawCap: 0,          riskPremiumThreshold: 0,       halted: otherPairsHalted});
      _assertSpokeCaps({assetId: OUSD_ID,  spoke: address(SPOKE),              addCap: 25_000_000,    drawCap: 22_500_000, riskPremiumThreshold: 1100_00, halted: otherPairsHalted});
      _assertSpokeCaps({assetId: OUSD_ID,  spoke: address(TOKENIZATION_SPOKE), addCap: 2_500_000,     drawCap: 0,          riskPremiumThreshold: 0,       halted: true});
    }
  }

  function _assertReserves() internal view {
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

  function _assertLiquidationConfig() internal view {
    ISpoke.LiquidationConfig memory config = SPOKE.getLiquidationConfig();
    assertEq(config.targetHealthFactor, 1.24e18, 'target health factor');
    assertEq(config.healthFactorForMaxBonus, 0.9e18, 'health factor for max bonus');
    assertEq(config.liquidationBonusFactor, 90_00, 'liquidation bonus factor');
  }

  function _assertPriceSources() internal view {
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

  function _assertSpokeAndOracleWiring() internal view {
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

  function _assertPositionManagersRegisteredOnMainSpoke() internal view {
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

  function _assertTokenizationSpoke() internal view {
    assertEq(TOKENIZATION_SPOKE.name(), 'Wrapped Aave Core OUSD', 'name');
    assertEq(TOKENIZATION_SPOKE.symbol(), 'waCoreOUSD', 'symbol');
    assertEq(TOKENIZATION_SPOKE.decimals(), 6, 'decimals');
    assertEq(TOKENIZATION_SPOKE.asset(), OUSD, 'asset');
    assertEq(TOKENIZATION_SPOKE.hub(), address(HUB), 'hub');
    assertEq(TOKENIZATION_SPOKE.assetId(), OUSD_ID, 'asset id');
    assertEq(TOKENIZATION_SPOKE.MAX_ALLOWED_SPOKE_CAP(), MAX_SPOKE_CAP, 'max spoke cap');
    assertFalse(HUB.isSpokeListed(CBBTC_ID, address(TOKENIZATION_SPOKE)), 'listed for cbBTC');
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
