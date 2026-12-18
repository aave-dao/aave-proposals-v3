// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Vm} from 'forge-std/Vm.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {Ownable} from 'openzeppelin-contracts/contracts/access/Ownable.sol';
import {Strings} from 'openzeppelin-contracts/contracts/utils/Strings.sol';
import {IExecutor} from 'aave-address-book/governance-v3/IExecutor.sol';
import {Errors} from 'aave-address-book/governance-v3/Errors.sol';
import {IOwnable} from 'aave-address-book/common/IOwnable.sol';
import {IHub} from 'aave-address-book/AaveV4.sol';
import {IAccessManager} from 'aave-v4/dependencies/openzeppelin/IAccessManager.sol';
import {IAccessManaged} from 'aave-v4/dependencies/openzeppelin/IAccessManaged.sol';
import {IAssetInterestRateStrategy} from 'aave-v4/hub/interfaces/IAssetInterestRateStrategy.sol';
import {IHubConfigurator} from 'aave-v4/hub/interfaces/IHubConfigurator.sol';
import {Roles} from 'aave-v4/deployments/utils/libraries/Roles.sol';
import {IOwnable2Step} from 'src/interfaces/IOwnable2Step.sol';

import {MiscTempo} from './MiscTempo.sol';
import {AaveV4TempoPreActivation} from './AaveV4TempoPreActivation.sol';
import {AaveV4TempoActivationTestBase} from './AaveV4TempoActivationTestBase.sol';

/**
 * @dev Test for AaveV4Tempo_AaveV4TempoActivation_20261217: the state the payload needs, what it
 *      changes and nothing else, who can execute it and its gas.
 * forge-config: default.networks.network = "tempo"
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261217_AaveV4Tempo_AaveV4TempoActivation/AaveV4Tempo_AaveV4TempoActivation_20261217.t.sol -vv
 */
