// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IERC4626} from 'openzeppelin-contracts/contracts/interfaces/IERC4626.sol';
import {SafeERC20} from 'openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol';
import {IPriceOracleGetter} from 'aave-v3-origin/contracts/interfaces/IPriceOracleGetter.sol';
import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {AaveV4EthereumAssets, AaveV4EthereumHubs, AaveV4EthereumTokenizationSpokes} from 'aave-address-book/AaveV4Ethereum.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {GhoEthereum} from 'aave-address-book/GhoEthereum.sol';
import {ProtocolV4TestBaseEthereum} from 'aave-helpers/src/v4-protocol-test/ProtocolV4TestBaseEthereum.sol';
import {Ownable} from 'openzeppelin-contracts/contracts/access/Ownable.sol';
import {ProxyHelpers} from 'aave-v3-origin-tests/utils/ProxyHelpers.sol';
import {IHub} from 'aave-v4/hub/interfaces/IHub.sol';
import {IFixedPriceStrategy4626} from 'src/interfaces/IFixedPriceStrategy4626.sol';
import {IGhoReserve} from 'src/interfaces/IGhoReserve.sol';
import {IGsm} from 'src/interfaces/IGsm.sol';
import {IGsmFeeStrategy} from 'src/interfaces/IGsmFeeStrategy.sol';
import {IGsmRegistry} from 'src/interfaces/IGsmRegistry.sol';
import {IGsmSteward} from 'src/interfaces/IGsmSteward.sol';
import {IOracleSwapFreezer} from 'src/interfaces/IOracleSwapFreezer.sol';

import {AaveV4Ethereum_LaunchUsdcGsm_20261204} from './AaveV4Ethereum_LaunchUsdcGsm_20261204.sol';

/**
 * @dev Test for AaveV4Ethereum_LaunchUsdcGsm_20261204
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261204_AaveV4Ethereum_LaunchUsdcGsm/AaveV4Ethereum_LaunchUsdcGsm_20261204.t.sol -vv
 */
