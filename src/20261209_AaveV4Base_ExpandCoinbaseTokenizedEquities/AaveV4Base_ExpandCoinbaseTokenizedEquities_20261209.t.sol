// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {AaveV4BaseHubs, AaveV4Base, AaveV4BaseIRStrategies, AaveV4BaseSpokes, AaveV4BaseAssets} from 'aave-address-book/AaveV4Base.sol';
import {IAaveV4ConfigEngine as IConfigEngine} from 'aave-address-book/AaveV4.sol';
import {GovernanceV3Base} from 'aave-address-book/GovernanceV3Base.sol';
import {Roles} from 'aave-v4/deployments/utils/libraries/Roles.sol';
import {IHub} from 'aave-v4/hub/interfaces/IHub.sol';
import {ISpoke} from 'aave-v4/spoke/interfaces/ISpoke.sol';
import {IAaveOracle} from 'aave-v4/spoke/interfaces/IAaveOracle.sol';
import {IAssetInterestRateStrategy} from 'aave-v4/hub/interfaces/IAssetInterestRateStrategy.sol';
import {V4EngineDefaults} from 'aave-helpers/src/v4-config-engine/V4EngineDefaults.sol';
import {Types} from 'aave-helpers/src/dependencies/v4/Types.sol';
import {ExtendedAggregatorV2V3Interface} from 'aave-helpers/src/interfaces/ExtendedAggregatorV2V3Interface.sol';
import {IERC20Metadata} from 'openzeppelin-contracts/contracts/token/ERC20/extensions/IERC20Metadata.sol';

import 'forge-std/Test.sol';
import {ProtocolV4TestBaseBase} from 'aave-helpers/src/v4-protocol-test/ProtocolV4TestBaseBase.sol';
import {AaveV4Base_ExpandCoinbaseTokenizedEquities_20261209} from './AaveV4Base_ExpandCoinbaseTokenizedEquities_20261209.sol';

/**
 * @dev Test for AaveV4Base_ExpandCoinbaseTokenizedEquities_20261209
 * Uses the native Base EVM on Cobalt. Payload execution stays isolated for gas checks.
 * E2E isolation is disabled to avoid L1 data fees for unfunded pranked callers.
 * forge-config: default.networks.network = "base"
 * forge-config: default.hardfork = "base:cobalt"
 * forge-config: default.isolate = false
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261209_AaveV4Base_ExpandCoinbaseTokenizedEquities/AaveV4Base_ExpandCoinbaseTokenizedEquities_20261209.t.sol -vv
 */
