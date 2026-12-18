// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IERC4626} from 'openzeppelin-contracts/contracts/interfaces/IERC4626.sol';
import {IAccessControl} from 'openzeppelin-contracts/contracts/access/IAccessControl.sol';
import {ProxyAdmin} from 'openzeppelin-contracts/contracts/proxy/transparent/ProxyAdmin.sol';
import {ERC1967Utils} from 'openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Utils.sol';
import {ITransparentUpgradeableProxy} from 'openzeppelin-contracts/contracts/proxy/transparent/TransparentUpgradeableProxy.sol';
import {SafeCast} from 'openzeppelin-contracts/contracts/utils/math/SafeCast.sol';
import {AaveV3Ethereum} from 'aave-address-book/AaveV3Ethereum.sol';
import {GhoEthereum} from 'aave-address-book/GhoEthereum.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {MiscEthereum} from 'aave-address-book/MiscEthereum.sol';
import {AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {AaveV3EthereumLidoAssets} from 'aave-address-book/AaveV3EthereumLido.sol';
import {AaveV4EthereumTokenizationSpokes} from 'aave-address-book/AaveV4Ethereum.sol';
import {IRescuable} from 'solidity-utils/contracts/utils/interfaces/IRescuable.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {IsGho} from 'src/interfaces/IsGho.sol';
import {IsGhoSteward} from 'src/interfaces/IsGhoSteward.sol';
import {IsGhoStoragePatch} from './IsGhoUpgrade.sol';
import {AaveV3Ethereum_SGhoUpgrade_20261216} from './AaveV3Ethereum_SGhoUpgrade_20261216.sol';

interface IsGhoInstance {
  function initialize(
    address gho,
    uint40 initialSupplyCap,
    address owner,
    uint120 initialYieldIndex,
    uint40 initialLastUpdate,
    uint16 initialTargetRate
  ) external;

  function paused() external view returns (bool);
}

/**
 * @dev Test for AaveV3Ethereum_SGhoUpgrade_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_AaveV3Ethereum_SGhoUpgrade/AaveV3Ethereum_SGhoUpgrade_20261216.t.sol -vv
 */
contract AaveV3Ethereum_SGhoUpgrade_20261216_Test is ProtocolV3TestBase {
  // https://etherscan.io/address/0x0315d353045f8FBCDd8CAcEbA40b019d094B670E
  address internal constant DEPLOYER = 0x0315d353045f8FBCDd8CAcEbA40b019d094B670E;
  // OZ Initializable storage slot, keccak256(abi.encode(uint256(keccak256('openzeppelin.storage.Initializable')) - 1)) & ~bytes32(uint256(0xff))
  bytes32 internal constant INITIALIZABLE_SLOT =
    0xf0c57e16840df040f15088dc2f81fe391c3923bec73e23a9662efc9c229c6a00;
  uint256 internal constant SUPPLY_CAP = 400_000_000;
  uint256 internal constant MAX_FUNDING_AMOUNT = 100_000 ether;
  uint256 internal constant RAY = 1e27;

  AaveV3Ethereum_SGhoUpgrade_20261216 internal proposal;

  IsGho internal sgho = IsGho(GhoEthereum.SGHO);
  IERC4626 internal vault = IERC4626(GhoEthereum.SGHO);
  IAccessControl internal sghoAccess = IAccessControl(GhoEthereum.SGHO);
  IsGhoSteward internal steward;
  IAccessControl internal stewardAccess;
  IERC20 internal gho = IERC20(GhoEthereum.GHO_TOKEN);
  address internal collector = address(AaveV3Ethereum.COLLECTOR);

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26649219);
    proposal = new AaveV3Ethereum_SGhoUpgrade_20261216();
    steward = IsGhoSteward(proposal.NEW_SGHO_STEWARD());
    stewardAccess = IAccessControl(proposal.NEW_SGHO_STEWARD());
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest('AaveV3Ethereum_SGhoUpgrade_20261216', AaveV3Ethereum.POOL, address(proposal));
  }

  function test_proxyAdmin() public view {
    assertEq(
      address(uint160(uint256(vm.load(GhoEthereum.SGHO, ERC1967Utils.ADMIN_SLOT)))),
      proposal.SGHO_PROXY_ADMIN(),
      'proxy admin'
    );
    assertEq(
      ProxyAdmin(proposal.SGHO_PROXY_ADMIN()).owner(),
      GovernanceV3Ethereum.EXECUTOR_LVL_1,
      'proxy admin owner'
    );
  }

  function test_deployedContracts() public view {
    assertEq(address(steward.SGHO()), GhoEthereum.SGHO, 'steward sGho');
    assertEq(address(steward.GHO()), GhoEthereum.GHO_TOKEN, 'steward GHO');
    assertEq(address(steward.COLLECTOR()), collector, 'steward collector');
    assertEq(steward.getMaxFundingAmount(), MAX_FUNDING_AMOUNT, 'steward max funding');
    assertEq(steward.MINIMUM_RATE_DELAY(), 5 days, 'steward rate delay');
    assertEq(steward.MINIMUM_SUPPLY_CAP_DELAY(), 36 hours, 'steward supply cap delay');
    assertEq(steward.MINIMUM_FUNDING_DELAY(), 1 days, 'steward funding delay');
    assertEq(steward.MAX_SUPPLY_CAP_PERCENT_CHANGE(), 100_00, 'steward supply cap change');

    bytes32 adminRole = bytes32(0);
    assertTrue(
      stewardAccess.hasRole(adminRole, GovernanceV3Ethereum.EXECUTOR_LVL_1),
      'executor steward admin'
    );
    assertFalse(stewardAccess.hasRole(adminRole, DEPLOYER), 'deployer steward admin');
    assertFalse(
      stewardAccess.hasRole(steward.RATE_MANAGER_ROLE(), GhoEthereum.RISK_COUNCIL),
      'risk council rate manager before execution'
    );

    assertEq(
      uint256(vm.load(proposal.SGHO_IMPL(), INITIALIZABLE_SLOT)),
      type(uint64).max,
      'instance implementation locked'
    );
    assertEq(
      uint256(vm.load(proposal.SGHO_STORAGE_PATCH_IMPL(), INITIALIZABLE_SLOT)),
      type(uint64).max,
      'patch implementation locked'
    );
  }

  function test_upgradeKeepsVaultValue() public {
    uint256 indexBefore = vault.convertToAssets(RAY);
    uint256 supplyBefore = vault.totalSupply();
    uint256 assetsBefore = vault.totalAssets();
    uint256 vaultGhoBefore = gho.balanceOf(GhoEthereum.SGHO);
    uint256 capBefore = sgho.supplyCap();

    GovV3Helpers.executePayload(vm, address(proposal));

    assertEq(_implementation(GhoEthereum.SGHO), proposal.SGHO_IMPL(), 'implementation');
    assertEq(vault.convertToAssets(RAY), indexBefore, 'index changed');
    assertEq(vault.totalSupply(), supplyBefore, 'total supply changed');
    assertEq(vault.totalAssets(), assetsBefore, 'total assets changed');
    assertEq(gho.balanceOf(GhoEthereum.SGHO), vaultGhoBefore, 'vault GHO changed');
    // The storage patch converts the supply cap from GHO base units to whole GHO
    assertEq(capBefore, SUPPLY_CAP * 1e18, 'supply cap before, in base units');
    assertEq(sgho.supplyCap(), SUPPLY_CAP, 'supply cap after, in whole GHO');
  }

  function test_newRateInForce() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    assertEq(sgho.targetRate(), 441, 'target rate');
    assertEq(sgho.lastUpdate(), block.timestamp, 'rate start');
    (uint16 pendingRate, uint40 pendingAt) = sgho.pendingTargetRate();
    assertEq(pendingRate, 0, 'pending rate');
    assertEq(pendingAt, 0, 'pending effective time');

    _assertYearlyGrowth({minBps: 4_50, maxBps: 4_51});
  }

  function test_depositsKeepYieldIndex() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    uint256 start = block.timestamp;
    uint256 end = start + 365 days;

    uint256 snapshot = vm.snapshotState();
    vm.warp(end);
    uint256 indexWithoutActivity = vault.convertToAssets(RAY);
    vm.revertToState(snapshot);

    address user = makeAddr('user');
    deal(GhoEthereum.GHO_TOKEN, user, 52_000 ether);
    vm.startPrank(user);
    gho.approve(GhoEthereum.SGHO, 52_000 ether);
    for (uint256 week = 1; week <= 52; ++week) {
      vm.warp(start + week * 7 days);
      uint256 shares = vault.deposit(1_000 ether, user);
      vault.redeem(shares / 2, user, user);
    }
    vm.stopPrank();

    vm.warp(end);
    assertEq(vault.convertToAssets(RAY), indexWithoutActivity, 'index changed by activity');
  }

  function test_rolesAfterExecution() public {
    uint256 afcAllowanceBefore = gho.allowance(collector, MiscEthereum.AFC_SAFE);
    assertGt(afcAllowanceBefore, 0, 'AFC allowance before');
    assertTrue(
      sghoAccess.hasRole(sgho.YIELD_MANAGER_ROLE(), GhoEthereum.SGHO_STEWARD),
      'old steward yield manager before'
    );

    GovV3Helpers.executePayload(vm, address(proposal));

    address executor = GovernanceV3Ethereum.EXECUTOR_LVL_1;
    address newSteward = proposal.NEW_SGHO_STEWARD();
    address guardian = MiscEthereum.PROTOCOL_GUARDIAN;
    address council = GhoEthereum.RISK_COUNCIL;
    bytes32 yieldManager = sgho.YIELD_MANAGER_ROLE();
    bytes32 canceller = sgho.RATE_CANCELLER_ROLE();

    // sGho
    assertTrue(sghoAccess.hasRole(yieldManager, newSteward), 'new steward yield manager');
    assertTrue(sghoAccess.hasRole(yieldManager, executor), 'executor yield manager');
    assertFalse(
      sghoAccess.hasRole(yieldManager, GhoEthereum.SGHO_STEWARD),
      'old steward yield manager'
    );
    assertFalse(sghoAccess.hasRole(yieldManager, council), 'council yield manager');
    assertTrue(sghoAccess.hasRole(canceller, newSteward), 'new steward rate canceller');
    assertTrue(sghoAccess.hasRole(canceller, guardian), 'guardian rate canceller');
    assertFalse(sghoAccess.hasRole(canceller, executor), 'executor rate canceller');
    assertFalse(sghoAccess.hasRole(canceller, council), 'council rate canceller');
    assertTrue(sghoAccess.hasRole(bytes32(0), executor), 'executor sGho admin');
    assertTrue(sghoAccess.hasRole(sgho.PAUSE_GUARDIAN_ROLE(), executor), 'executor pause guardian');
    assertTrue(sghoAccess.hasRole(sgho.PAUSE_GUARDIAN_ROLE(), guardian), 'guardian pause guardian');
    assertTrue(sghoAccess.hasRole(sgho.TOKEN_RESCUER_ROLE(), executor), 'executor token rescuer');
    assertFalse(sghoAccess.hasRole(bytes32(0), newSteward), 'new steward sGho admin');

    // Collector
    assertTrue(AaveV3Ethereum.COLLECTOR.isFundsAdmin(newSteward), 'new steward funds admin');
    assertEq(gho.allowance(collector, MiscEthereum.AFC_SAFE), 0, 'AFC allowance after');

    // New steward
    assertTrue(stewardAccess.hasRole(steward.RATE_MANAGER_ROLE(), council), 'council rate manager');
    assertTrue(
      stewardAccess.hasRole(steward.SUPPLY_CAP_MANAGER_ROLE(), council),
      'council supply cap manager'
    );
    assertTrue(
      stewardAccess.hasRole(steward.FUNDING_MANAGER_ROLE(), council),
      'council funding manager'
    );
    assertFalse(stewardAccess.hasRole(bytes32(0), council), 'council steward admin');
    assertTrue(stewardAccess.hasRole(bytes32(0), executor), 'executor steward admin');
    assertFalse(
      stewardAccess.hasRole(steward.RATE_MANAGER_ROLE(), guardian),
      'guardian rate manager'
    );
  }

  function test_councilSchedulesAndCancelsRate() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    uint40 effectiveAt = SafeCast.toUint40(block.timestamp + steward.MINIMUM_RATE_DELAY());
    vm.prank(GhoEthereum.RISK_COUNCIL);
    steward.setTargetRate(450, effectiveAt);
    (uint16 pendingRate, uint40 pendingAt) = sgho.pendingTargetRate();
    assertEq(pendingRate, 450, 'scheduled rate');
    assertEq(pendingAt, effectiveAt, 'scheduled time');

    vm.prank(GhoEthereum.RISK_COUNCIL);
    steward.cancelTargetRate();
    (pendingRate, pendingAt) = sgho.pendingTargetRate();
    assertEq(pendingRate, 0, 'rate after steward cancel');
    assertEq(pendingAt, 0, 'time after steward cancel');

    vm.prank(GhoEthereum.RISK_COUNCIL);
    steward.setTargetRate(450, effectiveAt);
    vm.prank(MiscEthereum.PROTOCOL_GUARDIAN);
    sgho.cancelPendingTargetRate();
    (pendingRate, pendingAt) = sgho.pendingTargetRate();
    assertEq(pendingRate, 0, 'rate after guardian cancel');
    assertEq(pendingAt, 0, 'time after guardian cancel');

    vm.prank(GhoEthereum.RISK_COUNCIL);
    steward.setTargetRate(450, effectiveAt);
    vm.warp(effectiveAt - 1);
    assertEq(sgho.targetRate(), 441, 'rate before effectiveAt');
    (pendingRate, pendingAt) = sgho.pendingTargetRate();
    assertEq(pendingRate, 450, 'rate pending before effectiveAt');
    assertEq(pendingAt, effectiveAt, 'time pending before effectiveAt');

    vm.warp(effectiveAt);
    assertEq(sgho.targetRate(), 450, 'scheduled rate took effect');
    assertEq(sgho.lastUpdate(), effectiveAt, 'scheduled rate start');
    _assertYearlyGrowth({minBps: 4_60, maxBps: 4_61});
  }

  function test_councilSetsSupplyCap() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    address council = GhoEthereum.RISK_COUNCIL;

    vm.prank(council);
    vm.expectRevert(IsGhoSteward.UpdateNotInRange.selector);
    steward.setSupplyCap(2 * SUPPLY_CAP + 1);

    vm.prank(council);
    steward.setSupplyCap(2 * SUPPLY_CAP);
    assertEq(sgho.supplyCap(), 2 * SUPPLY_CAP, 'supply cap doubled');
    assertEq(steward.getLastSupplyCapUpdateTimestamp(), block.timestamp, 'last cap update');

    uint256 nextUpdate = block.timestamp + steward.MINIMUM_SUPPLY_CAP_DELAY();
    vm.warp(nextUpdate - 1);
    vm.prank(council);
    vm.expectRevert(IsGhoSteward.DebounceNotRespected.selector);
    steward.setSupplyCap(SUPPLY_CAP);

    vm.warp(nextUpdate);
    vm.prank(council);
    steward.setSupplyCap(SUPPLY_CAP);
    assertEq(sgho.supplyCap(), SUPPLY_CAP, 'supply cap halved');

    vm.prank(council);
    vm.expectRevert(IsGhoSteward.SupplyCapUnchanged.selector);
    steward.setSupplyCap(SUPPLY_CAP);
  }

  function test_councilFundsSGho() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    uint256 amount = 10_000 ether;
    uint256 collectorBefore = gho.balanceOf(collector);
    uint256 sghoBefore = gho.balanceOf(GhoEthereum.SGHO);
    assertGe(collectorBefore, amount, 'collector holds the amount');

    vm.prank(GhoEthereum.RISK_COUNCIL);
    steward.fundSGho(amount);

    assertEq(gho.balanceOf(collector), collectorBefore - amount, 'collector GHO');
    assertEq(gho.balanceOf(GhoEthereum.SGHO), sghoBefore + amount, 'sGho GHO');
    assertEq(gho.balanceOf(address(steward)), 0, 'steward GHO');

    vm.prank(GhoEthereum.RISK_COUNCIL);
    vm.expectRevert(IsGhoSteward.DebounceNotRespected.selector);
    steward.fundSGho(amount);

    // The Collector holds more than the limit, so only the steward's limit can reject the funding
    vm.warp(block.timestamp + steward.MINIMUM_FUNDING_DELAY());
    assertGt(
      gho.balanceOf(collector),
      MAX_FUNDING_AMOUNT + 1,
      'collector holds more than the limit'
    );
    _expectFundingAmountExceeded();
    steward.fundSGho(MAX_FUNDING_AMOUNT + 1);
  }

  function test_formerRateSettersLoseAccess() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    uint40 effectiveAt = SafeCast.toUint40(block.timestamp + 10 days);
    bytes32 yieldManager = sgho.YIELD_MANAGER_ROLE();
    address[2] memory callers = [GhoEthereum.SGHO_STEWARD, GhoEthereum.RISK_COUNCIL];
    for (uint256 i; i < callers.length; ++i) {
      vm.prank(callers[i]);
      vm.expectRevert(
        abi.encodeWithSelector(
          IAccessControl.AccessControlUnauthorizedAccount.selector,
          callers[i],
          yieldManager
        )
      );
      sgho.setTargetRate(450, effectiveAt);

      vm.prank(callers[i]);
      vm.expectRevert(
        abi.encodeWithSelector(
          IAccessControl.AccessControlUnauthorizedAccount.selector,
          callers[i],
          yieldManager
        )
      );
      sgho.setSupplyCap(SUPPLY_CAP + 1);
    }
  }

  function test_executorKeepsYieldManager() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    address executor = GovernanceV3Ethereum.EXECUTOR_LVL_1;
    uint40 effectiveAt = SafeCast.toUint40(block.timestamp + 10 days);

    vm.prank(executor);
    sgho.setTargetRate(450, effectiveAt);
    (uint16 pendingRate, uint40 pendingEffectiveAt) = sgho.pendingTargetRate();
    assertEq(pendingRate, 450, 'pending rate');
    assertEq(pendingEffectiveAt, effectiveAt, 'pending effectiveAt');

    vm.prank(executor);
    sgho.setSupplyCap(SUPPLY_CAP + 1);
    assertEq(sgho.supplyCap(), SUPPLY_CAP + 1, 'supply cap');
  }

  function test_vaultWorksAfterUpgrade() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address user = makeAddr('user');
    uint256 amount = 1_000 ether;
    deal(GhoEthereum.GHO_TOKEN, user, amount);

    vm.startPrank(user);
    gho.approve(GhoEthereum.SGHO, amount);
    uint256 shares = vault.deposit(amount, user);
    vm.warp(block.timestamp + 30 days);
    uint256 assets = vault.redeem(shares, user, user);
    vm.stopPrank();

    assertEq(vault.balanceOf(user), 0, 'user shares');
    assertEq(gho.balanceOf(user), assets, 'user GHO');
    assertGt(assets, amount, 'deposit earned yield');
  }

  /// @dev Without the same-block checkpoint, the storage patch reverts
  function test_storagePatchNeedsSameBlockCheckpoint() public {
    ProxyAdmin proxyAdmin = ProxyAdmin(proposal.SGHO_PROXY_ADMIN());
    address patch = proposal.SGHO_STORAGE_PATCH_IMPL();
    assertLt(sgho.lastUpdate(), block.timestamp, 'no checkpoint in this block');

    vm.prank(GovernanceV3Ethereum.EXECUTOR_LVL_1);
    vm.expectRevert(bytes4(keccak256('YieldIndexNotCheckpointed()')));
    proxyAdmin.upgradeAndCall(
      ITransparentUpgradeableProxy(GhoEthereum.SGHO),
      patch,
      abi.encodeCall(IsGhoStoragePatch.initialize, ())
    );
  }

  function test_proxyLocked() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    assertEq(
      uint256(vm.load(GhoEthereum.SGHO, INITIALIZABLE_SLOT)),
      2,
      'proxy initialized version'
    );

    bytes4 invalidInitialization = bytes4(keccak256('InvalidInitialization()'));
    address[2] memory callers = [GovernanceV3Ethereum.EXECUTOR_LVL_1, makeAddr('random')];
    for (uint256 i; i < callers.length; ++i) {
      vm.prank(callers[i]);
      vm.expectRevert(invalidInitialization);
      IsGhoInstance(GhoEthereum.SGHO).initialize({
        gho: GhoEthereum.GHO_TOKEN,
        initialSupplyCap: 1,
        owner: callers[i],
        initialYieldIndex: SafeCast.toUint120(RAY),
        initialLastUpdate: SafeCast.toUint40(block.timestamp),
        initialTargetRate: 0
      });
    }

    ProxyAdmin proxyAdmin = ProxyAdmin(proposal.SGHO_PROXY_ADMIN());
    address patch = proposal.SGHO_STORAGE_PATCH_IMPL();
    vm.prank(GovernanceV3Ethereum.EXECUTOR_LVL_1);
    vm.expectRevert(invalidInitialization);
    proxyAdmin.upgradeAndCall(
      ITransparentUpgradeableProxy(GhoEthereum.SGHO),
      patch,
      abi.encodeCall(IsGhoStoragePatch.initialize, ())
    );
  }

  function test_councilRateLimits() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    address council = GhoEthereum.RISK_COUNCIL;
    uint40 earliest = SafeCast.toUint40(block.timestamp + steward.MINIMUM_RATE_DELAY());

    vm.prank(council);
    vm.expectRevert(IsGhoSteward.EffectiveTimestampTooSoon.selector);
    steward.setTargetRate(450, earliest - 1);

    vm.prank(council);
    vm.expectRevert(IsGhoSteward.RateUnchanged.selector);
    steward.setTargetRate(441, earliest);

    uint16 maxRate = sgho.MAX_SAFE_RATE();
    vm.prank(council);
    vm.expectRevert(IsGho.MaxRateExceeded.selector);
    steward.setTargetRate(maxRate + 1, earliest);

    vm.prank(council);
    steward.setTargetRate(maxRate, earliest);
    (uint16 pendingRate, uint40 pendingAt) = sgho.pendingTargetRate();
    assertEq(pendingRate, maxRate, 'max rate scheduled');
    assertEq(pendingAt, earliest, 'max rate time');
  }

  function test_depositsCappedInWholeGho() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address user = makeAddr('user');
    uint256 cap = SUPPLY_CAP * 10 ** vault.decimals();
    uint256 room = cap - vault.previewMint(vault.totalSupply());
    assertEq(vault.maxDeposit(user), room, 'max deposit');

    deal(GhoEthereum.GHO_TOKEN, user, room + 1);
    vm.startPrank(user);
    gho.approve(GhoEthereum.SGHO, room + 1);
    vm.expectRevert(
      abi.encodeWithSelector(
        bytes4(keccak256('ERC4626ExceededMaxDeposit(address,uint256,uint256)')),
        user,
        room + 1,
        room
      )
    );
    vault.deposit(room + 1, user);

    uint256 shares = vault.deposit(room, user);
    vm.stopPrank();
    assertEq(vault.balanceOf(user), shares, 'user shares');
    assertEq(gho.balanceOf(user), 1, 'user GHO left');
  }

  function test_councilFundsSGhoFromATokens() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address[2] memory aTokens = [
      AaveV3EthereumAssets.GHO_A_TOKEN,
      AaveV3EthereumLidoAssets.GHO_A_TOKEN
    ];
    for (uint256 i; i < aTokens.length; ++i) {
      IERC20 aToken = IERC20(aTokens[i]);
      uint256 collectorBefore = aToken.balanceOf(collector);
      uint256 sghoBefore = gho.balanceOf(GhoEthereum.SGHO);
      assertGt(collectorBefore, MAX_FUNDING_AMOUNT, 'collector holds more than the limit');

      _expectFundingAmountExceeded();
      steward.fundSGhoFromAToken(address(aToken), MAX_FUNDING_AMOUNT + 1);

      vm.prank(GhoEthereum.RISK_COUNCIL);
      steward.fundSGhoFromAToken(address(aToken), MAX_FUNDING_AMOUNT);

      assertEq(
        aToken.balanceOf(collector),
        collectorBefore - MAX_FUNDING_AMOUNT,
        'collector aToken'
      );
      assertEq(gho.balanceOf(GhoEthereum.SGHO), sghoBefore + MAX_FUNDING_AMOUNT, 'sGho GHO');
      assertEq(aToken.balanceOf(address(steward)), 0, 'steward aToken');
      assertEq(gho.balanceOf(address(steward)), 0, 'steward GHO');
      assertEq(steward.getLastFundingTimestamp(), block.timestamp, 'last funding');

      vm.warp(block.timestamp + steward.MINIMUM_FUNDING_DELAY());
    }
  }

  function test_councilFundsSGhoFromTokenizationSpoke() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    IERC4626 spoke = IERC4626(
      address(AaveV4EthereumTokenizationSpokes.CORE_GHO_TOKENIZATION_SPOKE)
    );
    address depositor = makeAddr('depositor');
    uint256 deposit = 110_000 ether;
    deal(GhoEthereum.GHO_TOKEN, depositor, deposit);
    vm.startPrank(depositor);
    gho.approve(address(spoke), deposit);
    spoke.deposit(deposit, collector);
    vm.stopPrank();

    uint256 collectorBefore = spoke.balanceOf(collector);
    uint256 sghoBefore = gho.balanceOf(GhoEthereum.SGHO);
    uint256 sharesNeeded = spoke.previewWithdraw(MAX_FUNDING_AMOUNT);
    assertGt(
      spoke.maxWithdraw(collector),
      MAX_FUNDING_AMOUNT,
      'collector holds more than the limit'
    );

    _expectFundingAmountExceeded();
    steward.fundSGhoFromVault(address(spoke), MAX_FUNDING_AMOUNT + 1);

    vm.prank(GhoEthereum.RISK_COUNCIL);
    steward.fundSGhoFromVault(address(spoke), MAX_FUNDING_AMOUNT);

    assertEq(spoke.balanceOf(collector), collectorBefore - sharesNeeded, 'collector shares');
    assertEq(gho.balanceOf(GhoEthereum.SGHO), sghoBefore + MAX_FUNDING_AMOUNT, 'sGho GHO');
    assertEq(spoke.balanceOf(address(steward)), 0, 'steward shares');
    assertEq(gho.balanceOf(address(steward)), 0, 'steward GHO');
    assertEq(steward.getLastFundingTimestamp(), block.timestamp, 'last funding');
  }

  function test_fundingLimits() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    address council = GhoEthereum.RISK_COUNCIL;

    vm.prank(council);
    vm.expectRevert(IsGhoSteward.InvalidAmount.selector);
    steward.fundSGho(0);

    vm.prank(council);
    steward.fundSGho(MAX_FUNDING_AMOUNT);

    // Every source shares the same delay
    vm.prank(council);
    vm.expectRevert(IsGhoSteward.DebounceNotRespected.selector);
    steward.fundSGhoFromAToken(AaveV3EthereumAssets.GHO_A_TOKEN, 1 ether);
    vm.prank(council);
    vm.expectRevert(IsGhoSteward.DebounceNotRespected.selector);
    steward.fundSGhoFromVault(
      address(AaveV4EthereumTokenizationSpokes.CORE_GHO_TOKENIZATION_SPOKE),
      1 ether
    );

    uint256 nextFunding = block.timestamp + steward.MINIMUM_FUNDING_DELAY();
    vm.warp(nextFunding - 1);
    vm.prank(council);
    vm.expectRevert(IsGhoSteward.DebounceNotRespected.selector);
    steward.fundSGho(1 ether);

    vm.warp(nextFunding);
    vm.prank(council);
    vm.expectRevert(IsGhoSteward.InvalidFundingSource.selector);
    steward.fundSGhoFromAToken(AaveV3EthereumAssets.USDC_A_TOKEN, 1 ether);

    vm.prank(council);
    vm.expectRevert(IsGhoSteward.InvalidFundingSource.selector);
    steward.fundSGhoFromVault(GhoEthereum.SGHO, 1 ether);

    vm.prank(council);
    vm.expectRevert(IsGhoSteward.InvalidFundingSource.selector);
    steward.fundSGhoFromVault(AaveV3EthereumAssets.USDC_STATA_TOKEN, 1 ether);

    vm.prank(council);
    steward.fundSGho(1 ether);
    assertEq(steward.getLastFundingTimestamp(), nextFunding, 'last funding');
  }

  function test_onlyRolesCallSteward() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address[3] memory callers = [
      makeAddr('random'),
      GhoEthereum.SGHO_STEWARD,
      MiscEthereum.PROTOCOL_GUARDIAN
    ];
    uint40 effectiveAt = SafeCast.toUint40(block.timestamp + 10 days);
    for (uint256 i; i < callers.length; ++i) {
      address caller = callers[i];
      _expectUnauthorized(caller, steward.RATE_MANAGER_ROLE());
      steward.setTargetRate(450, effectiveAt);
      _expectUnauthorized(caller, steward.RATE_MANAGER_ROLE());
      steward.cancelTargetRate();
      _expectUnauthorized(caller, steward.SUPPLY_CAP_MANAGER_ROLE());
      steward.setSupplyCap(SUPPLY_CAP + 1);
      _expectUnauthorized(caller, steward.FUNDING_MANAGER_ROLE());
      steward.fundSGho(1 ether);
      _expectUnauthorized(caller, steward.FUNDING_MANAGER_ROLE());
      steward.fundSGhoFromAToken(AaveV3EthereumAssets.GHO_A_TOKEN, 1 ether);
      _expectUnauthorized(caller, steward.FUNDING_MANAGER_ROLE());
      steward.fundSGhoFromVault(
        address(AaveV4EthereumTokenizationSpokes.CORE_GHO_TOKENIZATION_SPOKE),
        1 ether
      );
      _expectUnauthorized(caller, bytes32(0));
      steward.setMaxFundingAmount(1 ether);
      _expectUnauthorized(caller, bytes32(0));
      IRescuable(address(steward)).emergencyTokenTransfer(GhoEthereum.GHO_TOKEN, caller, 1);
    }
  }

  function test_executorAdministersSteward() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    address executor = GovernanceV3Ethereum.EXECUTOR_LVL_1;
    address council = GhoEthereum.RISK_COUNCIL;

    _expectUnauthorized(council, bytes32(0));
    steward.setMaxFundingAmount(2 * MAX_FUNDING_AMOUNT);

    vm.prank(executor);
    steward.setMaxFundingAmount(2 * MAX_FUNDING_AMOUNT);
    assertEq(steward.getMaxFundingAmount(), 2 * MAX_FUNDING_AMOUNT, 'max funding');

    vm.prank(executor);
    vm.expectRevert(IsGhoSteward.MaxFundingAmountUnchanged.selector);
    steward.setMaxFundingAmount(2 * MAX_FUNDING_AMOUNT);

    uint256 stuck = 5 ether;
    deal(GhoEthereum.GHO_TOKEN, address(steward), stuck);
    uint256 collectorBefore = gho.balanceOf(collector);
    assertEq(IRescuable(address(steward)).maxRescue(GhoEthereum.GHO_TOKEN), stuck, 'max rescue');

    _expectUnauthorized(council, bytes32(0));
    IRescuable(address(steward)).emergencyTokenTransfer(GhoEthereum.GHO_TOKEN, council, stuck);

    vm.prank(executor);
    IRescuable(address(steward)).emergencyTokenTransfer(GhoEthereum.GHO_TOKEN, collector, stuck);
    assertEq(gho.balanceOf(address(steward)), 0, 'steward GHO');
    assertEq(gho.balanceOf(collector), collectorBefore + stuck, 'collector GHO');
  }

  function test_pauseAfterUpgrade() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address user = makeAddr('user');
    uint256 amount = 1_000 ether;
    deal(GhoEthereum.GHO_TOKEN, user, 2 * amount);
    vm.startPrank(user);
    gho.approve(GhoEthereum.SGHO, 2 * amount);
    uint256 shares = vault.deposit(amount, user);
    vm.stopPrank();

    _expectUnauthorized(user, sgho.PAUSE_GUARDIAN_ROLE());
    sgho.pause();

    address[2] memory pausers = [
      MiscEthereum.PROTOCOL_GUARDIAN,
      GovernanceV3Ethereum.EXECUTOR_LVL_1
    ];
    for (uint256 i; i < pausers.length; ++i) {
      vm.prank(pausers[i]);
      sgho.pause();
      assertTrue(IsGhoInstance(GhoEthereum.SGHO).paused(), 'paused');
      assertEq(vault.maxDeposit(user), 0, 'max deposit while paused');

      vm.startPrank(user);
      vm.expectRevert(bytes4(keccak256('EnforcedPause()')));
      vault.transfer(makeAddr('receiver'), shares);
      vm.expectRevert(
        abi.encodeWithSelector(
          bytes4(keccak256('ERC4626ExceededMaxDeposit(address,uint256,uint256)')),
          user,
          amount,
          0
        )
      );
      vault.deposit(amount, user);
      vm.stopPrank();

      vm.prank(pausers[i]);
      sgho.unpause();
      assertFalse(IsGhoInstance(GhoEthereum.SGHO).paused(), 'unpaused');
    }

    vm.prank(user);
    uint256 newShares = vault.deposit(amount, user);
    assertEq(vault.balanceOf(user), shares + newShares, 'deposit after unpause');
  }

  /// @dev The ten largest sGho holders at the fork block keep the same position and can redeem it
  function test_upgradeKeepsHolderValue() public {
    address[10] memory holders = _largestHolders();
    uint256[10] memory shares;
    uint256[10] memory assets;
    uint256[10] memory maxWithdraws;
    uint256[10] memory maxRedeems;
    uint256[10] memory redeemable;
    for (uint256 i; i < holders.length; ++i) {
      shares[i] = vault.balanceOf(holders[i]);
      assets[i] = vault.convertToAssets(shares[i]);
      maxWithdraws[i] = vault.maxWithdraw(holders[i]);
      maxRedeems[i] = vault.maxRedeem(holders[i]);
      redeemable[i] = vault.previewRedeem(shares[i]);
      assertGt(shares[i], 0, 'holder has shares');
    }

    GovV3Helpers.executePayload(vm, address(proposal));

    for (uint256 i; i < holders.length; ++i) {
      assertEq(vault.balanceOf(holders[i]), shares[i], 'holder shares');
      assertEq(vault.convertToAssets(shares[i]), assets[i], 'holder assets');
      assertEq(vault.maxWithdraw(holders[i]), maxWithdraws[i], 'holder max withdraw');
      assertEq(vault.maxRedeem(holders[i]), maxRedeems[i], 'holder max redeem');
      assertEq(vault.previewRedeem(shares[i]), redeemable[i], 'holder preview redeem');
    }

    for (uint256 i; i < holders.length; ++i) {
      address holder = holders[i];
      uint256 ghoBefore = gho.balanceOf(holder);
      vm.prank(holder);
      uint256 redeemed = vault.redeem(shares[i], holder, holder);
      assertEq(redeemed, redeemable[i], 'redeemed assets');
      assertEq(vault.balanceOf(holder), 0, 'holder shares after redeem');
      assertEq(gho.balanceOf(holder), ghoBefore + redeemable[i], 'holder GHO after redeem');
    }
  }

  function _implementation(address proxy) internal view returns (address) {
    return address(uint160(uint256(vm.load(proxy, ERC1967Utils.IMPLEMENTATION_SLOT))));
  }

  /// @dev Asserts that the index grows by at least `minBps` and by less than `maxBps` over the next year
  function _assertYearlyGrowth(uint256 minBps, uint256 maxBps) internal {
    uint256 indexNow = vault.convertToAssets(RAY);
    vm.warp(block.timestamp + 365 days);
    uint256 indexLater = vault.convertToAssets(RAY);
    assertGe(indexLater * 100_00, indexNow * (100_00 + minBps), 'yearly growth below minimum');
    assertLt(
      indexLater * 100_00,
      indexNow * (100_00 + maxBps),
      'yearly growth at or above maximum'
    );
  }

  function _expectFundingAmountExceeded() internal {
    vm.prank(GhoEthereum.RISK_COUNCIL);
    vm.expectRevert(
      abi.encodeWithSelector(IsGhoSteward.FundingAmountExceeded.selector, MAX_FUNDING_AMOUNT)
    );
  }

  function _expectUnauthorized(address caller, bytes32 role) internal {
    vm.prank(caller);
    vm.expectRevert(
      abi.encodeWithSelector(IAccessControl.AccessControlUnauthorizedAccount.selector, caller, role)
    );
  }

  function _largestHolders() internal pure returns (address[10] memory holders) {
    // https://etherscan.io/address/0x12cECfc7cA3bE747553590b12b0315EA3b4E8b92
    holders[0] = 0x12cECfc7cA3bE747553590b12b0315EA3b4E8b92;
    // https://etherscan.io/address/0x189b2c1CE2f4Cd8e535E98B005A2d7e798124B18
    holders[1] = 0x189b2c1CE2f4Cd8e535E98B005A2d7e798124B18;
    // https://etherscan.io/address/0xfEB016D0D14AC0Fa6d69199608B0776d007203B2
    holders[2] = 0xfEB016D0D14AC0Fa6d69199608B0776d007203B2;
    // https://etherscan.io/address/0x89D76f493AECaEe10caBbC1a67dbdC92E947b85E
    holders[3] = 0x89D76f493AECaEe10caBbC1a67dbdC92E947b85E;
    // https://etherscan.io/address/0x63F768b5D2ee6b847Aa9F470841F52FC0403d080
    holders[4] = 0x63F768b5D2ee6b847Aa9F470841F52FC0403d080;
    // https://etherscan.io/address/0x444c55075086f531A1c02730F41c46B9BbB00A39
    holders[5] = 0x444c55075086f531A1c02730F41c46B9BbB00A39;
    // https://etherscan.io/address/0x5eF87DeC00a19d2b47EE0073d869F7d7feFF26ef
    holders[6] = 0x5eF87DeC00a19d2b47EE0073d869F7d7feFF26ef;
    // https://etherscan.io/address/0x616dE58c011F8736fa20c7Ae5352F7f6FB9F0669
    holders[7] = 0x616dE58c011F8736fa20c7Ae5352F7f6FB9F0669;
    // https://etherscan.io/address/0x9B9D94496a500dE5f7F5E94aDD48f9FE5C977364
    holders[8] = 0x9B9D94496a500dE5f7F5E94aDD48f9FE5C977364;
    // https://etherscan.io/address/0xC2b7D2aEdF1f24d3409788e3A95d021cEB2238F8
    holders[9] = 0xC2b7D2aEdF1f24d3409788e3A95d021cEB2238F8;
  }
}