contract AaveV4Tempo_AaveV4TempoActivation_20261217_Test is AaveV4TempoActivationTestBase {
  struct Entry {
    string label;
    bytes value;
  }

  /// @dev keccak256(abi.encode((address to, bytes data)[])) over the eight transactions of aave-v4
  /// `scripts/markets/tempo/docs/safe-1-setup.json`, in file order.
  bytes32 internal constant SAFE_ROUND_1_CALLS_HASH =
    0xcedeaf17fe4cbf03b662d8721d64629e328cc5cb676edc9572527d4157fa06b3;

  /// @dev 5% is the gas estimate multiplier the transaction is sent with.
  uint256 internal constant MAX_PAYLOAD_GAS = (TEMPO_MAX_TX_GAS * 100) / 105;

  /**
   * @dev executes the payload with config snapshots and diff; the e2e runs in AaveV4TempoMarketOpen.t.sol
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest({
      reportName: 'AaveV4Tempo_AaveV4TempoActivation_20261217',
      payload: address(proposal),
      runE2E: false,
      testPositionManagers: false,
      runSeatbelt: false
    });
  }

  /// @dev State the payload finds, after the relinquish and the Security Council Safe setup batch:
  /// the end state but for the steward, with every pair halted.
  function test_preconditions() public view {
    _assertHalted({tokenizationPair: true, otherPairs: true});

    assertEq(RISK_STEWARD.owner(), DEPLOYER, 'steward owner');
    assertEq(RISK_STEWARD.pendingOwner(), EXECUTOR, 'steward pending owner');
    uint64[10] memory roles = _allRoles();
    for (uint256 i; i < roles.length; ++i) {
      assertFalse(_hasRole(roles[i], address(RISK_STEWARD)), 'steward holds a role');
      assertFalse(_hasRole(roles[i], DEPLOYER), 'deployer holds a role');
    }
    assertFalse(ACL_MANAGER.isRiskAdmin(address(RISK_STEWARD)), 'steward is risk admin');

    _assertRoleMembers(Roles.ACCESS_MANAGER_ADMIN_ROLE, _list(SECURITY_COUNCIL, EXECUTOR));
    _assertRoleMembers(Roles.HUB_DOMAIN_ADMIN_ROLE, _list());
    _assertRoleMembers(
      Roles.HUB_CONFIGURATOR_ROLE,
      _list(address(HUB_CONFIGURATOR), SECURITY_COUNCIL)
    );
    _assertRoleMembers(Roles.HUB_FEE_MINTER_ROLE, _list(SECURITY_COUNCIL));
    _assertRoleMembers(Roles.HUB_DEFICIT_ELIMINATOR_ROLE, _list(SECURITY_COUNCIL));
    _assertRoleMembers(Roles.HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE, _list(EXECUTOR));
    _assertRoleMembers(Roles.SPOKE_DOMAIN_ADMIN_ROLE, _list());
    _assertRoleMembers(
      Roles.SPOKE_CONFIGURATOR_ROLE,
      _list(address(SPOKE_CONFIGURATOR), SECURITY_COUNCIL)
    );
    _assertRoleMembers(Roles.SPOKE_USER_POSITION_UPDATER_ROLE, _list(SECURITY_COUNCIL));
    _assertRoleMembers(
      Roles.SPOKE_CONFIGURATOR_DOMAIN_ADMIN_ROLE,
      _list(EXECUTOR, SECURITY_COUNCIL)
    );

    address[4] memory admins = AaveV4TempoPreActivation.proxyAdmins();
    for (uint256 i; i < admins.length; ++i) {
      assertEq(IOwnable(admins[i]).owner(), SECURITY_COUNCIL, 'proxy admin owner');
    }
    address[5] memory ownables = AaveV4TempoPreActivation.twoStepOwnables();
    for (uint256 i; i < ownables.length; ++i) {
      assertEq(IOwnable2Step(ownables[i]).owner(), SECURITY_COUNCIL, 'owner');
      assertEq(IOwnable2Step(ownables[i]).pendingOwner(), address(0), 'pending owner');
    }
    assertEq(IOwnable(EXECUTOR).owner(), SECURITY_COUNCIL, 'executor owner');

    bytes32 defaultAdminRole = ACL_MANAGER.DEFAULT_ADMIN_ROLE();
    assertTrue(ACL_MANAGER.hasRole(defaultAdminRole, SECURITY_COUNCIL), 'council ACL admin');
    assertTrue(ACL_MANAGER.hasRole(defaultAdminRole, EXECUTOR), 'executor ACL admin');
    assertTrue(ACL_MANAGER.isRiskAdmin(SECURITY_COUNCIL), 'council risk admin');
    assertEq(
      MiscTempo.POOL_ADDRESSES_PROVIDER.getACLManager(),
      address(ACL_MANAGER),
      'ACL manager of the addresses provider'
    );
  }

  /// @dev A fork taken after the real relinquish and Safe batch shows their effect, and the deployer
  /// can no longer make any of these calls: the replay must then send nothing.
  function test_replaySendsNothingOnceDone() public {
    vm.startStateDiffRecording();
    AaveV4TempoPreActivation.replay();
    Vm.AccountAccess[] memory accesses = vm.stopAndReturnStateDiff();
    for (uint256 i; i < accesses.length; ++i) {
      assertNotEq(accesses[i].accessor, DEPLOYER, 'replayed a deployer call');
      assertNotEq(accesses[i].accessor, SECURITY_COUNCIL, 'replayed a Security Council call');
      for (uint256 j; j < accesses[i].storageAccesses.length; ++j) {
        assertFalse(accesses[i].storageAccesses[j].isWrite, 'replay wrote storage');
      }
    }
  }

  function test_safeRound1CallsMatchTheBatchFile() public pure {
    assertEq(
      keccak256(abi.encode(AaveV4TempoPreActivation.safeRound1Calls())),
      SAFE_ROUND_1_CALLS_HASH
    );
  }

  /// forge-config: default.isolate = true
  function test_payloadGas() public {
    _executeThroughSecurityCouncil(address(proposal));
    uint256 gasUsed = vm.lastCallGas().gasTotalUsed;
    emit log_named_uint('payload gas through the executor', gasUsed);
    assertLt(gasUsed, MAX_PAYLOAD_GAS, 'payload gas');
  }

  function test_stewardOwnershipAccepted() public activated {
    assertEq(RISK_STEWARD.owner(), EXECUTOR, 'steward owner');
    assertEq(RISK_STEWARD.pendingOwner(), address(0), 'steward pending owner');
  }

  function test_stewardRolesGranted() public activated {
    uint64[10] memory roles = _allRoles();
    for (uint256 i; i < roles.length; ++i) {
      bool expected = roles[i] == Roles.HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE ||
        roles[i] == Roles.SPOKE_CONFIGURATOR_DOMAIN_ADMIN_ROLE;
      (bool isMember, uint32 executionDelay) = ACCESS_MANAGER.hasRole(
        roles[i],
        address(RISK_STEWARD)
      );
      assertEq(isMember, expected, string.concat('role ', vm.toString(roles[i])));
      assertEq(executionDelay, 0, string.concat('delay on role ', vm.toString(roles[i])));
    }

    address steward = address(RISK_STEWARD);
    assertTrue(ACL_MANAGER.isRiskAdmin(steward), 'risk admin');
    assertFalse(ACL_MANAGER.hasRole(ACL_MANAGER.DEFAULT_ADMIN_ROLE(), steward), 'default admin');
    assertFalse(ACL_MANAGER.isPoolAdmin(steward), 'pool admin');
    assertFalse(ACL_MANAGER.isEmergencyAdmin(steward), 'emergency admin');
    assertFalse(ACL_MANAGER.isAssetListingAdmin(steward), 'asset listing admin');
    assertFalse(ACL_MANAGER.isBridge(steward), 'bridge');
    assertFalse(ACL_MANAGER.isFlashBorrower(steward), 'flash borrower');
  }

  function test_everyPairUnhaltedButTokenizationSpoke() public activated {
    _assertHalted({tokenizationPair: true, otherPairs: false});
  }

  /// @dev Everything read here must be equal before and after. The steward's owner, its two
  /// AccessManager roles, its ACL RISK_ADMIN role and the halted flags of the four pairs the payload
  /// unhalts are left out or masked. The (OUSD, OUSD TokenizationSpoke) pair is compared whole.
  function test_payloadChangesNothingElse() public {
    Entry[] memory before = _stateOutsideThePayload();
    bool[] memory haltedBefore = _haltedFlags();
    _executeThroughSecurityCouncil(address(proposal));
    Entry[] memory afterwards = _stateOutsideThePayload();
    bool[] memory haltedAfterwards = _haltedFlags();

    assertEq(before.length, afterwards.length, 'entry count');
    for (uint256 i; i < before.length; ++i) {
      assertEq(afterwards[i].value, before[i].value, before[i].label);
    }

    uint256 changed;
    for (uint256 i; i < SPOKE_PAIR_COUNT; ++i) {
      if (haltedBefore[i] != haltedAfterwards[i]) ++changed;
    }
    assertEq(changed, UNHALTED_PAIR_COUNT, 'halted flags changed');
  }

  /// @dev Storage is written on four contracts only. The Hub writes one slot per pair the payload
  /// unhalts, the steward its owner and pending owner, the ACL manager one role member, and the
  /// AccessManager four slots per grant: the access and three of the enumerable member set.
  function test_payloadWritesOnlyToHubStewardAndAccessControl() public {
    vm.startStateDiffRecording();
    _executeThroughSecurityCouncil(address(proposal));
    Vm.AccountAccess[] memory accesses = vm.stopAndReturnStateDiff();

    address[4] memory written = [
      address(HUB),
      address(RISK_STEWARD),
      address(ACL_MANAGER),
      address(ACCESS_MANAGER)
    ];
    uint256[4] memory slots;
    for (uint256 i; i < accesses.length; ++i) {
      Vm.StorageAccess[] memory storageAccesses = accesses[i].storageAccesses;
      for (uint256 j; j < storageAccesses.length; ++j) {
        Vm.StorageAccess memory access = storageAccesses[j];
        if (!access.isWrite || access.reverted || access.previousValue == access.newValue) continue;
        bool known;
        for (uint256 k; k < written.length; ++k) {
          if (access.account != written[k]) continue;
          known = true;
          ++slots[k];
        }
        assertTrue(known, string.concat('storage written on ', vm.toString(access.account)));
      }
    }
    assertEq(slots[0], UNHALTED_PAIR_COUNT, 'Hub slots');
    assertEq(slots[1], 2, 'steward slots');
    assertEq(slots[2], 1, 'ACL manager slots');
    assertEq(slots[3], 8, 'AccessManager slots');
  }

  function test_onlySecurityCouncilCanExecuteThroughExecutor() public {
    address[3] memory others = [DEPLOYER, RISK_COUNCIL, address(this)];
    for (uint256 i; i < others.length; ++i) {
      vm.expectRevert(
        abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, others[i]),
        EXECUTOR
      );
      vm.prank(others[i]);
      IExecutor(EXECUTOR).executeTransaction({
        target: address(proposal),
        value: 0,
        signature: 'execute()',
        data: '',
        withDelegatecall: true
      });
    }
    _assertHalted({tokenizationPair: true, otherPairs: true});
  }

  /// @dev Called directly, the payload runs as itself: it is not the steward's pending owner.
  function test_payloadCannotBeCalledDirectly() public {
    vm.expectRevert(
      abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, address(proposal)),
      address(RISK_STEWARD)
    );
    vm.prank(SECURITY_COUNCIL);
    proposal.execute();
  }

  function test_executorAccessManagerAdminIsRequired() public {
    vm.prank(SECURITY_COUNCIL);
    ACCESS_MANAGER.revokeRole(Roles.ACCESS_MANAGER_ADMIN_ROLE, EXECUTOR);

    vm.expectRevert(
      abi.encodeWithSelector(
        IAccessManager.AccessManagerUnauthorizedAccount.selector,
        EXECUTOR,
        Roles.ACCESS_MANAGER_ADMIN_ROLE
      ),
      address(ACCESS_MANAGER)
    );
    vm.prank(EXECUTOR);
    ACCESS_MANAGER.grantRole({
      roleId: Roles.HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE,
      account: address(RISK_STEWARD),
      executionDelay: 0
    });

    _expectFailedExecution(address(ACCESS_MANAGER));
  }

  /// @dev The Security Council Safe setup batch grants it: without that batch the payload reverts.
  function test_executorAclDefaultAdminIsRequired() public {
    bytes32 defaultAdminRole = ACL_MANAGER.DEFAULT_ADMIN_ROLE();
    vm.prank(SECURITY_COUNCIL);
    ACL_MANAGER.revokeRole(defaultAdminRole, EXECUTOR);

    vm.expectRevert(
      bytes(
        string.concat(
          'AccessControl: account ',
          Strings.toHexString(EXECUTOR),
          ' is missing role ',
          Strings.toHexString({value: uint256(defaultAdminRole), length: 32})
        )
      ),
      address(ACL_MANAGER)
    );
    vm.prank(EXECUTOR);
    ACL_MANAGER.addRiskAdmin(address(RISK_STEWARD));

    _expectFailedExecution(address(ACL_MANAGER));
  }

  function test_executorHubConfiguratorDomainAdminIsRequired() public {
    vm.prank(SECURITY_COUNCIL);
    ACCESS_MANAGER.revokeRole(Roles.HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE, EXECUTOR);

    vm.expectRevert(
      abi.encodeWithSelector(IAccessManaged.AccessManagedUnauthorized.selector, EXECUTOR),
      address(HUB_CONFIGURATOR)
    );
    vm.prank(EXECUTOR);
    HUB_CONFIGURATOR.updateSpokeHalted({
      hub: address(HUB),
      assetId: CBBTC_ID,
      spoke: address(SPOKE),
      halted: false
    });

    _expectFailedExecution(address(HUB_CONFIGURATOR));
  }

  function test_executorPendingStewardOwnershipIsRequired() public {
    vm.prank(DEPLOYER);
    IOwnable2Step(address(RISK_STEWARD)).transferOwnership(SECURITY_COUNCIL);

    _expectFailedExecution(address(RISK_STEWARD));
  }

  function test_unhaltRequiresDomainAdminRole() public {
    assertEq(
      ACCESS_MANAGER.getTargetFunctionRole(
        address(HUB_CONFIGURATOR),
        IHubConfigurator.updateSpokeHalted.selector
      ),
      Roles.HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE
    );
    address[2] memory others = [DEPLOYER, SECURITY_COUNCIL];
    for (uint256 i; i < others.length; ++i) {
      vm.expectRevert(
        abi.encodeWithSelector(IAccessManaged.AccessManagedUnauthorized.selector, others[i]),
        address(HUB_CONFIGURATOR)
      );
      vm.prank(others[i]);
      HUB_CONFIGURATOR.updateSpokeHalted({
        hub: address(HUB),
        assetId: CBBTC_ID,
        spoke: address(SPOKE),
        halted: false
      });
    }
    _assertHalted({tokenizationPair: true, otherPairs: true});
  }

  /// @dev The Executor does not bubble up the revert of a delegatecall, it reverts with its own
  /// error; `reverter` is the contract the revert started in. Nothing the payload did before the
  /// failing call is kept.
  function _expectFailedExecution(address reverter) internal {
    vm.expectRevert(bytes(Errors.FAILED_ACTION_EXECUTION), reverter);
    _executeThroughSecurityCouncil(address(proposal));
    _assertHalted({tokenizationPair: true, otherPairs: true});
    assertEq(RISK_STEWARD.owner(), DEPLOYER, 'steward owner');
  }

  function _stateOutsideThePayload() internal view returns (Entry[] memory entries) {
    entries = new Entry[](9);
    entries[0] = Entry({label: 'AccessManager role members', value: _roleMembers()});
    entries[1] = Entry({label: 'AccessManager role targets', value: _roleTargets()});
    entries[2] = Entry({label: 'owners and implementations', value: _ownership()});
    entries[3] = Entry({
      label: 'steward council and config',
      value: abi.encode(RISK_STEWARD.RISK_COUNCIL(), RISK_STEWARD.getConfig())
    });
    entries[4] = Entry({label: 'ACL roles', value: _aclRoles()});
    entries[5] = Entry({label: 'Hub assets', value: _hubAssets()});
    entries[6] = Entry({label: 'Hub spokes', value: _hubSpokes()});
    entries[7] = Entry({label: 'Main Spoke', value: _spokeState()});
    entries[8] = Entry({
      label: 'OUSD TokenizationSpoke',
      value: abi.encode(
        TOKENIZATION_SPOKE.name(),
        TOKENIZATION_SPOKE.symbol(),
        TOKENIZATION_SPOKE.decimals(),
        TOKENIZATION_SPOKE.asset(),
        TOKENIZATION_SPOKE.hub(),
        TOKENIZATION_SPOKE.assetId(),
        TOKENIZATION_SPOKE.totalSupply(),
        TOKENIZATION_SPOKE.totalAssets()
      )
    });
  }

  /// @dev Members of every role but the steward, with their execution delay, and the role settings.
  function _roleMembers() internal view returns (bytes memory state) {
    uint64[10] memory roles = _allRoles();
    for (uint256 i; i < roles.length; ++i) {
      uint256 count = ACCESS_MANAGER.getRoleMemberCount(roles[i]);
      for (uint256 j; j < count; ++j) {
        address member = ACCESS_MANAGER.getRoleMember(roles[i], j);
        if (member == address(RISK_STEWARD)) continue;
        (, uint32 executionDelay) = ACCESS_MANAGER.hasRole(roles[i], member);
        state = abi.encode(state, roles[i], member, executionDelay);
      }
      state = abi.encode(
        state,
        ACCESS_MANAGER.getRoleAdmin(roles[i]),
        ACCESS_MANAGER.getRoleGuardian(roles[i]),
        ACCESS_MANAGER.getRoleGrantDelay(roles[i])
      );
    }
  }

  function _roleTargets() internal view returns (bytes memory state) {
    uint64[10] memory roles = _allRoles();
    for (uint256 i; i < roles.length; ++i) {
      uint256 targetCount = ACCESS_MANAGER.getRoleTargetCount(roles[i]);
      for (uint256 j; j < targetCount; ++j) {
        address target = ACCESS_MANAGER.getRoleTarget(roles[i], j);
        uint256 selectorCount = ACCESS_MANAGER.getRoleTargetSelectorCount(roles[i], target);
        state = abi.encode(
          state,
          roles[i],
          target,
          ACCESS_MANAGER.isTargetClosed(target),
          ACCESS_MANAGER.getTargetAdminDelay(target),
          ACCESS_MANAGER.getRoleTargetSelectors({
            roleId: roles[i],
            target: target,
            start: 0,
            end: selectorCount
          })
        );
      }
    }
  }

  function _ownership() internal view returns (bytes memory state) {
    address[4] memory admins = AaveV4TempoPreActivation.proxyAdmins();
    for (uint256 i; i < admins.length; ++i) {
      state = abi.encode(state, admins[i], IOwnable(admins[i]).owner());
    }
    address[5] memory ownables = AaveV4TempoPreActivation.twoStepOwnables();
    for (uint256 i; i < ownables.length; ++i) {
      state = abi.encode(
        state,
        IOwnable2Step(ownables[i]).owner(),
        IOwnable2Step(ownables[i]).pendingOwner()
      );
    }
    address[4] memory proxies = [
      address(HUB),
      address(SPOKE),
      address(TOKENIZATION_SPOKE),
      TREASURY_SPOKE
    ];
    for (uint256 i; i < proxies.length; ++i) {
      state = abi.encode(state, vm.load(proxies[i], ERC1967_IMPLEMENTATION_SLOT));
    }
    state = abi.encode(
      state,
      IOwnable(EXECUTOR).owner(),
      IOwnable(address(MiscTempo.POOL_ADDRESSES_PROVIDER)).owner(),
      MiscTempo.POOL_ADDRESSES_PROVIDER.getACLManager()
    );
  }

  function _aclRoles() internal view returns (bytes memory state) {
    bytes32 defaultAdminRole = ACL_MANAGER.DEFAULT_ADMIN_ROLE();
    address[5] memory accounts = [
      SECURITY_COUNCIL,
      EXECUTOR,
      DEPLOYER,
      RISK_COUNCIL,
      address(RISK_STEWARD)
    ];
    for (uint256 i; i < accounts.length; ++i) {
      state = abi.encode(
        state,
        ACL_MANAGER.hasRole(defaultAdminRole, accounts[i]),
        accounts[i] != address(RISK_STEWARD) && ACL_MANAGER.isRiskAdmin(accounts[i]),
        ACL_MANAGER.isPoolAdmin(accounts[i]),
        ACL_MANAGER.isEmergencyAdmin(accounts[i]),
        ACL_MANAGER.isAssetListingAdmin(accounts[i])
      );
    }
  }

  function _hubAssets() internal view returns (bytes memory state) {
    uint256 assetCount = HUB.getAssetCount();
    for (uint256 assetId; assetId < assetCount; ++assetId) {
      IHub.Asset memory asset = HUB.getAsset(assetId);
      state = abi.encode(
        state,
        asset,
        IAssetInterestRateStrategy(asset.irStrategy).getInterestRateData(assetId),
        IERC20(asset.underlying).balanceOf(address(HUB))
      );
    }
  }

  /// @dev Every asset-spoke pair in the Hub's order. The halted flag is masked on the pairs the
  /// payload unhalts, and kept on (OUSD, OUSD TokenizationSpoke), which it must not touch.
  function _hubSpokes() internal view returns (bytes memory state) {
    uint256 assetCount = HUB.getAssetCount();
    for (uint256 assetId; assetId < assetCount; ++assetId) {
      uint256 spokeCount = HUB.getSpokeCount(assetId);
      for (uint256 i; i < spokeCount; ++i) {
        address spoke = HUB.getSpokeAddress({assetId: assetId, index: i});
        IHub.SpokeData memory data = HUB.getSpoke(assetId, spoke);
        if (!_isTokenizationPair(assetId, spoke)) data.halted = false;
        state = abi.encode(state, assetId, spoke, data);
      }
    }
  }

  /// @dev The halted flag of every asset-spoke pair, in the Hub's order.
  function _haltedFlags() internal view returns (bool[] memory flags) {
    flags = new bool[](SPOKE_PAIR_COUNT);
    uint256 pairCount;
    uint256 assetCount = HUB.getAssetCount();
    for (uint256 assetId; assetId < assetCount; ++assetId) {
      uint256 spokeCount = HUB.getSpokeCount(assetId);
      for (uint256 i; i < spokeCount; ++i) {
        address spoke = HUB.getSpokeAddress({assetId: assetId, index: i});
        flags[pairCount++] = HUB.getSpokeConfig(assetId, spoke).halted;
      }
    }
    assertEq(pairCount, SPOKE_PAIR_COUNT, 'spoke pair count');
  }

  function _spokeState() internal view returns (bytes memory state) {
    uint256 reserveCount = SPOKE.getReserveCount();
    state = abi.encode(SPOKE.getLiquidationConfig(), reserveCount);
    for (uint256 reserveId; reserveId < reserveCount; ++reserveId) {
      uint32 dynamicConfigKey = SPOKE.getReserve(reserveId).dynamicConfigKey;
      state = abi.encode(
        state,
        SPOKE.getReserve(reserveId),
        SPOKE.getReserveConfig(reserveId),
        SPOKE.getDynamicReserveConfig(reserveId, dynamicConfigKey),
        ORACLE.getReserveSource(reserveId),
        ORACLE.getReservePrice(reserveId)
      );
    }
  }
}