contract AaveV4Base_ExpandCoinbaseTokenizedEquities_20261209_Test is ProtocolV4TestBaseBase {
  struct Listing {
    string symbol;
    string name;
    address underlying;
    address priceFeed;
    string priceFeedDescription;
    uint16 collateralFactor;
    uint40 addCap;
  }

  uint256 internal constant FORK_BLOCK = 68130315;

  /// @dev assets on the Equities Hub and reserves on the Mag-7 Spoke before execution
  uint256 internal constant EXISTING_COUNT = 9;
  uint256 internal constant NEW_COUNT = 7;
  uint8 internal constant TOKEN_DECIMALS = 8;
  uint8 internal constant PRICE_FEED_DECIMALS = 8;
  /// @dev longest feed pause: the weekend closure followed by a market holiday
  uint256 internal constant PRICE_FEED_MAX_AGE = 4 days;

  /// @dev hub interest rate data of a collateral-only asset
  uint16 internal constant NON_BORROWABLE_OPTIMAL_USAGE_RATIO = 99_00;

  /// @dev live USDC curve on the Equities Hub, not changed by the payload
  uint16 internal constant USDC_OPTIMAL_USAGE_RATIO = 90_00;
  uint32 internal constant USDC_BASE_DRAWN_RATE = 0;
  uint32 internal constant USDC_RATE_GROWTH_BEFORE_OPTIMAL = 4_00;
  uint32 internal constant USDC_RATE_GROWTH_AFTER_OPTIMAL = 20_00;

  // Tokens, from the governance proposal
  address internal constant NFLXC = 0xb20000000000000000000058B8c947e44011dFE6;
  address internal constant ORCLC = 0xb200000000000000000000347AFbA223D7B6b63C;
  address internal constant PLTRC = 0xb2000000000000000000007d16372840dF4dAbbe;
  address internal constant AMDC = 0xB2000000000000000000000d8Ce462E99ee7A47B;
  address internal constant NOWC = 0xB20000000000000000000082Cd2C7801305808Df;
  address internal constant MSTRC = 0xb2000000000000000000004884b426556b92883d;
  address internal constant ANTC = 0xb20000000000000000000016e38FD364d271Ba28;

  // Chainlink price feeds
  address internal constant NFLXC_PRICE_FEED = 0x47B87f45bD4b579c39384BfDEc9B22aF43946E23;
  address internal constant ORCLC_PRICE_FEED = 0xA38eE6B67F266FdAcAcf7555226C792c75104687;
  address internal constant PLTRC_PRICE_FEED = 0xe4A7ae370fbaed5B05F9bA1af56D2B5E10c8A0a5;
  address internal constant AMDC_PRICE_FEED = 0xCF5fc199F6Fd382c06268Eb68205C134E533baF1;
  address internal constant NOWC_PRICE_FEED = 0x5DC18AD2c67B136f56B17352fFEC2B7685691269;
  address internal constant MSTRC_PRICE_FEED = 0xB3cE282CD188b35DA0E38D8Bc7d58e33173D202a;
  address internal constant ANTC_PRICE_FEED = 0xeEDc7412E991a3F2BD693eb2aC7fB0F27d4660dA;

  uint16 internal constant NFLXC_COLLATERAL_FACTOR = 60_00;
  uint16 internal constant ORCLC_COLLATERAL_FACTOR = 58_00;
  uint16 internal constant PLTRC_COLLATERAL_FACTOR = 58_00;
  uint16 internal constant AMDC_COLLATERAL_FACTOR = 49_00;
  uint16 internal constant NOWC_COLLATERAL_FACTOR = 50_00;
  uint16 internal constant MSTRC_COLLATERAL_FACTOR = 40_00;
  uint16 internal constant ANTC_COLLATERAL_FACTOR = 45_00;

  /// @dev maximum liquidation bonus of NFLXc, ORCLc, PLTRc, AMDc and NOWc
  uint32 internal constant MAX_LIQUIDATION_BONUS = 105_50;
  uint32 internal constant MSTRC_MAX_LIQUIDATION_BONUS = 108_00;
  uint32 internal constant ANTC_MAX_LIQUIDATION_BONUS = 106_50;

  uint16 internal constant LIQUIDATION_FEE = 10_00;

  /// @dev collateral risk of MSTRc and ANTc, the other five reserves carry none
  uint24 internal constant MSTRC_COLLATERAL_RISK = 10_00;
  uint24 internal constant ANTC_COLLATERAL_RISK = 10_00;

  /// @dev add caps on the Mag-7 Spoke, in whole tokens
  uint40 internal constant NFLXC_ADD_CAP = 79_038;
  uint40 internal constant ORCLC_ADD_CAP = 42_378;
  uint40 internal constant PLTRC_ADD_CAP = 29_617;
  uint40 internal constant AMDC_ADD_CAP = 9_704;
  uint40 internal constant NOWC_ADD_CAP = 50_195;
  uint40 internal constant MSTRC_ADD_CAP = 20_649;
  uint40 internal constant ANTC_ADD_CAP = 10_291;

  /// @dev collateral supplied and USDC borrowed in the user flow tests
  uint256 internal constant SUPPLY_AMOUNT = 10e8;
  uint256 internal constant BORROW_AMOUNT = 100e6;
  /// @dev borrow margins around the collateral factor, in bps of the collateral value
  uint256 internal constant BORROW_MARGIN_UNDER_CF = 10;
  uint256 internal constant BORROW_MARGIN_OVER_CF = 1_00;

  IHub internal constant HUB = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
  ISpoke internal constant SPOKE = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
  AaveV4Base_ExpandCoinbaseTokenizedEquities_20261209 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('base'), FORK_BLOCK);
    proposal = new AaveV4Base_ExpandCoinbaseTokenizedEquities_20261209();
  }

  /**
   * @dev executes the payload with config snapshots and diff; e2e runs separately
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest({
      reportName: 'AaveV4Base_ExpandCoinbaseTokenizedEquities_20261209',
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

  /// @dev none of the seven tokens is listed, each token and price feed is the expected one, and the
  /// executor still holds the hub and spoke configurator roles the payload relies on, with no
  /// execution delay
  function test_preState() public view {
    assertEq(block.chainid, 8453, 'not Base');
    (bool isMember, uint32 executionDelay) = AaveV4Base.ACCESS_MANAGER.hasRole(
      Roles.HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE,
      GovernanceV3Base.EXECUTOR_LVL_1
    );
    assertTrue(isMember, 'executor lacks hub configurator role');
    assertEq(executionDelay, 0, 'hub configurator role has an execution delay');
    (isMember, executionDelay) = AaveV4Base.ACCESS_MANAGER.hasRole(
      Roles.SPOKE_CONFIGURATOR_DOMAIN_ADMIN_ROLE,
      GovernanceV3Base.EXECUTOR_LVL_1
    );
    assertTrue(isMember, 'executor lacks spoke configurator role');
    assertEq(executionDelay, 0, 'spoke configurator role has an execution delay');
    assertEq(HUB.getAssetCount(), EXISTING_COUNT, 'hub asset count');
    assertEq(SPOKE.getReserveCount(), EXISTING_COUNT, 'spoke reserve count');
    assertEq(
      address(SPOKE.ORACLE()),
      address(AaveV4BaseSpokes.MAG7_SPOKE_ORACLE),
      'spoke oracle mismatch'
    );
    Listing[] memory listings = _listings();
    IConfigEngine.ReserveListing[] memory payloadListings = proposal.spokeReserveListings();
    assertEq(listings.length, NEW_COUNT, 'listing count');
    assertEq(payloadListings.length, NEW_COUNT, 'payload listing count');
    for (uint256 i; i < listings.length; ++i) {
      Listing memory l = listings[i];
      assertFalse(HUB.isUnderlyingListed(l.underlying), 'asset already listed');
      assertEq(payloadListings[i].underlying, l.underlying, 'payload token mismatch');
      assertEq(payloadListings[i].priceSource, l.priceFeed, 'payload price feed mismatch');
      assertEq(IERC20Metadata(l.underlying).name(), l.name, 'name mismatch');
      assertTrue(_isB20(l.underlying), 'not a B20 token');
      assertEq(IERC20Metadata(l.underlying).symbol(), l.symbol, 'symbol mismatch');
      assertEq(IERC20Metadata(l.underlying).decimals(), TOKEN_DECIMALS, 'token decimals');
      ExtendedAggregatorV2V3Interface feed = ExtendedAggregatorV2V3Interface(l.priceFeed);
      assertEq(feed.description(), l.priceFeedDescription, 'price feed description');
      assertEq(feed.decimals(), PRICE_FEED_DECIMALS, 'price feed decimals');
      (uint80 roundId, int256 answer, , uint256 updatedAt, uint80 answeredInRound) = feed
        .latestRoundData();
      assertGt(answer, 0, 'price feed answer');
      assertGt(updatedAt, 0, 'price feed never updated');
      assertLe(updatedAt, block.timestamp, 'price feed updated in the future');
      assertLe(block.timestamp - updatedAt, PRICE_FEED_MAX_AGE, 'price feed stale');
      assertGe(answeredInRound, roundId, 'price feed stale round');
    }
  }

  /// @dev the seven assets and reserves are appended in order, each on the Mag-7 Spoke only besides
  /// the Treasury Spoke that receives the hub fees
  function test_postStateCountsAndIds() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    assertEq(HUB.getAssetCount(), EXISTING_COUNT + NEW_COUNT, 'hub asset count');
    assertEq(SPOKE.getReserveCount(), EXISTING_COUNT + NEW_COUNT, 'spoke reserve count');
    Listing[] memory listings = _listings();
    for (uint256 i; i < listings.length; ++i) {
      uint256 assetId = HUB.getAssetId(listings[i].underlying);
      assertEq(assetId, EXISTING_COUNT + i, 'asset id');
      assertEq(SPOKE.getReserveId(address(HUB), assetId), EXISTING_COUNT + i, 'reserve id');
      assertEq(HUB.getSpokeCount(assetId), 2, 'spoke count of asset');
      assertTrue(
        HUB.isSpokeListed(assetId, address(AaveV4Base.TREASURY_SPOKE)),
        'treasury spoke not listed'
      );
      IHub.SpokeConfig memory treasury = HUB.getSpokeConfig(
        assetId,
        address(AaveV4Base.TREASURY_SPOKE)
      );
      assertEq(uint256(treasury.addCap), uint256(type(uint40).max), 'treasury spoke add cap');
      assertEq(uint256(treasury.drawCap), 0, 'treasury spoke draw cap');
      assertEq(uint256(treasury.riskPremiumThreshold), 0, 'treasury spoke risk premium threshold');
      assertTrue(treasury.active, 'treasury spoke not active');
      assertFalse(treasury.halted, 'treasury spoke halted');
      assertEq(HUB.getAssetDrawnRate(assetId), 0, 'drawn rate');
      assertEq(
        _findTokenizationSpoke(AaveV4BaseHubs.EQUITIES_HUB, listings[i].underlying),
        address(0),
        'unexpected tokenization spoke'
      );
    }
  }

  /// @dev each reserve is priced by its feed at the feed's latest answer
  function test_reservePrices_MAG7_SPOKE() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IAaveOracle oracle = IAaveOracle(SPOKE.ORACLE());
    Listing[] memory listings = _listings();
    for (uint256 i; i < listings.length; ++i) {
      uint256 reserveId = _reserveId(listings[i].underlying);
      (, int256 answer, , , ) = ExtendedAggregatorV2V3Interface(listings[i].priceFeed)
        .latestRoundData();
      assertGt(answer, 0, 'price feed answer');
      assertEq(oracle.getReservePrice(reserveId), uint256(answer), 'reserve price mismatch');
    }
  }

  /// @dev the nine live assets and reserves, the spoke registrations and the liquidation config keep
  /// their values
  function test_existingMarketConfigUnchanged() public {
    bytes32[] memory reserveHashes = new bytes32[](EXISTING_COUNT);
    bytes32[] memory assetHashes = new bytes32[](EXISTING_COUNT);
    for (uint256 i; i < EXISTING_COUNT; ++i) {
      reserveHashes[i] = _reserveHash(i);
      assetHashes[i] = _assetHash(i);
    }
    bytes32 liquidationHash = keccak256(abi.encode(SPOKE.getLiquidationConfig()));

    GovV3Helpers.executePayload(vm, address(proposal));

    for (uint256 i; i < EXISTING_COUNT; ++i) {
      assertEq(_reserveHash(i), reserveHashes[i], 'existing reserve changed');
      assertEq(_assetHash(i), assetHashes[i], 'existing asset changed');
    }
    assertEq(
      keccak256(abi.encode(SPOKE.getLiquidationConfig())),
      liquidationHash,
      'liquidation config changed'
    );

    uint256 usdcAssetId = HUB.getAssetId(AaveV4BaseAssets.USDC_UNDERLYING);
    IAssetInterestRateStrategy.InterestRateData memory usdcCurve = IAssetInterestRateStrategy(
      HUB.getAssetConfig(usdcAssetId).irStrategy
    ).getInterestRateData(usdcAssetId);
    assertEq(
      uint256(usdcCurve.optimalUsageRatio),
      uint256(USDC_OPTIMAL_USAGE_RATIO),
      'USDC optimal usage ratio'
    );
    assertEq(
      uint256(usdcCurve.baseDrawnRate),
      uint256(USDC_BASE_DRAWN_RATE),
      'USDC base drawn rate'
    );
    assertEq(
      uint256(usdcCurve.rateGrowthBeforeOptimal),
      uint256(USDC_RATE_GROWTH_BEFORE_OPTIMAL),
      'USDC rate growth before optimal'
    );
    assertEq(
      uint256(usdcCurve.rateGrowthAfterOptimal),
      uint256(USDC_RATE_GROWTH_AFTER_OPTIMAL),
      'USDC rate growth after optimal'
    );
  }

  /// @dev supply, enable as collateral, borrow USDC, repay and withdraw on each new reserve; the
  /// reserve itself cannot be borrowed
  function test_supplyBorrowRepayWithdraw_MAG7_SPOKE() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    uint256 usdcReserveId = _reserveId(AaveV4BaseAssets.USDC_UNDERLYING);
    Listing[] memory listings = _listings();
    for (uint256 i; i < listings.length; ++i) {
      address underlying = listings[i].underlying;
      uint256 reserveId = _reserveId(underlying);
      address user = makeAddr(string.concat('borrower ', listings[i].symbol));
      deal2(underlying, user, SUPPLY_AMOUNT);
      vm.startPrank(user);
      IERC20Metadata(underlying).approve(address(SPOKE), type(uint256).max);
      SPOKE.supply(reserveId, SUPPLY_AMOUNT, user);
      SPOKE.setUsingAsCollateral(reserveId, true, user);
      SPOKE.borrow(usdcReserveId, BORROW_AMOUNT, user);
      assertEq(
        IERC20Metadata(AaveV4BaseAssets.USDC_UNDERLYING).balanceOf(user),
        BORROW_AMOUNT,
        'USDC not borrowed'
      );
      vm.expectRevert(ISpoke.ReserveNotBorrowable.selector);
      SPOKE.borrow(reserveId, 1, user);
      // cover the debt-share rounding on full repayment
      deal2(AaveV4BaseAssets.USDC_UNDERLYING, user, BORROW_AMOUNT + 1e6);
      IERC20Metadata(AaveV4BaseAssets.USDC_UNDERLYING).approve(address(SPOKE), type(uint256).max);
      SPOKE.repay(usdcReserveId, type(uint256).max, user);
      SPOKE.withdraw(reserveId, type(uint256).max, user);
      assertEq(
        IERC20Metadata(underlying).balanceOf(user),
        SUPPLY_AMOUNT,
        'collateral not returned'
      );
      vm.stopPrank();
    }
  }

  /// @dev on each new reserve, a borrow just under the collateral factor passes and a borrow of one
  /// percentage point above it reverts, each from the same fresh position
  function test_borrowAtCollateralFactor_MAG7_SPOKE() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IAaveOracle oracle = IAaveOracle(SPOKE.ORACLE());
    uint256 usdcReserveId = _reserveId(AaveV4BaseAssets.USDC_UNDERLYING);
    uint256 usdcPrice = oracle.getReservePrice(usdcReserveId);
    Listing[] memory listings = _listings();
    for (uint256 i; i < listings.length; ++i) {
      address underlying = listings[i].underlying;
      uint256 reserveId = _reserveId(underlying);
      uint256 collateralFactor = uint256(listings[i].collateralFactor);
      // collateral value in USDC units, times the collateral factor less or plus the margin
      uint256 collateralValue = SUPPLY_AMOUNT * oracle.getReservePrice(reserveId) * 1e6;
      uint256 denominator = usdcPrice * 10 ** TOKEN_DECIMALS * 100_00;
      uint256 borrowUnderCf = (collateralValue * (collateralFactor - BORROW_MARGIN_UNDER_CF)) /
        denominator;
      uint256 borrowOverCf = (collateralValue * (collateralFactor + BORROW_MARGIN_OVER_CF)) /
        denominator;
      address user = makeAddr(string.concat('at collateral factor ', listings[i].symbol));
      deal2(underlying, user, SUPPLY_AMOUNT);
      vm.startPrank(user);
      IERC20Metadata(underlying).approve(address(SPOKE), type(uint256).max);
      SPOKE.supply(reserveId, SUPPLY_AMOUNT, user);
      SPOKE.setUsingAsCollateral(reserveId, true, user);

      uint256 snapshot = vm.snapshotState();
      SPOKE.borrow(usdcReserveId, borrowUnderCf, user);
      assertEq(
        IERC20Metadata(AaveV4BaseAssets.USDC_UNDERLYING).balanceOf(user),
        borrowUnderCf,
        'borrow under collateral factor failed'
      );
      vm.revertToState(snapshot);

      vm.expectRevert(ISpoke.HealthFactorBelowThreshold.selector);
      SPOKE.borrow(usdcReserveId, borrowOverCf, user);
      vm.stopPrank();
    }
  }

  /// @dev a supply up to the add cap passes and one more unit reverts on each new reserve
  function test_addCap_EQUITIES_HUB_MAG7_SPOKE() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    Listing[] memory listings = _listings();
    for (uint256 i; i < listings.length; ++i) {
      address underlying = listings[i].underlying;
      uint256 reserveId = _reserveId(underlying);
      uint256 cap = uint256(listings[i].addCap) * 10 ** TOKEN_DECIMALS;
      address user = makeAddr(string.concat('cap supplier ', listings[i].symbol));
      deal2(underlying, user, cap + 1);
      vm.startPrank(user);
      IERC20Metadata(underlying).approve(address(SPOKE), type(uint256).max);
      SPOKE.supply(reserveId, cap, user);
      vm.expectRevert(
        abi.encodeWithSelector(IHub.AddCapExceeded.selector, uint256(listings[i].addCap))
      );
      SPOKE.supply(reserveId, 1, user);
      vm.stopPrank();
    }
  }

  /// @dev the generic spoke e2e samples five collaterals, so each new collateral is run against
  /// USDC here
  function test_e2e_MAG7_SPOKE_newCollaterals_USDC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    Types.ReserveInfo[] memory reserves = _getReserveInfo(AaveV4BaseSpokes.MAG7_SPOKE);
    Types.ReserveInfo[] memory collaterals = _getAllUsableCollaterals(reserves);
    uint256 usdcReserveId = _reserveId(AaveV4BaseAssets.USDC_UNDERLYING);
    Listing[] memory listings = _listings();
    for (uint256 i; i < listings.length; ++i) {
      uint256 collateralIndex = type(uint256).max;
      for (uint256 j; j < collaterals.length; ++j) {
        if (collaterals[j].underlying == listings[i].underlying) {
          collateralIndex = j;
        }
      }
      assertLt(collateralIndex, collaterals.length, 'new collateral missing');
      uint256 snapshot = vm.snapshotState();
      e2eTestAsset(
        AaveV4BaseSpokes.MAG7_SPOKE,
        collaterals,
        collateralIndex,
        reserves[usdcReserveId]
      );
      vm.revertToState(snapshot);
    }
  }

  function test_hubAssetListing_EQUITIES_HUB_NFLXC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    assertTrue(hub.isUnderlyingListed(proposal.NFLXC()), 'asset not listed');
    uint256 assetId = hub.getAssetId(proposal.NFLXC());
    IHub.Asset memory asset = hub.getAsset(assetId);
    IHub.AssetConfig memory cfg = hub.getAssetConfig(assetId);
    assertEq(asset.underlying, proposal.NFLXC(), 'underlying mismatch');
    assertEq(uint256(asset.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(cfg.feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver mismatch');
    assertEq(
      cfg.irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy mismatch'
    );
    assertEq(uint256(cfg.liquidityFee), uint256(0), 'liquidityFee mismatch');
    IAssetInterestRateStrategy.InterestRateData memory irData = IAssetInterestRateStrategy(
      cfg.irStrategy
    ).getInterestRateData(assetId);
    assertEq(
      uint256(irData.optimalUsageRatio),
      uint256(NON_BORROWABLE_OPTIMAL_USAGE_RATIO),
      'optimalUsageRatio mismatch'
    );
    assertEq(uint256(irData.baseDrawnRate), uint256(0), 'baseDrawnRate mismatch');
    assertEq(
      uint256(irData.rateGrowthBeforeOptimal),
      uint256(0),
      'rateGrowthBeforeOptimal mismatch'
    );
    assertEq(uint256(irData.rateGrowthAfterOptimal), uint256(0), 'rateGrowthAfterOptimal mismatch');
    assertEq(
      _findTokenizationSpoke(hub, proposal.NFLXC()),
      address(0),
      'unexpected tokenization spoke'
    );
  }

  function test_hubAssetListing_EQUITIES_HUB_ORCLC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    assertTrue(hub.isUnderlyingListed(proposal.ORCLC()), 'asset not listed');
    uint256 assetId = hub.getAssetId(proposal.ORCLC());
    IHub.Asset memory asset = hub.getAsset(assetId);
    IHub.AssetConfig memory cfg = hub.getAssetConfig(assetId);
    assertEq(asset.underlying, proposal.ORCLC(), 'underlying mismatch');
    assertEq(uint256(asset.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(cfg.feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver mismatch');
    assertEq(
      cfg.irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy mismatch'
    );
    assertEq(uint256(cfg.liquidityFee), uint256(0), 'liquidityFee mismatch');
    IAssetInterestRateStrategy.InterestRateData memory irData = IAssetInterestRateStrategy(
      cfg.irStrategy
    ).getInterestRateData(assetId);
    assertEq(
      uint256(irData.optimalUsageRatio),
      uint256(NON_BORROWABLE_OPTIMAL_USAGE_RATIO),
      'optimalUsageRatio mismatch'
    );
    assertEq(uint256(irData.baseDrawnRate), uint256(0), 'baseDrawnRate mismatch');
    assertEq(
      uint256(irData.rateGrowthBeforeOptimal),
      uint256(0),
      'rateGrowthBeforeOptimal mismatch'
    );
    assertEq(uint256(irData.rateGrowthAfterOptimal), uint256(0), 'rateGrowthAfterOptimal mismatch');
    assertEq(
      _findTokenizationSpoke(hub, proposal.ORCLC()),
      address(0),
      'unexpected tokenization spoke'
    );
  }

  function test_hubAssetListing_EQUITIES_HUB_PLTRC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    assertTrue(hub.isUnderlyingListed(proposal.PLTRC()), 'asset not listed');
    uint256 assetId = hub.getAssetId(proposal.PLTRC());
    IHub.Asset memory asset = hub.getAsset(assetId);
    IHub.AssetConfig memory cfg = hub.getAssetConfig(assetId);
    assertEq(asset.underlying, proposal.PLTRC(), 'underlying mismatch');
    assertEq(uint256(asset.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(cfg.feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver mismatch');
    assertEq(
      cfg.irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy mismatch'
    );
    assertEq(uint256(cfg.liquidityFee), uint256(0), 'liquidityFee mismatch');
    IAssetInterestRateStrategy.InterestRateData memory irData = IAssetInterestRateStrategy(
      cfg.irStrategy
    ).getInterestRateData(assetId);
    assertEq(
      uint256(irData.optimalUsageRatio),
      uint256(NON_BORROWABLE_OPTIMAL_USAGE_RATIO),
      'optimalUsageRatio mismatch'
    );
    assertEq(uint256(irData.baseDrawnRate), uint256(0), 'baseDrawnRate mismatch');
    assertEq(
      uint256(irData.rateGrowthBeforeOptimal),
      uint256(0),
      'rateGrowthBeforeOptimal mismatch'
    );
    assertEq(uint256(irData.rateGrowthAfterOptimal), uint256(0), 'rateGrowthAfterOptimal mismatch');
    assertEq(
      _findTokenizationSpoke(hub, proposal.PLTRC()),
      address(0),
      'unexpected tokenization spoke'
    );
  }

  function test_hubAssetListing_EQUITIES_HUB_AMDC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    assertTrue(hub.isUnderlyingListed(proposal.AMDC()), 'asset not listed');
    uint256 assetId = hub.getAssetId(proposal.AMDC());
    IHub.Asset memory asset = hub.getAsset(assetId);
    IHub.AssetConfig memory cfg = hub.getAssetConfig(assetId);
    assertEq(asset.underlying, proposal.AMDC(), 'underlying mismatch');
    assertEq(uint256(asset.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(cfg.feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver mismatch');
    assertEq(
      cfg.irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy mismatch'
    );
    assertEq(uint256(cfg.liquidityFee), uint256(0), 'liquidityFee mismatch');
    IAssetInterestRateStrategy.InterestRateData memory irData = IAssetInterestRateStrategy(
      cfg.irStrategy
    ).getInterestRateData(assetId);
    assertEq(
      uint256(irData.optimalUsageRatio),
      uint256(NON_BORROWABLE_OPTIMAL_USAGE_RATIO),
      'optimalUsageRatio mismatch'
    );
    assertEq(uint256(irData.baseDrawnRate), uint256(0), 'baseDrawnRate mismatch');
    assertEq(
      uint256(irData.rateGrowthBeforeOptimal),
      uint256(0),
      'rateGrowthBeforeOptimal mismatch'
    );
    assertEq(uint256(irData.rateGrowthAfterOptimal), uint256(0), 'rateGrowthAfterOptimal mismatch');
    assertEq(
      _findTokenizationSpoke(hub, proposal.AMDC()),
      address(0),
      'unexpected tokenization spoke'
    );
  }

  function test_hubAssetListing_EQUITIES_HUB_NOWC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    assertTrue(hub.isUnderlyingListed(proposal.NOWC()), 'asset not listed');
    uint256 assetId = hub.getAssetId(proposal.NOWC());
    IHub.Asset memory asset = hub.getAsset(assetId);
    IHub.AssetConfig memory cfg = hub.getAssetConfig(assetId);
    assertEq(asset.underlying, proposal.NOWC(), 'underlying mismatch');
    assertEq(uint256(asset.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(cfg.feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver mismatch');
    assertEq(
      cfg.irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy mismatch'
    );
    assertEq(uint256(cfg.liquidityFee), uint256(0), 'liquidityFee mismatch');
    IAssetInterestRateStrategy.InterestRateData memory irData = IAssetInterestRateStrategy(
      cfg.irStrategy
    ).getInterestRateData(assetId);
    assertEq(
      uint256(irData.optimalUsageRatio),
      uint256(NON_BORROWABLE_OPTIMAL_USAGE_RATIO),
      'optimalUsageRatio mismatch'
    );
    assertEq(uint256(irData.baseDrawnRate), uint256(0), 'baseDrawnRate mismatch');
    assertEq(
      uint256(irData.rateGrowthBeforeOptimal),
      uint256(0),
      'rateGrowthBeforeOptimal mismatch'
    );
    assertEq(uint256(irData.rateGrowthAfterOptimal), uint256(0), 'rateGrowthAfterOptimal mismatch');
    assertEq(
      _findTokenizationSpoke(hub, proposal.NOWC()),
      address(0),
      'unexpected tokenization spoke'
    );
  }

  function test_hubAssetListing_EQUITIES_HUB_MSTRC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    assertTrue(hub.isUnderlyingListed(proposal.MSTRC()), 'asset not listed');
    uint256 assetId = hub.getAssetId(proposal.MSTRC());
    IHub.Asset memory asset = hub.getAsset(assetId);
    IHub.AssetConfig memory cfg = hub.getAssetConfig(assetId);
    assertEq(asset.underlying, proposal.MSTRC(), 'underlying mismatch');
    assertEq(uint256(asset.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(cfg.feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver mismatch');
    assertEq(
      cfg.irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy mismatch'
    );
    assertEq(uint256(cfg.liquidityFee), uint256(0), 'liquidityFee mismatch');
    IAssetInterestRateStrategy.InterestRateData memory irData = IAssetInterestRateStrategy(
      cfg.irStrategy
    ).getInterestRateData(assetId);
    assertEq(
      uint256(irData.optimalUsageRatio),
      uint256(NON_BORROWABLE_OPTIMAL_USAGE_RATIO),
      'optimalUsageRatio mismatch'
    );
    assertEq(uint256(irData.baseDrawnRate), uint256(0), 'baseDrawnRate mismatch');
    assertEq(
      uint256(irData.rateGrowthBeforeOptimal),
      uint256(0),
      'rateGrowthBeforeOptimal mismatch'
    );
    assertEq(uint256(irData.rateGrowthAfterOptimal), uint256(0), 'rateGrowthAfterOptimal mismatch');
    assertEq(
      _findTokenizationSpoke(hub, proposal.MSTRC()),
      address(0),
      'unexpected tokenization spoke'
    );
  }

  function test_hubAssetListing_EQUITIES_HUB_ANTC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    assertTrue(hub.isUnderlyingListed(proposal.ANTC()), 'asset not listed');
    uint256 assetId = hub.getAssetId(proposal.ANTC());
    IHub.Asset memory asset = hub.getAsset(assetId);
    IHub.AssetConfig memory cfg = hub.getAssetConfig(assetId);
    assertEq(asset.underlying, proposal.ANTC(), 'underlying mismatch');
    assertEq(uint256(asset.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(cfg.feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver mismatch');
    assertEq(
      cfg.irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy mismatch'
    );
    assertEq(uint256(cfg.liquidityFee), uint256(0), 'liquidityFee mismatch');
    IAssetInterestRateStrategy.InterestRateData memory irData = IAssetInterestRateStrategy(
      cfg.irStrategy
    ).getInterestRateData(assetId);
    assertEq(
      uint256(irData.optimalUsageRatio),
      uint256(NON_BORROWABLE_OPTIMAL_USAGE_RATIO),
      'optimalUsageRatio mismatch'
    );
    assertEq(uint256(irData.baseDrawnRate), uint256(0), 'baseDrawnRate mismatch');
    assertEq(
      uint256(irData.rateGrowthBeforeOptimal),
      uint256(0),
      'rateGrowthBeforeOptimal mismatch'
    );
    assertEq(uint256(irData.rateGrowthAfterOptimal), uint256(0), 'rateGrowthAfterOptimal mismatch');
    assertEq(
      _findTokenizationSpoke(hub, proposal.ANTC()),
      address(0),
      'unexpected tokenization spoke'
    );
  }

  function test_spokeReserveListing_MAG7_SPOKE_NFLXC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.NFLXC());
    uint256 reserveId = spoke.getReserveId(address(hub), assetId);
    ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
    ISpoke.ReserveConfig memory cfg = spoke.getReserveConfig(reserveId);
    assertEq(reserve.underlying, proposal.NFLXC(), 'underlying mismatch');
    assertEq(address(reserve.hub), address(hub), 'hub mismatch');
    assertEq(uint256(reserve.assetId), assetId, 'assetId mismatch');
    assertEq(uint256(reserve.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(uint256(cfg.collateralRisk), uint256(0), 'collateralRisk mismatch');
    assertEq(cfg.paused, false, 'paused mismatch');
    assertEq(cfg.frozen, false, 'frozen mismatch');
    assertEq(cfg.borrowable, false, 'borrowable mismatch');
    assertEq(cfg.receiveSharesEnabled, true, 'receiveSharesEnabled mismatch');
    ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
      reserveId,
      reserve.dynamicConfigKey
    );
    assertEq(
      uint256(dyn.collateralFactor),
      uint256(NFLXC_COLLATERAL_FACTOR),
      'collateralFactor mismatch'
    );
    assertEq(
      uint256(dyn.maxLiquidationBonus),
      uint256(MAX_LIQUIDATION_BONUS),
      'maxLiquidationBonus mismatch'
    );
    assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'liquidationFee mismatch');
  }

  function test_spokeReserveListing_MAG7_SPOKE_ORCLC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.ORCLC());
    uint256 reserveId = spoke.getReserveId(address(hub), assetId);
    ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
    ISpoke.ReserveConfig memory cfg = spoke.getReserveConfig(reserveId);
    assertEq(reserve.underlying, proposal.ORCLC(), 'underlying mismatch');
    assertEq(address(reserve.hub), address(hub), 'hub mismatch');
    assertEq(uint256(reserve.assetId), assetId, 'assetId mismatch');
    assertEq(uint256(reserve.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(uint256(cfg.collateralRisk), uint256(0), 'collateralRisk mismatch');
    assertEq(cfg.paused, false, 'paused mismatch');
    assertEq(cfg.frozen, false, 'frozen mismatch');
    assertEq(cfg.borrowable, false, 'borrowable mismatch');
    assertEq(cfg.receiveSharesEnabled, true, 'receiveSharesEnabled mismatch');
    ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
      reserveId,
      reserve.dynamicConfigKey
    );
    assertEq(
      uint256(dyn.collateralFactor),
      uint256(ORCLC_COLLATERAL_FACTOR),
      'collateralFactor mismatch'
    );
    assertEq(
      uint256(dyn.maxLiquidationBonus),
      uint256(MAX_LIQUIDATION_BONUS),
      'maxLiquidationBonus mismatch'
    );
    assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'liquidationFee mismatch');
  }

  function test_spokeReserveListing_MAG7_SPOKE_PLTRC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.PLTRC());
    uint256 reserveId = spoke.getReserveId(address(hub), assetId);
    ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
    ISpoke.ReserveConfig memory cfg = spoke.getReserveConfig(reserveId);
    assertEq(reserve.underlying, proposal.PLTRC(), 'underlying mismatch');
    assertEq(address(reserve.hub), address(hub), 'hub mismatch');
    assertEq(uint256(reserve.assetId), assetId, 'assetId mismatch');
    assertEq(uint256(reserve.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(uint256(cfg.collateralRisk), uint256(0), 'collateralRisk mismatch');
    assertEq(cfg.paused, false, 'paused mismatch');
    assertEq(cfg.frozen, false, 'frozen mismatch');
    assertEq(cfg.borrowable, false, 'borrowable mismatch');
    assertEq(cfg.receiveSharesEnabled, true, 'receiveSharesEnabled mismatch');
    ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
      reserveId,
      reserve.dynamicConfigKey
    );
    assertEq(
      uint256(dyn.collateralFactor),
      uint256(PLTRC_COLLATERAL_FACTOR),
      'collateralFactor mismatch'
    );
    assertEq(
      uint256(dyn.maxLiquidationBonus),
      uint256(MAX_LIQUIDATION_BONUS),
      'maxLiquidationBonus mismatch'
    );
    assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'liquidationFee mismatch');
  }

  function test_spokeReserveListing_MAG7_SPOKE_AMDC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.AMDC());
    uint256 reserveId = spoke.getReserveId(address(hub), assetId);
    ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
    ISpoke.ReserveConfig memory cfg = spoke.getReserveConfig(reserveId);
    assertEq(reserve.underlying, proposal.AMDC(), 'underlying mismatch');
    assertEq(address(reserve.hub), address(hub), 'hub mismatch');
    assertEq(uint256(reserve.assetId), assetId, 'assetId mismatch');
    assertEq(uint256(reserve.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(uint256(cfg.collateralRisk), uint256(0), 'collateralRisk mismatch');
    assertEq(cfg.paused, false, 'paused mismatch');
    assertEq(cfg.frozen, false, 'frozen mismatch');
    assertEq(cfg.borrowable, false, 'borrowable mismatch');
    assertEq(cfg.receiveSharesEnabled, true, 'receiveSharesEnabled mismatch');
    ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
      reserveId,
      reserve.dynamicConfigKey
    );
    assertEq(
      uint256(dyn.collateralFactor),
      uint256(AMDC_COLLATERAL_FACTOR),
      'collateralFactor mismatch'
    );
    assertEq(
      uint256(dyn.maxLiquidationBonus),
      uint256(MAX_LIQUIDATION_BONUS),
      'maxLiquidationBonus mismatch'
    );
    assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'liquidationFee mismatch');
  }

  function test_spokeReserveListing_MAG7_SPOKE_NOWC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.NOWC());
    uint256 reserveId = spoke.getReserveId(address(hub), assetId);
    ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
    ISpoke.ReserveConfig memory cfg = spoke.getReserveConfig(reserveId);
    assertEq(reserve.underlying, proposal.NOWC(), 'underlying mismatch');
    assertEq(address(reserve.hub), address(hub), 'hub mismatch');
    assertEq(uint256(reserve.assetId), assetId, 'assetId mismatch');
    assertEq(uint256(reserve.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(uint256(cfg.collateralRisk), uint256(0), 'collateralRisk mismatch');
    assertEq(cfg.paused, false, 'paused mismatch');
    assertEq(cfg.frozen, false, 'frozen mismatch');
    assertEq(cfg.borrowable, false, 'borrowable mismatch');
    assertEq(cfg.receiveSharesEnabled, true, 'receiveSharesEnabled mismatch');
    ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
      reserveId,
      reserve.dynamicConfigKey
    );
    assertEq(
      uint256(dyn.collateralFactor),
      uint256(NOWC_COLLATERAL_FACTOR),
      'collateralFactor mismatch'
    );
    assertEq(
      uint256(dyn.maxLiquidationBonus),
      uint256(MAX_LIQUIDATION_BONUS),
      'maxLiquidationBonus mismatch'
    );
    assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'liquidationFee mismatch');
  }

  function test_spokeReserveListing_MAG7_SPOKE_MSTRC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.MSTRC());
    uint256 reserveId = spoke.getReserveId(address(hub), assetId);
    ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
    ISpoke.ReserveConfig memory cfg = spoke.getReserveConfig(reserveId);
    assertEq(reserve.underlying, proposal.MSTRC(), 'underlying mismatch');
    assertEq(address(reserve.hub), address(hub), 'hub mismatch');
    assertEq(uint256(reserve.assetId), assetId, 'assetId mismatch');
    assertEq(uint256(reserve.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(
      uint256(cfg.collateralRisk),
      uint256(MSTRC_COLLATERAL_RISK),
      'collateralRisk mismatch'
    );
    assertEq(cfg.paused, false, 'paused mismatch');
    assertEq(cfg.frozen, false, 'frozen mismatch');
    assertEq(cfg.borrowable, false, 'borrowable mismatch');
    assertEq(cfg.receiveSharesEnabled, true, 'receiveSharesEnabled mismatch');
    ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
      reserveId,
      reserve.dynamicConfigKey
    );
    assertEq(
      uint256(dyn.collateralFactor),
      uint256(MSTRC_COLLATERAL_FACTOR),
      'collateralFactor mismatch'
    );
    assertEq(
      uint256(dyn.maxLiquidationBonus),
      uint256(MSTRC_MAX_LIQUIDATION_BONUS),
      'maxLiquidationBonus mismatch'
    );
    assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'liquidationFee mismatch');
  }

  function test_spokeReserveListing_MAG7_SPOKE_ANTC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.ANTC());
    uint256 reserveId = spoke.getReserveId(address(hub), assetId);
    ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
    ISpoke.ReserveConfig memory cfg = spoke.getReserveConfig(reserveId);
    assertEq(reserve.underlying, proposal.ANTC(), 'underlying mismatch');
    assertEq(address(reserve.hub), address(hub), 'hub mismatch');
    assertEq(uint256(reserve.assetId), assetId, 'assetId mismatch');
    assertEq(uint256(reserve.decimals), uint256(TOKEN_DECIMALS), 'decimals mismatch');
    assertEq(uint256(cfg.collateralRisk), uint256(ANTC_COLLATERAL_RISK), 'collateralRisk mismatch');
    assertEq(cfg.paused, false, 'paused mismatch');
    assertEq(cfg.frozen, false, 'frozen mismatch');
    assertEq(cfg.borrowable, false, 'borrowable mismatch');
    assertEq(cfg.receiveSharesEnabled, true, 'receiveSharesEnabled mismatch');
    ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(
      reserveId,
      reserve.dynamicConfigKey
    );
    assertEq(
      uint256(dyn.collateralFactor),
      uint256(ANTC_COLLATERAL_FACTOR),
      'collateralFactor mismatch'
    );
    assertEq(
      uint256(dyn.maxLiquidationBonus),
      uint256(ANTC_MAX_LIQUIDATION_BONUS),
      'maxLiquidationBonus mismatch'
    );
    assertEq(uint256(dyn.liquidationFee), uint256(LIQUIDATION_FEE), 'liquidationFee mismatch');
  }

  function test_reservePriceSources_MAG7_SPOKE() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    ISpoke spoke = ISpoke(address(AaveV4BaseSpokes.MAG7_SPOKE));
    IAaveOracle oracle = IAaveOracle(spoke.ORACLE());
    assertEq(
      oracle.getReserveSource(
        spoke.getReserveId(
          address(AaveV4BaseHubs.EQUITIES_HUB),
          IHub(address(AaveV4BaseHubs.EQUITIES_HUB)).getAssetId(proposal.NFLXC())
        )
      ),
      proposal.MAG7_SPOKE_NFLXC_PRICE_FEED(),
      'NFLXC price source mismatch'
    );
    assertEq(
      oracle.getReserveSource(
        spoke.getReserveId(
          address(AaveV4BaseHubs.EQUITIES_HUB),
          IHub(address(AaveV4BaseHubs.EQUITIES_HUB)).getAssetId(proposal.ORCLC())
        )
      ),
      proposal.MAG7_SPOKE_ORCLC_PRICE_FEED(),
      'ORCLC price source mismatch'
    );
    assertEq(
      oracle.getReserveSource(
        spoke.getReserveId(
          address(AaveV4BaseHubs.EQUITIES_HUB),
          IHub(address(AaveV4BaseHubs.EQUITIES_HUB)).getAssetId(proposal.PLTRC())
        )
      ),
      proposal.MAG7_SPOKE_PLTRC_PRICE_FEED(),
      'PLTRC price source mismatch'
    );
    assertEq(
      oracle.getReserveSource(
        spoke.getReserveId(
          address(AaveV4BaseHubs.EQUITIES_HUB),
          IHub(address(AaveV4BaseHubs.EQUITIES_HUB)).getAssetId(proposal.AMDC())
        )
      ),
      proposal.MAG7_SPOKE_AMDC_PRICE_FEED(),
      'AMDC price source mismatch'
    );
    assertEq(
      oracle.getReserveSource(
        spoke.getReserveId(
          address(AaveV4BaseHubs.EQUITIES_HUB),
          IHub(address(AaveV4BaseHubs.EQUITIES_HUB)).getAssetId(proposal.NOWC())
        )
      ),
      proposal.MAG7_SPOKE_NOWC_PRICE_FEED(),
      'NOWC price source mismatch'
    );
    assertEq(
      oracle.getReserveSource(
        spoke.getReserveId(
          address(AaveV4BaseHubs.EQUITIES_HUB),
          IHub(address(AaveV4BaseHubs.EQUITIES_HUB)).getAssetId(proposal.MSTRC())
        )
      ),
      proposal.MAG7_SPOKE_MSTRC_PRICE_FEED(),
      'MSTRC price source mismatch'
    );
    assertEq(
      oracle.getReserveSource(
        spoke.getReserveId(
          address(AaveV4BaseHubs.EQUITIES_HUB),
          IHub(address(AaveV4BaseHubs.EQUITIES_HUB)).getAssetId(proposal.ANTC())
        )
      ),
      proposal.MAG7_SPOKE_ANTC_PRICE_FEED(),
      'ANTC price source mismatch'
    );
  }

  function test_hubSpokeToAssetsAddition_EQUITIES_HUB_MAG7_SPOKE_NFLXC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.NFLXC());
    assertTrue(
      hub.isSpokeListed(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE)),
      'spoke not listed'
    );
    IHub.SpokeConfig memory cfg = hub.getSpokeConfig(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE));
    assertEq(uint256(cfg.addCap), uint256(NFLXC_ADD_CAP), 'addCap mismatch');
    assertEq(uint256(cfg.drawCap), uint256(0), 'drawCap mismatch');
    assertEq(uint256(cfg.riskPremiumThreshold), uint256(0), 'riskPremiumThreshold mismatch');
    assertEq(cfg.active, true, 'active mismatch');
    assertEq(cfg.halted, false, 'halted mismatch');
  }

  function test_hubSpokeToAssetsAddition_EQUITIES_HUB_MAG7_SPOKE_ORCLC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.ORCLC());
    assertTrue(
      hub.isSpokeListed(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE)),
      'spoke not listed'
    );
    IHub.SpokeConfig memory cfg = hub.getSpokeConfig(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE));
    assertEq(uint256(cfg.addCap), uint256(ORCLC_ADD_CAP), 'addCap mismatch');
    assertEq(uint256(cfg.drawCap), uint256(0), 'drawCap mismatch');
    assertEq(uint256(cfg.riskPremiumThreshold), uint256(0), 'riskPremiumThreshold mismatch');
    assertEq(cfg.active, true, 'active mismatch');
    assertEq(cfg.halted, false, 'halted mismatch');
  }

  function test_hubSpokeToAssetsAddition_EQUITIES_HUB_MAG7_SPOKE_PLTRC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.PLTRC());
    assertTrue(
      hub.isSpokeListed(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE)),
      'spoke not listed'
    );
    IHub.SpokeConfig memory cfg = hub.getSpokeConfig(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE));
    assertEq(uint256(cfg.addCap), uint256(PLTRC_ADD_CAP), 'addCap mismatch');
    assertEq(uint256(cfg.drawCap), uint256(0), 'drawCap mismatch');
    assertEq(uint256(cfg.riskPremiumThreshold), uint256(0), 'riskPremiumThreshold mismatch');
    assertEq(cfg.active, true, 'active mismatch');
    assertEq(cfg.halted, false, 'halted mismatch');
  }

  function test_hubSpokeToAssetsAddition_EQUITIES_HUB_MAG7_SPOKE_AMDC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.AMDC());
    assertTrue(
      hub.isSpokeListed(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE)),
      'spoke not listed'
    );
    IHub.SpokeConfig memory cfg = hub.getSpokeConfig(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE));
    assertEq(uint256(cfg.addCap), uint256(AMDC_ADD_CAP), 'addCap mismatch');
    assertEq(uint256(cfg.drawCap), uint256(0), 'drawCap mismatch');
    assertEq(uint256(cfg.riskPremiumThreshold), uint256(0), 'riskPremiumThreshold mismatch');
    assertEq(cfg.active, true, 'active mismatch');
    assertEq(cfg.halted, false, 'halted mismatch');
  }

  function test_hubSpokeToAssetsAddition_EQUITIES_HUB_MAG7_SPOKE_NOWC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.NOWC());
    assertTrue(
      hub.isSpokeListed(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE)),
      'spoke not listed'
    );
    IHub.SpokeConfig memory cfg = hub.getSpokeConfig(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE));
    assertEq(uint256(cfg.addCap), uint256(NOWC_ADD_CAP), 'addCap mismatch');
    assertEq(uint256(cfg.drawCap), uint256(0), 'drawCap mismatch');
    assertEq(uint256(cfg.riskPremiumThreshold), uint256(0), 'riskPremiumThreshold mismatch');
    assertEq(cfg.active, true, 'active mismatch');
    assertEq(cfg.halted, false, 'halted mismatch');
  }

  function test_hubSpokeToAssetsAddition_EQUITIES_HUB_MAG7_SPOKE_MSTRC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.MSTRC());
    assertTrue(
      hub.isSpokeListed(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE)),
      'spoke not listed'
    );
    IHub.SpokeConfig memory cfg = hub.getSpokeConfig(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE));
    assertEq(uint256(cfg.addCap), uint256(MSTRC_ADD_CAP), 'addCap mismatch');
    assertEq(uint256(cfg.drawCap), uint256(0), 'drawCap mismatch');
    assertEq(uint256(cfg.riskPremiumThreshold), uint256(0), 'riskPremiumThreshold mismatch');
    assertEq(cfg.active, true, 'active mismatch');
    assertEq(cfg.halted, false, 'halted mismatch');
  }

  function test_hubSpokeToAssetsAddition_EQUITIES_HUB_MAG7_SPOKE_ANTC() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IHub hub = IHub(address(AaveV4BaseHubs.EQUITIES_HUB));
    uint256 assetId = hub.getAssetId(proposal.ANTC());
    assertTrue(
      hub.isSpokeListed(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE)),
      'spoke not listed'
    );
    IHub.SpokeConfig memory cfg = hub.getSpokeConfig(assetId, address(AaveV4BaseSpokes.MAG7_SPOKE));
    assertEq(uint256(cfg.addCap), uint256(ANTC_ADD_CAP), 'addCap mismatch');
    assertEq(uint256(cfg.drawCap), uint256(0), 'drawCap mismatch');
    assertEq(uint256(cfg.riskPremiumThreshold), uint256(0), 'riskPremiumThreshold mismatch');
    assertEq(cfg.active, true, 'active mismatch');
    assertEq(cfg.halted, false, 'halted mismatch');
  }

  function test_hubAssetListingsInput() public view {
    IConfigEngine.AssetListing[] memory items = proposal.hubAssetListings();
    assertEq(items.length, 7, 'length');
    assertEq(
      address(items[0].hubConfigurator),
      address(AaveV4Base.HUB_CONFIGURATOR),
      'hubConfigurator'
    );
    assertEq(items[0].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[0].underlying, proposal.NFLXC(), 'underlying');
    assertEq(
      abi.encode(items[0].tokenization),
      abi.encode(V4EngineDefaults.noTokenization()),
      'tokenization'
    );
    assertEq(items[0].feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver');
    assertEq(items[0].liquidityFee, 0, 'liquidityFee');
    assertEq(
      items[0].irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy'
    );
    assertEq(
      uint256(items[0].irData.optimalUsageRatio),
      V4EngineDefaults.MAX_OPTIMAL_USAGE_RATIO,
      'optimalUsageRatio'
    );
    assertEq(uint256(items[0].irData.baseDrawnRate), 0, 'baseDrawnRate');
    assertEq(uint256(items[0].irData.rateGrowthBeforeOptimal), 0, 'rateGrowthBeforeOptimal');
    assertEq(uint256(items[0].irData.rateGrowthAfterOptimal), 0, 'rateGrowthAfterOptimal');
    assertEq(
      address(items[1].hubConfigurator),
      address(AaveV4Base.HUB_CONFIGURATOR),
      'hubConfigurator'
    );
    assertEq(items[1].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[1].underlying, proposal.ORCLC(), 'underlying');
    assertEq(
      abi.encode(items[1].tokenization),
      abi.encode(V4EngineDefaults.noTokenization()),
      'tokenization'
    );
    assertEq(items[1].feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver');
    assertEq(items[1].liquidityFee, 0, 'liquidityFee');
    assertEq(
      items[1].irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy'
    );
    assertEq(
      uint256(items[1].irData.optimalUsageRatio),
      V4EngineDefaults.MAX_OPTIMAL_USAGE_RATIO,
      'optimalUsageRatio'
    );
    assertEq(uint256(items[1].irData.baseDrawnRate), 0, 'baseDrawnRate');
    assertEq(uint256(items[1].irData.rateGrowthBeforeOptimal), 0, 'rateGrowthBeforeOptimal');
    assertEq(uint256(items[1].irData.rateGrowthAfterOptimal), 0, 'rateGrowthAfterOptimal');
    assertEq(
      address(items[2].hubConfigurator),
      address(AaveV4Base.HUB_CONFIGURATOR),
      'hubConfigurator'
    );
    assertEq(items[2].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[2].underlying, proposal.PLTRC(), 'underlying');
    assertEq(
      abi.encode(items[2].tokenization),
      abi.encode(V4EngineDefaults.noTokenization()),
      'tokenization'
    );
    assertEq(items[2].feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver');
    assertEq(items[2].liquidityFee, 0, 'liquidityFee');
    assertEq(
      items[2].irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy'
    );
    assertEq(
      uint256(items[2].irData.optimalUsageRatio),
      V4EngineDefaults.MAX_OPTIMAL_USAGE_RATIO,
      'optimalUsageRatio'
    );
    assertEq(uint256(items[2].irData.baseDrawnRate), 0, 'baseDrawnRate');
    assertEq(uint256(items[2].irData.rateGrowthBeforeOptimal), 0, 'rateGrowthBeforeOptimal');
    assertEq(uint256(items[2].irData.rateGrowthAfterOptimal), 0, 'rateGrowthAfterOptimal');
    assertEq(
      address(items[3].hubConfigurator),
      address(AaveV4Base.HUB_CONFIGURATOR),
      'hubConfigurator'
    );
    assertEq(items[3].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[3].underlying, proposal.AMDC(), 'underlying');
    assertEq(
      abi.encode(items[3].tokenization),
      abi.encode(V4EngineDefaults.noTokenization()),
      'tokenization'
    );
    assertEq(items[3].feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver');
    assertEq(items[3].liquidityFee, 0, 'liquidityFee');
    assertEq(
      items[3].irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy'
    );
    assertEq(
      uint256(items[3].irData.optimalUsageRatio),
      V4EngineDefaults.MAX_OPTIMAL_USAGE_RATIO,
      'optimalUsageRatio'
    );
    assertEq(uint256(items[3].irData.baseDrawnRate), 0, 'baseDrawnRate');
    assertEq(uint256(items[3].irData.rateGrowthBeforeOptimal), 0, 'rateGrowthBeforeOptimal');
    assertEq(uint256(items[3].irData.rateGrowthAfterOptimal), 0, 'rateGrowthAfterOptimal');
    assertEq(
      address(items[4].hubConfigurator),
      address(AaveV4Base.HUB_CONFIGURATOR),
      'hubConfigurator'
    );
    assertEq(items[4].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[4].underlying, proposal.NOWC(), 'underlying');
    assertEq(
      abi.encode(items[4].tokenization),
      abi.encode(V4EngineDefaults.noTokenization()),
      'tokenization'
    );
    assertEq(items[4].feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver');
    assertEq(items[4].liquidityFee, 0, 'liquidityFee');
    assertEq(
      items[4].irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy'
    );
    assertEq(
      uint256(items[4].irData.optimalUsageRatio),
      V4EngineDefaults.MAX_OPTIMAL_USAGE_RATIO,
      'optimalUsageRatio'
    );
    assertEq(uint256(items[4].irData.baseDrawnRate), 0, 'baseDrawnRate');
    assertEq(uint256(items[4].irData.rateGrowthBeforeOptimal), 0, 'rateGrowthBeforeOptimal');
    assertEq(uint256(items[4].irData.rateGrowthAfterOptimal), 0, 'rateGrowthAfterOptimal');
    assertEq(
      address(items[5].hubConfigurator),
      address(AaveV4Base.HUB_CONFIGURATOR),
      'hubConfigurator'
    );
    assertEq(items[5].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[5].underlying, proposal.MSTRC(), 'underlying');
    assertEq(
      abi.encode(items[5].tokenization),
      abi.encode(V4EngineDefaults.noTokenization()),
      'tokenization'
    );
    assertEq(items[5].feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver');
    assertEq(items[5].liquidityFee, 0, 'liquidityFee');
    assertEq(
      items[5].irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy'
    );
    assertEq(
      uint256(items[5].irData.optimalUsageRatio),
      V4EngineDefaults.MAX_OPTIMAL_USAGE_RATIO,
      'optimalUsageRatio'
    );
    assertEq(uint256(items[5].irData.baseDrawnRate), 0, 'baseDrawnRate');
    assertEq(uint256(items[5].irData.rateGrowthBeforeOptimal), 0, 'rateGrowthBeforeOptimal');
    assertEq(uint256(items[5].irData.rateGrowthAfterOptimal), 0, 'rateGrowthAfterOptimal');
    assertEq(
      address(items[6].hubConfigurator),
      address(AaveV4Base.HUB_CONFIGURATOR),
      'hubConfigurator'
    );
    assertEq(items[6].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[6].underlying, proposal.ANTC(), 'underlying');
    assertEq(
      abi.encode(items[6].tokenization),
      abi.encode(V4EngineDefaults.noTokenization()),
      'tokenization'
    );
    assertEq(items[6].feeReceiver, address(AaveV4Base.TREASURY_SPOKE), 'feeReceiver');
    assertEq(items[6].liquidityFee, 0, 'liquidityFee');
    assertEq(
      items[6].irStrategy,
      address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      'irStrategy'
    );
    assertEq(
      uint256(items[6].irData.optimalUsageRatio),
      V4EngineDefaults.MAX_OPTIMAL_USAGE_RATIO,
      'optimalUsageRatio'
    );
    assertEq(uint256(items[6].irData.baseDrawnRate), 0, 'baseDrawnRate');
    assertEq(uint256(items[6].irData.rateGrowthBeforeOptimal), 0, 'rateGrowthBeforeOptimal');
    assertEq(uint256(items[6].irData.rateGrowthAfterOptimal), 0, 'rateGrowthAfterOptimal');
  }

  function test_spokeReserveListingsInput() public view {
    IConfigEngine.ReserveListing[] memory items = proposal.spokeReserveListings();
    assertEq(items.length, 7, 'length');
    assertEq(
      address(items[0].spokeConfigurator),
      address(AaveV4Base.SPOKE_CONFIGURATOR),
      'spokeConfigurator'
    );
    assertEq(items[0].spoke, address(AaveV4BaseSpokes.MAG7_SPOKE), 'spoke');
    assertEq(items[0].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[0].underlying, proposal.NFLXC(), 'underlying');
    assertEq(items[0].priceSource, proposal.MAG7_SPOKE_NFLXC_PRICE_FEED(), 'priceSource');
    assertEq(uint256(items[0].config.collateralRisk), 0, 'collateralRisk');
    assertEq(items[0].config.paused, false, 'paused');
    assertEq(items[0].config.frozen, false, 'frozen');
    assertEq(items[0].config.borrowable, false, 'borrowable');
    assertEq(items[0].config.receiveSharesEnabled, true, 'receiveSharesEnabled');
    assertEq(
      uint256(items[0].dynamicConfig.collateralFactor),
      NFLXC_COLLATERAL_FACTOR,
      'collateralFactor'
    );
    assertEq(
      uint256(items[0].dynamicConfig.maxLiquidationBonus),
      MAX_LIQUIDATION_BONUS,
      'maxLiquidationBonus'
    );
    assertEq(uint256(items[0].dynamicConfig.liquidationFee), LIQUIDATION_FEE, 'liquidationFee');
    assertEq(
      address(items[1].spokeConfigurator),
      address(AaveV4Base.SPOKE_CONFIGURATOR),
      'spokeConfigurator'
    );
    assertEq(items[1].spoke, address(AaveV4BaseSpokes.MAG7_SPOKE), 'spoke');
    assertEq(items[1].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[1].underlying, proposal.ORCLC(), 'underlying');
    assertEq(items[1].priceSource, proposal.MAG7_SPOKE_ORCLC_PRICE_FEED(), 'priceSource');
    assertEq(uint256(items[1].config.collateralRisk), 0, 'collateralRisk');
    assertEq(items[1].config.paused, false, 'paused');
    assertEq(items[1].config.frozen, false, 'frozen');
    assertEq(items[1].config.borrowable, false, 'borrowable');
    assertEq(items[1].config.receiveSharesEnabled, true, 'receiveSharesEnabled');
    assertEq(
      uint256(items[1].dynamicConfig.collateralFactor),
      ORCLC_COLLATERAL_FACTOR,
      'collateralFactor'
    );
    assertEq(
      uint256(items[1].dynamicConfig.maxLiquidationBonus),
      MAX_LIQUIDATION_BONUS,
      'maxLiquidationBonus'
    );
    assertEq(uint256(items[1].dynamicConfig.liquidationFee), LIQUIDATION_FEE, 'liquidationFee');
    assertEq(
      address(items[2].spokeConfigurator),
      address(AaveV4Base.SPOKE_CONFIGURATOR),
      'spokeConfigurator'
    );
    assertEq(items[2].spoke, address(AaveV4BaseSpokes.MAG7_SPOKE), 'spoke');
    assertEq(items[2].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[2].underlying, proposal.PLTRC(), 'underlying');
    assertEq(items[2].priceSource, proposal.MAG7_SPOKE_PLTRC_PRICE_FEED(), 'priceSource');
    assertEq(uint256(items[2].config.collateralRisk), 0, 'collateralRisk');
    assertEq(items[2].config.paused, false, 'paused');
    assertEq(items[2].config.frozen, false, 'frozen');
    assertEq(items[2].config.borrowable, false, 'borrowable');
    assertEq(items[2].config.receiveSharesEnabled, true, 'receiveSharesEnabled');
    assertEq(
      uint256(items[2].dynamicConfig.collateralFactor),
      PLTRC_COLLATERAL_FACTOR,
      'collateralFactor'
    );
    assertEq(
      uint256(items[2].dynamicConfig.maxLiquidationBonus),
      MAX_LIQUIDATION_BONUS,
      'maxLiquidationBonus'
    );
    assertEq(uint256(items[2].dynamicConfig.liquidationFee), LIQUIDATION_FEE, 'liquidationFee');
    assertEq(
      address(items[3].spokeConfigurator),
      address(AaveV4Base.SPOKE_CONFIGURATOR),
      'spokeConfigurator'
    );
    assertEq(items[3].spoke, address(AaveV4BaseSpokes.MAG7_SPOKE), 'spoke');
    assertEq(items[3].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[3].underlying, proposal.AMDC(), 'underlying');
    assertEq(items[3].priceSource, proposal.MAG7_SPOKE_AMDC_PRICE_FEED(), 'priceSource');
    assertEq(uint256(items[3].config.collateralRisk), 0, 'collateralRisk');
    assertEq(items[3].config.paused, false, 'paused');
    assertEq(items[3].config.frozen, false, 'frozen');
    assertEq(items[3].config.borrowable, false, 'borrowable');
    assertEq(items[3].config.receiveSharesEnabled, true, 'receiveSharesEnabled');
    assertEq(
      uint256(items[3].dynamicConfig.collateralFactor),
      AMDC_COLLATERAL_FACTOR,
      'collateralFactor'
    );
    assertEq(
      uint256(items[3].dynamicConfig.maxLiquidationBonus),
      MAX_LIQUIDATION_BONUS,
      'maxLiquidationBonus'
    );
    assertEq(uint256(items[3].dynamicConfig.liquidationFee), LIQUIDATION_FEE, 'liquidationFee');
    assertEq(
      address(items[4].spokeConfigurator),
      address(AaveV4Base.SPOKE_CONFIGURATOR),
      'spokeConfigurator'
    );
    assertEq(items[4].spoke, address(AaveV4BaseSpokes.MAG7_SPOKE), 'spoke');
    assertEq(items[4].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[4].underlying, proposal.NOWC(), 'underlying');
    assertEq(items[4].priceSource, proposal.MAG7_SPOKE_NOWC_PRICE_FEED(), 'priceSource');
    assertEq(uint256(items[4].config.collateralRisk), 0, 'collateralRisk');
    assertEq(items[4].config.paused, false, 'paused');
    assertEq(items[4].config.frozen, false, 'frozen');
    assertEq(items[4].config.borrowable, false, 'borrowable');
    assertEq(items[4].config.receiveSharesEnabled, true, 'receiveSharesEnabled');
    assertEq(
      uint256(items[4].dynamicConfig.collateralFactor),
      NOWC_COLLATERAL_FACTOR,
      'collateralFactor'
    );
    assertEq(
      uint256(items[4].dynamicConfig.maxLiquidationBonus),
      MAX_LIQUIDATION_BONUS,
      'maxLiquidationBonus'
    );
    assertEq(uint256(items[4].dynamicConfig.liquidationFee), LIQUIDATION_FEE, 'liquidationFee');
    assertEq(
      address(items[5].spokeConfigurator),
      address(AaveV4Base.SPOKE_CONFIGURATOR),
      'spokeConfigurator'
    );
    assertEq(items[5].spoke, address(AaveV4BaseSpokes.MAG7_SPOKE), 'spoke');
    assertEq(items[5].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[5].underlying, proposal.MSTRC(), 'underlying');
    assertEq(items[5].priceSource, proposal.MAG7_SPOKE_MSTRC_PRICE_FEED(), 'priceSource');
    assertEq(uint256(items[5].config.collateralRisk), MSTRC_COLLATERAL_RISK, 'collateralRisk');
    assertEq(items[5].config.paused, false, 'paused');
    assertEq(items[5].config.frozen, false, 'frozen');
    assertEq(items[5].config.borrowable, false, 'borrowable');
    assertEq(items[5].config.receiveSharesEnabled, true, 'receiveSharesEnabled');
    assertEq(
      uint256(items[5].dynamicConfig.collateralFactor),
      MSTRC_COLLATERAL_FACTOR,
      'collateralFactor'
    );
    assertEq(
      uint256(items[5].dynamicConfig.maxLiquidationBonus),
      MSTRC_MAX_LIQUIDATION_BONUS,
      'maxLiquidationBonus'
    );
    assertEq(uint256(items[5].dynamicConfig.liquidationFee), LIQUIDATION_FEE, 'liquidationFee');
    assertEq(
      address(items[6].spokeConfigurator),
      address(AaveV4Base.SPOKE_CONFIGURATOR),
      'spokeConfigurator'
    );
    assertEq(items[6].spoke, address(AaveV4BaseSpokes.MAG7_SPOKE), 'spoke');
    assertEq(items[6].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[6].underlying, proposal.ANTC(), 'underlying');
    assertEq(items[6].priceSource, proposal.MAG7_SPOKE_ANTC_PRICE_FEED(), 'priceSource');
    assertEq(uint256(items[6].config.collateralRisk), ANTC_COLLATERAL_RISK, 'collateralRisk');
    assertEq(items[6].config.paused, false, 'paused');
    assertEq(items[6].config.frozen, false, 'frozen');
    assertEq(items[6].config.borrowable, false, 'borrowable');
    assertEq(items[6].config.receiveSharesEnabled, true, 'receiveSharesEnabled');
    assertEq(
      uint256(items[6].dynamicConfig.collateralFactor),
      ANTC_COLLATERAL_FACTOR,
      'collateralFactor'
    );
    assertEq(
      uint256(items[6].dynamicConfig.maxLiquidationBonus),
      ANTC_MAX_LIQUIDATION_BONUS,
      'maxLiquidationBonus'
    );
    assertEq(uint256(items[6].dynamicConfig.liquidationFee), LIQUIDATION_FEE, 'liquidationFee');
  }

  function test_hubSpokeToAssetsAdditionsInput() public view {
    IConfigEngine.SpokeToAssetsAddition[] memory items = proposal.hubSpokeToAssetsAdditions();
    assertEq(items.length, 1, 'length');
    assertEq(
      address(items[0].hubConfigurator),
      address(AaveV4Base.HUB_CONFIGURATOR),
      'hubConfigurator'
    );
    assertEq(items[0].hub, address(AaveV4BaseHubs.EQUITIES_HUB), 'hub');
    assertEq(items[0].spoke, address(AaveV4BaseSpokes.MAG7_SPOKE), 'spoke');
    assertEq(items[0].assets.length, 7, 'assets length');
    assertEq(items[0].assets[0].underlying, proposal.NFLXC(), 'underlying');
    assertEq(uint256(items[0].assets[0].config.addCap), NFLXC_ADD_CAP, 'addCap');
    assertEq(uint256(items[0].assets[0].config.drawCap), 0, 'drawCap');
    assertEq(uint256(items[0].assets[0].config.riskPremiumThreshold), 0, 'riskPremiumThreshold');
    assertEq(items[0].assets[0].config.active, true, 'active');
    assertEq(items[0].assets[0].config.halted, false, 'halted');
    assertEq(items[0].assets[1].underlying, proposal.ORCLC(), 'underlying');
    assertEq(uint256(items[0].assets[1].config.addCap), ORCLC_ADD_CAP, 'addCap');
    assertEq(uint256(items[0].assets[1].config.drawCap), 0, 'drawCap');
    assertEq(uint256(items[0].assets[1].config.riskPremiumThreshold), 0, 'riskPremiumThreshold');
    assertEq(items[0].assets[1].config.active, true, 'active');
    assertEq(items[0].assets[1].config.halted, false, 'halted');
    assertEq(items[0].assets[2].underlying, proposal.PLTRC(), 'underlying');
    assertEq(uint256(items[0].assets[2].config.addCap), PLTRC_ADD_CAP, 'addCap');
    assertEq(uint256(items[0].assets[2].config.drawCap), 0, 'drawCap');
    assertEq(uint256(items[0].assets[2].config.riskPremiumThreshold), 0, 'riskPremiumThreshold');
    assertEq(items[0].assets[2].config.active, true, 'active');
    assertEq(items[0].assets[2].config.halted, false, 'halted');
    assertEq(items[0].assets[3].underlying, proposal.AMDC(), 'underlying');
    assertEq(uint256(items[0].assets[3].config.addCap), AMDC_ADD_CAP, 'addCap');
    assertEq(uint256(items[0].assets[3].config.drawCap), 0, 'drawCap');
    assertEq(uint256(items[0].assets[3].config.riskPremiumThreshold), 0, 'riskPremiumThreshold');
    assertEq(items[0].assets[3].config.active, true, 'active');
    assertEq(items[0].assets[3].config.halted, false, 'halted');
    assertEq(items[0].assets[4].underlying, proposal.NOWC(), 'underlying');
    assertEq(uint256(items[0].assets[4].config.addCap), NOWC_ADD_CAP, 'addCap');
    assertEq(uint256(items[0].assets[4].config.drawCap), 0, 'drawCap');
    assertEq(uint256(items[0].assets[4].config.riskPremiumThreshold), 0, 'riskPremiumThreshold');
    assertEq(items[0].assets[4].config.active, true, 'active');
    assertEq(items[0].assets[4].config.halted, false, 'halted');
    assertEq(items[0].assets[5].underlying, proposal.MSTRC(), 'underlying');
    assertEq(uint256(items[0].assets[5].config.addCap), MSTRC_ADD_CAP, 'addCap');
    assertEq(uint256(items[0].assets[5].config.drawCap), 0, 'drawCap');
    assertEq(uint256(items[0].assets[5].config.riskPremiumThreshold), 0, 'riskPremiumThreshold');
    assertEq(items[0].assets[5].config.active, true, 'active');
    assertEq(items[0].assets[5].config.halted, false, 'halted');
    assertEq(items[0].assets[6].underlying, proposal.ANTC(), 'underlying');
    assertEq(uint256(items[0].assets[6].config.addCap), ANTC_ADD_CAP, 'addCap');
    assertEq(uint256(items[0].assets[6].config.drawCap), 0, 'drawCap');
    assertEq(uint256(items[0].assets[6].config.riskPremiumThreshold), 0, 'riskPremiumThreshold');
    assertEq(items[0].assets[6].config.active, true, 'active');
    assertEq(items[0].assets[6].config.halted, false, 'halted');
  }

  function _listings() internal pure returns (Listing[] memory) {
    Listing[] memory listings = new Listing[](NEW_COUNT);
    listings[0] = Listing({
      symbol: 'NFLXc',
      name: 'Netflix Inc',
      underlying: NFLXC,
      priceFeed: NFLXC_PRICE_FEED,
      priceFeedDescription: 'Coinbase NFLX / USD',
      collateralFactor: NFLXC_COLLATERAL_FACTOR,
      addCap: NFLXC_ADD_CAP
    });
    listings[1] = Listing({
      symbol: 'ORCLc',
      name: 'Oracle Corporation',
      underlying: ORCLC,
      priceFeed: ORCLC_PRICE_FEED,
      priceFeedDescription: 'Coinbase ORCL / USD',
      collateralFactor: ORCLC_COLLATERAL_FACTOR,
      addCap: ORCLC_ADD_CAP
    });
    listings[2] = Listing({
      symbol: 'PLTRc',
      name: 'Palantir Technologies Inc.',
      underlying: PLTRC,
      priceFeed: PLTRC_PRICE_FEED,
      priceFeedDescription: 'Coinbase PLTR / USD',
      collateralFactor: PLTRC_COLLATERAL_FACTOR,
      addCap: PLTRC_ADD_CAP
    });
    listings[3] = Listing({
      symbol: 'AMDc',
      name: 'Advanced Micro Devices, Inc.',
      underlying: AMDC,
      priceFeed: AMDC_PRICE_FEED,
      priceFeedDescription: 'Coinbase AMD / USD',
      collateralFactor: AMDC_COLLATERAL_FACTOR,
      addCap: AMDC_ADD_CAP
    });
    listings[4] = Listing({
      symbol: 'NOWc',
      name: 'ServiceNow, Inc.',
      underlying: NOWC,
      priceFeed: NOWC_PRICE_FEED,
      priceFeedDescription: 'Coinbase NOW / USD',
      collateralFactor: NOWC_COLLATERAL_FACTOR,
      addCap: NOWC_ADD_CAP
    });
    listings[5] = Listing({
      symbol: 'MSTRc',
      name: 'Strategy Inc.',
      underlying: MSTRC,
      priceFeed: MSTRC_PRICE_FEED,
      priceFeedDescription: 'Coinbase MSTR',
      collateralFactor: MSTRC_COLLATERAL_FACTOR,
      addCap: MSTRC_ADD_CAP
    });
    listings[6] = Listing({
      symbol: 'ANTc',
      name: 'Anthropic, PBC',
      underlying: ANTC,
      priceFeed: ANTC_PRICE_FEED,
      priceFeedDescription: 'Coinbase ANT / USD',
      collateralFactor: ANTC_COLLATERAL_FACTOR,
      addCap: ANTC_ADD_CAP
    });
    return listings;
  }

  function _reserveId(address underlying) internal view returns (uint256) {
    return SPOKE.getReserveId(address(HUB), HUB.getAssetId(underlying));
  }

  /// @dev static and dynamic config of a reserve with its price source
  function _reserveHash(uint256 reserveId) internal view returns (bytes32) {
    ISpoke.Reserve memory reserve = SPOKE.getReserve(reserveId);
    return
      keccak256(
        abi.encode(
          reserve,
          SPOKE.getReserveConfig(reserveId),
          SPOKE.getDynamicReserveConfig(reserveId, reserve.dynamicConfigKey),
          IAaveOracle(SPOKE.ORACLE()).getReserveSource(reserveId)
        )
      );
  }

  /// @dev hub config and interest rate data of an asset with its registration on the Mag-7 Spoke
  function _assetHash(uint256 assetId) internal view returns (bytes32) {
    IHub.AssetConfig memory cfg = HUB.getAssetConfig(assetId);
    return
      keccak256(
        abi.encode(
          cfg,
          IAssetInterestRateStrategy(cfg.irStrategy).getInterestRateData(assetId),
          HUB.getAssetDrawnRate(assetId),
          HUB.getSpokeCount(assetId),
          HUB.getSpokeConfig(assetId, address(SPOKE))
        )
      );
  }
}
