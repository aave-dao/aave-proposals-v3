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

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {IsGho, IsGhoStoragePatch} from 'src/interfaces/IsGho.sol';
import {IsGhoSteward} from 'src/interfaces/IsGhoSteward.sol';
import {AaveV3Ethereum_SGhoUpgrade_20261216} from './AaveV3Ethereum_SGhoUpgrade_20261216.sol';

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
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26643894);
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
    assertEq(steward.SGHO(), GhoEthereum.SGHO, 'steward sGho');
    assertEq(steward.GHO(), GhoEthereum.GHO_TOKEN, 'steward GHO');
    assertEq(steward.COLLECTOR(), collector, 'steward collector');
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

    assertEq(sgho.targetRate(), proposal.TARGET_RATE(), 'target rate');
    assertEq(sgho.lastUpdate(), block.timestamp, 'rate start');
    (uint16 pendingRate, uint40 pendingAt) = sgho.pendingTargetRate();
    assertEq(pendingRate, 0, 'pending rate');
    assertEq(pendingAt, 0, 'pending effective time');

    // A year later the index has grown by 440 bps compounded every second, so between 4.40% and 4.50%
    uint256 indexNow = vault.convertToAssets(RAY);
    vm.warp(block.timestamp + 365 days);
    uint256 indexLater = vault.convertToAssets(RAY);
    assertGt(indexLater * 10_000, indexNow * 10_440, 'grew at most 4.40%');
    assertLt(indexLater * 10_000, indexNow * 10_450, 'grew at least 4.50%');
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
    assertFalse(sghoAccess.hasRole(yieldManager, executor), 'executor yield manager');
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
    vm.warp(effectiveAt);
    assertEq(sgho.targetRate(), 450, 'scheduled rate took effect');
    assertEq(sgho.lastUpdate(), effectiveAt, 'scheduled rate start');
  }

  function test_councilSetsSupplyCap() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    vm.prank(GhoEthereum.RISK_COUNCIL);
    steward.setSupplyCap(SUPPLY_CAP + 100_000_000);
    assertEq(sgho.supplyCap(), SUPPLY_CAP + 100_000_000, 'supply cap');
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
    vm.prank(GhoEthereum.RISK_COUNCIL);
    vm.expectRevert(
      abi.encodeWithSelector(IsGhoSteward.FundingAmountExceeded.selector, MAX_FUNDING_AMOUNT)
    );
    steward.fundSGho(MAX_FUNDING_AMOUNT + 1);
  }

  function test_formerRateSettersLoseAccess() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    uint40 effectiveAt = SafeCast.toUint40(block.timestamp + 10 days);
    bytes32 yieldManager = sgho.YIELD_MANAGER_ROLE();
    address[3] memory callers = [
      GovernanceV3Ethereum.EXECUTOR_LVL_1,
      GhoEthereum.SGHO_STEWARD,
      GhoEthereum.RISK_COUNCIL
    ];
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

  function _implementation(address proxy) internal view returns (address) {
    return address(uint160(uint256(vm.load(proxy, ERC1967Utils.IMPLEMENTATION_SLOT))));
  }
}