contract AaveV4Ethereum_LaunchUsdcGsm_20261204_Test is ProtocolV4TestBaseEthereum {
  using SafeERC20 for IERC20;

  // Expected values, as absolute numbers, to cross-check the proposal constants
  uint256 internal constant ADD_CAP_BEFORE = 4_000_000; // 4M USDC, whole tokens
  uint256 internal constant ADD_CAP_AFTER = 13_000_000; // 13M USDC, whole tokens
  uint256 internal constant EXPOSURE_CAP_AFTER = 10_000_000e6; // 10M waCoreUSDC
  uint256 internal constant RESERVE_LIMIT_AFTER = 12_000_000e18; // 12M GHO
  // Fee strategy of the current USDC GSM (0% mint, 0.15% redemption).
  address internal constant USDC_FEE_STRATEGY = 0xfDB0090A92d20EE39d82ac680477b1F58f0A23dE;

  AaveV4Ethereum_LaunchUsdcGsm_20261204 internal proposal;

  IGhoReserve internal constant GHO_RESERVE = IGhoReserve(GhoEthereum.GHO_RESERVE);
  IERC20 internal constant GHO = IERC20(GhoEthereum.GHO_TOKEN);
  address internal constant COLLECTOR = address(AaveV3Ethereum.COLLECTOR);
  address internal constant EXECUTOR = GovernanceV3Ethereum.EXECUTOR_LVL_1;
  address internal constant WA_CORE_USDC =
    address(AaveV4EthereumTokenizationSpokes.CORE_USDC_TOKENIZATION_SPOKE);
  IHub internal constant CORE_HUB = IHub(address(AaveV4EthereumHubs.CORE_HUB));

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26600795);
    proposal = new AaveV4Ethereum_LaunchUsdcGsm_20261204();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest('AaveV4Ethereum_LaunchUsdcGsm_20261204', address(proposal));
  }

  /// --- Hub spoke config update ---

  function test_coreUsdcTokenizationSpokeAddCap() public {
    uint256 assetId = CORE_HUB.getAssetId(AaveV4EthereumAssets.USDC_UNDERLYING);
    IHub.SpokeConfig memory configBefore = CORE_HUB.getSpokeConfig(assetId, WA_CORE_USDC);
    uint256 newAddCap = proposal.CORE_USDC_TOKENIZATION_SPOKE_ADD_CAP();
    assertEq(uint256(configBefore.addCap), ADD_CAP_BEFORE, 'unexpected add cap before');

    executePayload(vm, address(proposal));

    IHub.SpokeConfig memory configAfter = CORE_HUB.getSpokeConfig(assetId, WA_CORE_USDC);
    assertEq(uint256(configAfter.addCap), newAddCap, 'add cap differs from proposal value');
    assertEq(uint256(configAfter.addCap), ADD_CAP_AFTER, 'add cap differs from expected value');
    assertEq(configAfter.drawCap, configBefore.drawCap, 'draw cap changed');
    assertEq(
      configAfter.riskPremiumThreshold,
      configBefore.riskPremiumThreshold,
      'risk premium threshold changed'
    );
    assertEq(configAfter.active, configBefore.active, 'active flag changed');
    assertEq(configAfter.halted, configBefore.halted, 'halted flag changed');
  }

  function test_depositAboveOldAddCap_USDC() public {
    uint256 assetId = CORE_HUB.getAssetId(AaveV4EthereumAssets.USDC_UNDERLYING);
    uint256 oldAddCapAmount = uint256(CORE_HUB.getSpokeConfig(assetId, WA_CORE_USDC).addCap) *
      10 ** IERC4626(WA_CORE_USDC).decimals();
    // Deposit above the old add cap, regardless of what the spoke already holds
    uint256 amount = oldAddCapAmount + IERC4626(WA_CORE_USDC).totalAssets();
    assertLt(IERC4626(WA_CORE_USDC).maxDeposit(address(this)), amount, 'deposit fits before');

    executePayload(vm, address(proposal));

    assertGe(
      IERC4626(WA_CORE_USDC).maxDeposit(address(this)),
      amount,
      'deposit does not fit after'
    );
    deal(AaveV4EthereumAssets.USDC_UNDERLYING, address(this), amount);
    IERC20(AaveV4EthereumAssets.USDC_UNDERLYING).forceApprove(WA_CORE_USDC, amount);
    uint256 expectedShares = IERC4626(WA_CORE_USDC).previewDeposit(amount);
    uint256 shares = IERC4626(WA_CORE_USDC).deposit(amount, address(this));
    assertEq(shares, expectedShares, 'wrong shares minted');
    assertEq(IERC20(WA_CORE_USDC).balanceOf(address(this)), shares, 'shares not received');
  }

  /// --- Grant access to new GSM ---

  function test_newGsmRegisteredInGhoReserve() public {
    assertFalse(GHO_RESERVE.isEntity(proposal.NEW_GSM_USDC()), 'USDC GSM entity before');
    assertEq(GHO_RESERVE.getLimit(proposal.NEW_GSM_USDC()), 0, 'USDC GSM limit before');
    uint256 totalEntitiesBefore = GHO_RESERVE.totalEntities();

    executePayload(vm, address(proposal));

    assertTrue(GHO_RESERVE.isEntity(proposal.NEW_GSM_USDC()), 'USDC GSM not an entity');
    assertEq(GHO_RESERVE.totalEntities(), totalEntitiesBefore + 1, 'wrong total entities');
    assertEq(
      GHO_RESERVE.getLimit(proposal.NEW_GSM_USDC()),
      proposal.RESERVE_LIMIT_GSM_USDC(),
      'USDC GSM limit differs from proposal value'
    );
    assertEq(
      GHO_RESERVE.getLimit(proposal.NEW_GSM_USDC()),
      RESERVE_LIMIT_AFTER,
      'USDC GSM limit differs from expected value'
    );
  }

  function test_newGsmInRegistry() public {
    assertFalse(_isInRegistry(proposal.NEW_GSM_USDC()), 'USDC GSM in registry before');
    IGsmRegistry registry = IGsmRegistry(GhoEthereum.GSM_REGISTRY);
    uint256 lengthBefore = registry.getGsmListLength();

    executePayload(vm, address(proposal));

    assertTrue(_isInRegistry(proposal.NEW_GSM_USDC()), 'USDC GSM not in registry');
    assertEq(registry.getGsmListLength(), lengthBefore + 1, 'wrong registry length');
  }

  function test_newGsmRoles_USDC() public {
    IGsm gsm = IGsm(proposal.NEW_GSM_USDC());
    address freezer = proposal.NEW_USDC_ORACLE_SWAP_FREEZER();
    assertFalse(gsm.hasRole(gsm.SWAP_FREEZER_ROLE(), freezer), 'freezer role before');
    assertFalse(gsm.hasRole(gsm.SWAP_FREEZER_ROLE(), EXECUTOR), 'executor freezer role before');
    assertFalse(
      gsm.hasRole(gsm.CONFIGURATOR_ROLE(), GhoEthereum.GHO_GSM_STEWARD),
      'steward role before'
    );

    executePayload(vm, address(proposal));

    assertTrue(gsm.hasRole(bytes32(0), EXECUTOR), 'executor is not admin');
    assertTrue(gsm.hasRole(gsm.CONFIGURATOR_ROLE(), EXECUTOR), 'executor is not configurator');
    assertTrue(gsm.hasRole(gsm.SWAP_FREEZER_ROLE(), EXECUTOR), 'executor is not swap freezer');
    assertTrue(gsm.hasRole(gsm.SWAP_FREEZER_ROLE(), freezer), 'freezer is not swap freezer');
    assertTrue(
      gsm.hasRole(gsm.CONFIGURATOR_ROLE(), GhoEthereum.GHO_GSM_STEWARD),
      'steward is not configurator'
    );
    assertFalse(gsm.hasRole(gsm.LIQUIDATOR_ROLE(), EXECUTOR), 'executor is liquidator');
    assertFalse(gsm.hasRole(gsm.TOKEN_RESCUER_ROLE(), EXECUTOR), 'executor is token rescuer');
  }

  function test_newGsmConfig_USDC() public {
    IGsm gsm = IGsm(proposal.NEW_GSM_USDC());
    assertEq(gsm.getExposureCap(), 0, 'exposure cap before');
    assertEq(GHO_RESERVE.getLimit(address(gsm)), 0, 'reserve limit before');
    assertEq(gsm.getFeeStrategy(), address(0), 'fee strategy before');

    executePayload(vm, address(proposal));

    assertEq(
      gsm.getExposureCap(),
      proposal.EXPOSURE_CAP_GSM_USDC(),
      'cap differs from proposal value'
    );
    assertEq(
      GHO_RESERVE.getLimit(address(gsm)),
      proposal.RESERVE_LIMIT_GSM_USDC(),
      'limit differs from proposal value'
    );

    assertEq(gsm.getExposureCap(), EXPOSURE_CAP_AFTER, 'cap differs from expected value');
    assertEq(
      GHO_RESERVE.getLimit(address(gsm)),
      RESERVE_LIMIT_AFTER,
      'limit differs from expected value'
    );

    assertEq(gsm.UNDERLYING_ASSET(), WA_CORE_USDC, 'wrong underlying asset');
    assertEq(gsm.GHO_TOKEN(), address(GHO), 'wrong GHO token');
    assertEq(gsm.getGhoReserve(), address(GHO_RESERVE), 'wrong GHO reserve');
    assertEq(gsm.getGhoTreasury(), COLLECTOR, 'wrong GHO treasury');
    assertFalse(gsm.getIsFrozen(), 'GSM frozen');
    assertFalse(gsm.getIsSeized(), 'GSM seized');

    IGsmFeeStrategy feeStrategy = IGsmFeeStrategy(gsm.getFeeStrategy());
    assertEq(feeStrategy.getSellFee(1e4), 0, 'wrong sell fee'); // 0.00%
    assertEq(feeStrategy.getBuyFee(1e4), 0.0015e4, 'wrong buy fee'); // 0.15%

    // Price Strategy: 1:1 against the ERC-4626 share value
    IFixedPriceStrategy4626 priceStrategy = IFixedPriceStrategy4626(gsm.PRICE_STRATEGY());
    assertEq(
      priceStrategy.getAssetPriceInGho(1e6, true),
      IERC4626(WA_CORE_USDC).previewMint(1e6) * 1e12,
      'wrong asset price in GHO (round up)'
    );
    assertEq(
      priceStrategy.getAssetPriceInGho(1e6, false),
      IERC4626(WA_CORE_USDC).convertToAssets(1e6) * 1e12,
      'wrong asset price in GHO (round down)'
    );
    assertEq(
      priceStrategy.getGhoPriceInAsset(1 ether, true),
      IERC4626(WA_CORE_USDC).previewWithdraw(1e6),
      'wrong GHO price in asset (round up)'
    );
    assertEq(
      priceStrategy.getGhoPriceInAsset(1 ether, false),
      IERC4626(WA_CORE_USDC).convertToShares(1e6),
      'wrong GHO price in asset (round down)'
    );

    IOracleSwapFreezer freezer = IOracleSwapFreezer(proposal.NEW_USDC_ORACLE_SWAP_FREEZER());
    assertEq(freezer.GSM(), address(gsm), 'wrong freezer GSM');
    assertEq(
      freezer.ADDRESS_PROVIDER(),
      address(AaveV3Ethereum.POOL_ADDRESSES_PROVIDER),
      'wrong freezer address provider'
    );
    assertTrue(freezer.getCanUnfreeze(), 'freezer cannot unfreeze');
    (uint256 lowerBound, uint256 upperBound) = freezer.getFreezeBound();
    assertEq(lowerBound, 0.99e8, 'wrong freeze lower bound');
    assertEq(upperBound, 1.01e8, 'wrong freeze upper bound');
    (lowerBound, upperBound) = freezer.getUnfreezeBound();
    assertEq(lowerBound, 0.995e8, 'wrong unfreeze lower bound');
    assertEq(upperBound, 1.005e8, 'wrong unfreeze upper bound');
  }

  /// --- New GSM underlying ---

  function test_newGsmUnderlyingIsCoreUsdcTokenizationSpoke() public view {
    assertEq(
      IGsm(proposal.NEW_GSM_USDC()).UNDERLYING_ASSET(),
      address(AaveV4EthereumTokenizationSpokes.CORE_USDC_TOKENIZATION_SPOKE),
      'GSM underlying is not the Core USDC TokenizationSpoke'
    );
  }

  function test_coreUsdcTokenizationSpokeAssetIsUsdc() public view {
    assertEq(
      AaveV4EthereumTokenizationSpokes.CORE_USDC_TOKENIZATION_SPOKE.asset(),
      AaveV4EthereumAssets.USDC_UNDERLYING,
      'spoke asset is not USDC'
    );
  }

  function test_coreUsdcTokenizationSpokeHubIsCoreHub() public view {
    assertEq(
      AaveV4EthereumTokenizationSpokes.CORE_USDC_TOKENIZATION_SPOKE.hub(),
      address(AaveV4EthereumHubs.CORE_HUB),
      'spoke hub is not the Core Hub'
    );
    assertEq(
      AaveV4EthereumTokenizationSpokes.CORE_USDC_TOKENIZATION_SPOKE.assetId(),
      AaveV4EthereumHubs.CORE_HUB.getAssetId(AaveV4EthereumAssets.USDC_UNDERLYING),
      'spoke asset id is not USDC on the Core Hub'
    );
  }

  function test_newGsmProxyAdminOwnedByExecutor() public view {
    address proxyAdmin = ProxyHelpers.getInitializableAdminUpgradeabilityProxyAdmin(
      vm,
      proposal.NEW_GSM_USDC()
    );
    assertEq(Ownable(proxyAdmin).owner(), EXECUTOR, 'GSM ProxyAdmin not owned by Executor');
  }

  /// --- Update fee strategies ---

  function test_feeStrategyConstantIsCurrentUsdcGsmStrategy() public view {
    assertEq(
      proposal.FEE_STRATEGY_GSM_USDC(),
      IGsm(GhoEthereum.GSM_USDC).getFeeStrategy(),
      'fee strategy constant differs from current USDC GSM strategy'
    );
    assertEq(
      proposal.FEE_STRATEGY_GSM_USDC(),
      USDC_FEE_STRATEGY,
      'unexpected fee strategy constant'
    );
  }

  function test_newGsmReusesOldFeeStrategy() public {
    address usdcFeeStrategy = IGsm(GhoEthereum.GSM_USDC).getFeeStrategy();
    assertEq(usdcFeeStrategy, USDC_FEE_STRATEGY, 'unexpected current USDC GSM strategy');
    assertEq(IGsm(proposal.NEW_GSM_USDC()).getFeeStrategy(), address(0), 'USDC fee set before');

    executePayload(vm, address(proposal));

    assertEq(
      IGsm(proposal.NEW_GSM_USDC()).getFeeStrategy(),
      usdcFeeStrategy,
      'fee strategy differs from current USDC GSM strategy'
    );
    assertEq(
      IGsm(proposal.NEW_GSM_USDC()).getFeeStrategy(),
      USDC_FEE_STRATEGY,
      'fee strategy differs from expected address'
    );
  }

  function test_ghoSupplyAndReserveUnchanged() public {
    uint256 ghoSupplyBefore = GHO.totalSupply();
    uint256 reserveBalanceBefore = GHO.balanceOf(address(GHO_RESERVE));

    executePayload(vm, address(proposal));

    assertEq(GHO.totalSupply(), ghoSupplyBefore, 'GHO supply changed');
    assertEq(GHO.balanceOf(address(GHO_RESERVE)), reserveBalanceBefore, 'GhoReserve GHO changed');
  }

  /// --- New OracleSwapFreezer ---

  function test_oracleSwapFreezers_USDC() public {
    IGsm gsm = IGsm(proposal.NEW_GSM_USDC());
    IOracleSwapFreezer freezer = IOracleSwapFreezer(proposal.NEW_USDC_ORACLE_SWAP_FREEZER());
    (uint128 freezeLowerBound, ) = freezer.getFreezeBound();
    (uint128 unfreezeLowerBound, ) = freezer.getUnfreezeBound();
    _mockAssetPrice(AaveV3EthereumAssets.USDC_UNDERLYING, freezeLowerBound - 1);

    (bool canPerformUpkeep, ) = freezer.checkUpkeep('');
    assertFalse(canPerformUpkeep, 'freezer can act before execution');

    executePayload(vm, address(proposal));

    (canPerformUpkeep, ) = freezer.checkUpkeep('');
    assertTrue(canPerformUpkeep, 'freezer cannot freeze on depeg');
    freezer.performUpkeep('');
    assertTrue(gsm.getIsFrozen(), 'GSM not frozen on depeg');

    _mockAssetPrice(AaveV3EthereumAssets.USDC_UNDERLYING, unfreezeLowerBound + 1);
    (canPerformUpkeep, ) = freezer.checkUpkeep('');
    assertTrue(canPerformUpkeep, 'freezer cannot unfreeze on repeg');
    freezer.performUpkeep('');
    assertFalse(gsm.getIsFrozen(), 'GSM not unfrozen on repeg');
  }

  function test_oracleSwapFreezerUpperBound_USDC() public {
    IGsm gsm = IGsm(proposal.NEW_GSM_USDC());
    IOracleSwapFreezer freezer = IOracleSwapFreezer(proposal.NEW_USDC_ORACLE_SWAP_FREEZER());
    (, uint128 freezeUpperBound) = freezer.getFreezeBound();
    (, uint128 unfreezeUpperBound) = freezer.getUnfreezeBound();

    executePayload(vm, address(proposal));
    assertFalse(gsm.getIsFrozen(), 'GSM frozen before price move');

    _mockAssetPrice(AaveV3EthereumAssets.USDC_UNDERLYING, freezeUpperBound + 1);
    (bool canPerformUpkeep, ) = freezer.checkUpkeep('');
    assertTrue(canPerformUpkeep, 'freezer cannot freeze above upper bound');
    freezer.performUpkeep('');
    assertTrue(gsm.getIsFrozen(), 'GSM not frozen above upper bound');

    _mockAssetPrice(AaveV3EthereumAssets.USDC_UNDERLYING, unfreezeUpperBound - 1);
    (canPerformUpkeep, ) = freezer.checkUpkeep('');
    assertTrue(canPerformUpkeep, 'freezer cannot unfreeze inside unfreeze bounds');
    freezer.performUpkeep('');
    assertFalse(gsm.getIsFrozen(), 'GSM not unfrozen inside unfreeze bounds');
  }

  /// --- Existing USDC GSM untouched ---

  function test_oldGsmUntouched_USDC() public {
    IGsm gsm = IGsm(GhoEthereum.GSM_USDC);
    IERC20 stataUsdc = IERC20(AaveV3EthereumAssets.USDC_STATA_TOKEN);
    uint256 exposureCapBefore = gsm.getExposureCap();
    uint256 exposureBefore = gsm.getAvailableLiquidity();
    uint256 stataBefore = stataUsdc.balanceOf(address(gsm));
    uint256 usedBefore = GHO_RESERVE.getUsed(address(gsm));
    uint256 limitBefore = GHO_RESERVE.getLimit(address(gsm));
    uint256 feesBefore = gsm.getAccruedFees();
    address feeStrategyBefore = gsm.getFeeStrategy();
    assertEq(gsm.UNDERLYING_ASSET(), address(stataUsdc), 'unexpected GSM underlying');
    assertGt(exposureBefore, 0, 'GSM empty before');
    assertGt(exposureCapBefore, 0, 'GSM exposure cap zero before');
    assertFalse(gsm.getIsSeized(), 'GSM seized before');
    assertFalse(gsm.getIsFrozen(), 'GSM frozen before');

    executePayload(vm, address(proposal));

    assertFalse(gsm.getIsSeized(), 'GSM seized');
    assertFalse(gsm.getIsFrozen(), 'GSM frozen');
    assertEq(gsm.getExposureCap(), exposureCapBefore, 'GSM exposure cap changed');
    assertEq(gsm.getAvailableLiquidity(), exposureBefore, 'GSM exposure changed');
    assertEq(stataUsdc.balanceOf(address(gsm)), stataBefore, 'stataUSDC moved');
    assertEq(gsm.getAccruedFees(), feesBefore, 'GSM fees changed');
    assertEq(gsm.getFeeStrategy(), feeStrategyBefore, 'GSM fee strategy changed');
    assertTrue(GHO_RESERVE.isEntity(address(gsm)), 'GSM removed from reserve');
    assertEq(GHO_RESERVE.getUsed(address(gsm)), usedBefore, 'GSM used changed');
    assertEq(GHO_RESERVE.getLimit(address(gsm)), limitBefore, 'GSM limit changed');
    assertTrue(_isInRegistry(address(gsm)), 'GSM removed from registry');
  }

  function test_oldGsmRolesKept_USDC() public {
    IGsm gsm = IGsm(GhoEthereum.GSM_USDC);
    bytes32 swapFreezerRole = proposal.SWAP_FREEZER_ROLE();
    bytes32 configuratorRole = proposal.CONFIGURATOR_ROLE();

    executePayload(vm, address(proposal));

    assertTrue(gsm.hasRole(bytes32(0), EXECUTOR), 'executor admin revoked');
    assertTrue(
      gsm.hasRole(swapFreezerRole, GhoEthereum.GSM_USDC_ORACLE_SWAP_FREEZER),
      'freezer role revoked'
    );
    assertTrue(gsm.hasRole(swapFreezerRole, EXECUTOR), 'executor freezer role revoked');
    assertTrue(gsm.hasRole(configuratorRole, GhoEthereum.GHO_GSM_STEWARD), 'steward role revoked');
    assertTrue(gsm.hasRole(configuratorRole, EXECUTOR), 'executor configurator role revoked');
    assertFalse(gsm.hasRole(gsm.LIQUIDATOR_ROLE(), EXECUTOR), 'executor is liquidator');
  }

  /// --- Post-execution behaviour ---

  function test_oldGsmBothLanesOpen_USDC() public {
    _assertGsmOperational(
      IGsm(GhoEthereum.GSM_USDC),
      AaveV3EthereumAssets.USDC_UNDERLYING,
      100_000e6
    );
  }

  function test_newGsmOperational_USDC() public {
    _assertGsmOperational(
      IGsm(proposal.NEW_GSM_USDC()),
      AaveV4EthereumAssets.USDC_UNDERLYING,
      100_000e6
    );
  }

  /**
   * @dev The add cap must leave room for the GSM's full exposure on top of the spoke's existing
   * deposits, and the reserve limit must cover the GHO minted at full exposure. Mints exactly the
   * exposure cap in waCoreUSDC and sells it all to the new GSM: either limit being too low reverts.
   */
  function test_newGsmCanReachFullExposure_USDC() public {
    IGsm gsm = IGsm(proposal.NEW_GSM_USDC());
    uint256 shares = proposal.EXPOSURE_CAP_GSM_USDC();

    executePayload(vm, address(proposal));

    uint256 assets = IERC4626(WA_CORE_USDC).previewMint(shares);
    deal(AaveV4EthereumAssets.USDC_UNDERLYING, address(this), assets);
    IERC20(AaveV4EthereumAssets.USDC_UNDERLYING).forceApprove(WA_CORE_USDC, assets);
    IERC4626(WA_CORE_USDC).mint(shares, address(this));

    IERC20(WA_CORE_USDC).forceApprove(address(gsm), shares);
    (uint256 sharesSold, ) = gsm.sellAsset(shares, address(this));

    assertEq(sharesSold, shares, 'not all shares sold');
    assertEq(gsm.getAvailableLiquidity(), shares, 'GSM exposure not at cap');
    assertEq(gsm.getAvailableLiquidity(), EXPOSURE_CAP_AFTER, 'GSM exposure != expected cap');
    assertEq(gsm.getAvailableUnderlyingExposure(), 0, 'GSM exposure room left');
    assertLe(GHO_RESERVE.getUsed(address(gsm)), RESERVE_LIMIT_AFTER, 'GSM used above limit');
  }

  function test_newGsmYieldToCollector_USDC() public {
    IGsm gsm = IGsm(proposal.NEW_GSM_USDC());
    executePayload(vm, address(proposal));

    uint256 assets = 1_000_000e6;
    deal(AaveV4EthereumAssets.USDC_UNDERLYING, address(this), assets);
    IERC20(AaveV4EthereumAssets.USDC_UNDERLYING).forceApprove(WA_CORE_USDC, assets);
    uint256 shares = IERC4626(WA_CORE_USDC).deposit(assets, address(this));
    IERC20(WA_CORE_USDC).forceApprove(address(gsm), shares);
    gsm.sellAsset(shares, address(this));

    assertEq(gsm.getAccruedFees(), 0, 'fees accrued before warp');
    uint256 sharePriceBefore = IERC4626(WA_CORE_USDC).convertToAssets(1e6);
    uint256 usedBefore = GHO_RESERVE.getUsed(address(gsm));
    uint256 collectorBalanceBefore = GHO.balanceOf(COLLECTOR);

    vm.warp(block.timestamp + 30 days);
    assertGt(
      IERC4626(WA_CORE_USDC).convertToAssets(1e6),
      sharePriceBefore,
      'waCoreUSDC accrued no yield'
    );
    gsm.distributeFeesToTreasury();

    uint256 yield = GHO.balanceOf(COLLECTOR) - collectorBalanceBefore;
    assertGt(yield, 0, 'no yield sent to Collector');
    assertEq(gsm.getAccruedFees(), 0, 'accrued fees not distributed');
    assertEq(
      GHO_RESERVE.getUsed(address(gsm)),
      usedBefore + yield,
      'yield not drawn from GhoReserve'
    );
    assertLe(GHO_RESERVE.getUsed(address(gsm)), RESERVE_LIMIT_AFTER, 'GSM used above limit');
  }

  function test_ghoGsmStewardCanUpdateExposureCap_USDC() public {
    IGsm gsm = IGsm(proposal.NEW_GSM_USDC());

    executePayload(vm, address(proposal));

    uint128 newExposureCap = gsm.getExposureCap() + 1;
    vm.prank(GhoEthereum.RISK_COUNCIL);
    IGsmSteward(GhoEthereum.GHO_GSM_STEWARD).updateGsmExposureCap(address(gsm), newExposureCap);
    assertEq(gsm.getExposureCap(), newExposureCap, 'steward could not update exposure cap');
  }

  function test_ghoGsmStewardCanUpdateFees_USDC() public {
    IGsm gsm = IGsm(proposal.NEW_GSM_USDC());

    executePayload(vm, address(proposal));

    IGsmFeeStrategy feeStrategy = IGsmFeeStrategy(gsm.getFeeStrategy());
    uint256 buyFee = feeStrategy.getBuyFee(1e4);
    uint256 sellFee = feeStrategy.getSellFee(1e4);

    vm.prank(GhoEthereum.RISK_COUNCIL);
    IGsmSteward(GhoEthereum.GHO_GSM_STEWARD).updateGsmBuySellFees(
      address(gsm),
      buyFee + 1,
      sellFee
    );
    assertEq(
      IGsmFeeStrategy(gsm.getFeeStrategy()).getBuyFee(1e4),
      buyFee + 1,
      'steward could not update fees'
    );
  }

  function test_ghoGsmStewardCanUpdateOldGsmFees_USDC() public {
    IGsm oldGsm = IGsm(GhoEthereum.GSM_USDC);
    IGsm newGsm = IGsm(proposal.NEW_GSM_USDC());

    executePayload(vm, address(proposal));

    IGsmFeeStrategy oldFeeStrategy = IGsmFeeStrategy(oldGsm.getFeeStrategy());
    assertEq(oldFeeStrategy.getBuyFee(1e4), 0.0015e4, 'unexpected V3 redemption fee before');
    assertEq(oldFeeStrategy.getSellFee(1e4), 0, 'unexpected V3 mint fee before');

    // buy fee = redemption (GHO -> USDC), sell fee = mint (USDC -> GHO)
    vm.prank(GhoEthereum.RISK_COUNCIL);
    IGsmSteward(GhoEthereum.GHO_GSM_STEWARD).updateGsmBuySellFees(address(oldGsm), 14, 1);

    IGsmFeeStrategy newFeeStrategy = IGsmFeeStrategy(oldGsm.getFeeStrategy());
    assertEq(newFeeStrategy.getBuyFee(1e4), 0.0014e4, 'V3 redemption fee not 0.14%');
    assertEq(newFeeStrategy.getSellFee(1e4), 0.0001e4, 'V3 mint fee not 0.01%');

    // The new GSM keeps 0% mint / 0.15% redemption
    assertEq(newGsm.getFeeStrategy(), USDC_FEE_STRATEGY, 'new GSM fee strategy changed');
    assertEq(
      IGsmFeeStrategy(newGsm.getFeeStrategy()).getBuyFee(1e4),
      0.0015e4,
      'new GSM redemption fee changed'
    );
    assertEq(
      IGsmFeeStrategy(newGsm.getFeeStrategy()).getSellFee(1e4),
      0,
      'new GSM mint fee changed'
    );
  }

  /// --- Helpers ---

  function _assertGsmOperational(IGsm gsm, address asset, uint256 assetAmount) internal {
    executePayload(vm, address(proposal));

    address share = gsm.UNDERLYING_ASSET();
    deal(asset, address(this), assetAmount);
    IERC20(asset).forceApprove(share, assetAmount);
    uint256 shares = IERC4626(share).deposit(assetAmount, address(this));

    uint256 gsmSharesBefore = IERC20(share).balanceOf(address(gsm));
    uint256 usedBefore = GHO_RESERVE.getUsed(address(gsm));

    // Sell: shares in, GHO out at the share value minus the sell fee
    uint256 grossGho = IERC4626(share).previewRedeem(shares) * 1e12;
    uint256 sellFee = IGsmFeeStrategy(gsm.getFeeStrategy()).getSellFee(grossGho);
    IERC20(share).forceApprove(address(gsm), shares);
    (uint256 sharesSold, uint256 ghoBought) = gsm.sellAsset(shares, address(this));
    assertEq(sharesSold, shares, 'not all shares sold');
    assertEq(ghoBought, grossGho - sellFee, 'wrong GHO bought');
    assertEq(GHO.balanceOf(address(this)), ghoBought, 'GHO not received');
    assertEq(IERC20(share).balanceOf(address(gsm)), gsmSharesBefore + shares, 'shares not in GSM');
    assertEq(GHO_RESERVE.getUsed(address(gsm)), usedBefore + grossGho, 'GSM used not increased');

    uint256 sharesToBuy = shares / 2;
    (, uint256 ghoNeeded, , uint256 fee) = gsm.getGhoAmountForBuyAsset(sharesToBuy);
    assertGt(fee, 0, 'no buy fee charged');
    GHO.approve(address(gsm), ghoNeeded);
    (uint256 sharesBought, uint256 ghoSold) = gsm.buyAsset(sharesToBuy, address(this));
    assertEq(sharesBought, sharesToBuy, 'wrong shares bought');
    assertEq(ghoSold, ghoNeeded, 'wrong GHO sold');
    assertEq(IERC20(share).balanceOf(address(this)), sharesToBuy, 'shares not received');
    assertEq(GHO.balanceOf(address(this)), ghoBought - ghoSold, 'GHO not paid');
  }

  function _isInRegistry(address gsm) internal returns (bool) {
    IGsmRegistry registry = IGsmRegistry(GhoEthereum.GSM_REGISTRY);
    uint256 length = registry.getGsmListLength();
    for (uint256 i; i < length; ++i) {
      if (registry.getGsmAtIndex(i) == gsm) return true;
    }
    return false;
  }

  function _mockAssetPrice(address asset, uint256 price) internal {
    vm.mockCall(
      address(AaveV3Ethereum.ORACLE),
      abi.encodeWithSelector(IPriceOracleGetter.getAssetPrice.selector, asset),
      abi.encode(price)
    );
  }
}
