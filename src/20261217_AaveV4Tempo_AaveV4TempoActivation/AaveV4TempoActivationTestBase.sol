// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Types} from 'aave-helpers/src/dependencies/v4/Types.sol';
import {IExecutor} from 'aave-address-book/governance-v3/IExecutor.sol';
import {IACLManager} from 'aave-address-book/Misc.sol';
import {IAaveV4ConfigEngine as IConfigEngine, ISpoke, IHub, IAaveOracle, ITokenizationSpoke, IHubConfigurator, ISpokeConfigurator, IAccessManagerEnumerable} from 'aave-address-book/AaveV4.sol';
import {EngineFlags} from 'aave-v4/config-engine/libraries/EngineFlags.sol';
import {IRiskStewardV4} from 'src/interfaces/IRiskStewardV4.sol';

import {AaveV4Tempo, AaveV4TempoHubs, AaveV4TempoSpokes, AaveV4TempoTokenizationSpokes, AaveV4TempoPositionManagers, AaveV4TempoAssets} from 'aave-address-book/AaveV4Tempo.sol';
import {MiscTempo} from 'aave-address-book/MiscTempo.sol';
import {ProtocolV4TestBaseTempo} from 'aave-helpers/src/v4-protocol-test/ProtocolV4TestBaseTempo.sol';
import {AaveV4Tempo_AaveV4TempoActivation_20261217} from './AaveV4Tempo_AaveV4TempoActivation_20261217.sol';

/**
 * @dev Shared fork setup for the Tempo activation tests. Forks Tempo after the deployer's relinquish
 *      and the Security Council Safe setup batch, with the market deployed, configured and halted:
 *      AaveV4TempoPreActivationState.t.sol asserts that state. The payload is executed the way it
 *      will be on chain: the Security Council Safe calls its Executor, which delegatecalls the
 *      payload. The payload leaves the OUSD TokenizationSpoke halted; the Security Council enables
 *      it later with a call through the same Executor.
 */
abstract contract AaveV4TempoActivationTestBase is ProtocolV4TestBaseTempo {
  uint256 internal constant FORK_BLOCK = 54920000;
  address internal constant DEPLOYED_PAYLOAD = 0x5e54215692e56C75C1c14448fdDa3eB9DbA7995E;

  IHub internal constant HUB = AaveV4TempoHubs.CORE_HUB;
  ISpoke internal constant SPOKE = AaveV4TempoSpokes.MAIN_SPOKE;
  IAaveOracle internal constant ORACLE = AaveV4TempoSpokes.MAIN_SPOKE_ORACLE;
  ITokenizationSpoke internal constant TOKENIZATION_SPOKE =
    AaveV4TempoTokenizationSpokes.CORE_OUSD_TOKENIZATION_SPOKE;
  address internal constant TREASURY_SPOKE = address(AaveV4TempoSpokes.TREASURY_SPOKE);
  IAccessManagerEnumerable internal constant ACCESS_MANAGER = AaveV4Tempo.ACCESS_MANAGER;
  IHubConfigurator internal constant HUB_CONFIGURATOR = AaveV4Tempo.HUB_CONFIGURATOR;
  ISpokeConfigurator internal constant SPOKE_CONFIGURATOR = AaveV4Tempo.SPOKE_CONFIGURATOR;
  IACLManager internal constant ACL_MANAGER = MiscTempo.ACL_MANAGER;
  IRiskStewardV4 internal constant RISK_STEWARD = IRiskStewardV4(AaveV4Tempo.RISK_STEWARD);

  address internal constant SECURITY_COUNCIL = MiscTempo.V4_SECURITY_COUNCIL;
  address internal constant EXECUTOR = MiscTempo.V4_SECURITY_COUNCIL_EXECUTOR;
  address internal constant RISK_COUNCIL = AaveV4Tempo.RISK_COUNCIL;
  address internal constant DEPLOYER = 0x26D595DdDbAd81Bf976eF6f24686a12A800b141F;

  address internal constant CBBTC = AaveV4TempoAssets.cbBTC_UNDERLYING;
  address internal constant OUSD = AaveV4TempoAssets.OUSD_UNDERLYING;
  /// @dev Hub asset ids, equal to the Main Spoke reserve ids.
  uint256 internal constant CBBTC_ID = 0;
  uint256 internal constant OUSD_ID = 1;

  bytes32 internal constant ERC1967_IMPLEMENTATION_SLOT =
    0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;
  bytes32 internal constant ERC1967_ADMIN_SLOT =
    0xb53127684a568b3173ae13b9f8a6016e243e63b6e8ee1178d6a717850b5d6103;

  uint256 internal constant ASSET_COUNT = 2;
  /// @dev TreasurySpoke and Main Spoke on both assets, plus the OUSD TokenizationSpoke.
  uint256 internal constant SPOKE_PAIR_COUNT = 5;
  /// @dev Every pair but (OUSD, OUSD TokenizationSpoke), which the payload leaves halted.
  uint256 internal constant UNHALTED_PAIR_COUNT = 4;

  AaveV4Tempo_AaveV4TempoActivation_20261217 internal proposal;

  function setUp() public virtual {
    vm.createSelectFork(vm.rpcUrl('tempo'), FORK_BLOCK);
    proposal = AaveV4Tempo_AaveV4TempoActivation_20261217(DEPLOYED_PAYLOAD);
  }

  modifier activated() {
    _executeThroughSecurityCouncil(address(proposal));
    _;
  }

  function _executeThroughSecurityCouncil(address payload) internal {
    vm.prank(SECURITY_COUNCIL);
    IExecutor(EXECUTOR).executeTransaction({
      target: payload,
      value: 0,
      signature: 'execute()',
      data: '',
      withDelegatecall: true
    });
  }

  /// @dev The call the Security Council Safe sends to its Executor to enable the OUSD
  /// TokenizationSpoke after activation. The Executor calls the HubConfigurator, on which it holds
  /// role 200.
  function _enableTokenizationSpokeCalldata() internal pure returns (bytes memory) {
    return
      abi.encodeCall(
        IExecutor.executeTransaction,
        (
          address(HUB_CONFIGURATOR),
          0,
          'updateSpokeHalted(address,uint256,address,bool)',
          abi.encode(address(HUB), OUSD_ID, address(TOKENIZATION_SPOKE), false),
          false
        )
      );
  }

  function _enableTokenizationSpokeThroughSecurityCouncil() internal {
    vm.prank(SECURITY_COUNCIL);
    (bool success, ) = EXECUTOR.call(_enableTokenizationSpokeCalldata());
    assertTrue(success, 'enabling the OUSD TokenizationSpoke');
  }

  function _executePayloadWithRecording(
    address payload
  ) internal override returns (string memory rawDiff, string memory logsJson) {
    uint256 snapshotId = vm.snapshotState();
    _executeThroughSecurityCouncil(payload);
    _assertPayloadGasWithinLimit(vm.lastCallGas().gasTotalUsed);
    vm.revertToState(snapshotId);

    vm.startStateDiffRecording();
    vm.recordLogs();
    _executeThroughSecurityCouncil(payload);
    rawDiff = vm.getStateDiffJson();
    logsJson = vm.getRecordedLogsJson();
  }

  /// @dev Same as the base, minus the PayloadsController lookup, which reverts on a chain the
  /// helpers do not know. The executor whose storage must stay untouched by the delegatecall is the
  /// Security Council Executor.
  function _snapshotDiffAndExecute(
    string memory reportName,
    ISpoke[] memory spokes,
    address payload
  ) internal override returns (Types.V4Snapshot memory snapshotAfter) {
    IHub[] memory hubs = _getHubs();
    address[] memory positionManagerCandidates = _positionManagerCandidates();
    address[] memory accessManagers = _accessManagers();
    string memory beforeName = string.concat(reportName, '_before');
    string memory afterName = string.concat(reportName, '_after');

    Types.V4Snapshot memory snapshotBefore = createV4Snapshot(
      spokes,
      hubs,
      positionManagerCandidates,
      accessManagers
    );
    writeV4SnapshotJson(beforeName, snapshotBefore);

    (string memory rawDiff, string memory logsJson) = _executePayloadWithRecording(payload);
    _validateNoExecutorStorageChange(rawDiff, EXECUTOR);

    snapshotAfter = createV4Snapshot(spokes, hubs, positionManagerCandidates, accessManagers);
    writeV4SnapshotJson(afterName, snapshotAfter);

    string memory afterPath = string.concat('./reports/', afterName, '.json');
    vm.writeJson(rawDiff, afterPath, '$.raw');
    vm.writeJson(logsJson, afterPath, '$.logs');

    diffV4Snapshots(reportName);
  }

  /// @dev `tokenizationPair` is the expected flag of (OUSD, OUSD TokenizationSpoke), `otherPairs`
  /// that of the four pairs the payload unhalts.
  function _assertHalted(bool tokenizationPair, bool otherPairs) internal view {
    uint256 assetCount = HUB.getAssetCount();
    assertEq(assetCount, ASSET_COUNT, 'asset count');
    uint256 pairCount;
    uint256 otherPairCount;
    for (uint256 assetId; assetId < assetCount; ++assetId) {
      uint256 spokeCount = HUB.getSpokeCount(assetId);
      for (uint256 i; i < spokeCount; ++i) {
        address spoke = HUB.getSpokeAddress({assetId: assetId, index: i});
        IHub.SpokeConfig memory config = HUB.getSpokeConfig(assetId, spoke);
        assertTrue(config.active, 'active');
        if (_isTokenizationPair(assetId, spoke)) {
          assertEq(config.halted, tokenizationPair, 'OUSD TokenizationSpoke halted');
        } else {
          assertEq(config.halted, otherPairs, 'halted');
          ++otherPairCount;
        }
        ++pairCount;
      }
    }
    assertEq(pairCount, SPOKE_PAIR_COUNT, 'spoke pair count');
    assertEq(otherPairCount, UNHALTED_PAIR_COUNT, 'pairs other than the OUSD TokenizationSpoke');
  }

  function _isTokenizationPair(uint256 assetId, address spoke) internal pure returns (bool) {
    return assetId == OUSD_ID && spoke == address(TOKENIZATION_SPOKE);
  }

  function _proxies() internal pure returns (address[4] memory) {
    return [TREASURY_SPOKE, address(HUB), address(SPOKE), address(TOKENIZATION_SPOKE)];
  }

  /// @dev The ProxyAdmin of each of `_proxies()`, read from its ERC-1967 admin slot.
  function _proxyAdmins() internal view returns (address[4] memory admins) {
    address[4] memory proxies = _proxies();
    for (uint256 i; i < proxies.length; ++i) {
      admins[i] = address(uint160(uint256(vm.load(proxies[i], ERC1967_ADMIN_SLOT))));
    }
  }

  function _twoStepOwnables() internal pure returns (address[5] memory) {
    return [
      TREASURY_SPOKE,
      address(AaveV4TempoPositionManagers.SIGNATURE_GATEWAY),
      address(AaveV4TempoPositionManagers.GIVER_POSITION_MANAGER),
      address(AaveV4TempoPositionManagers.TAKER_POSITION_MANAGER),
      address(AaveV4TempoPositionManagers.CONFIG_POSITION_MANAGER)
    ];
  }

  /// @dev A Risk Council update of the OUSD caps on the Main Spoke, in whole tokens.
  function _capsUpdate(
    uint256 addCap,
    uint256 drawCap
  ) internal pure returns (IConfigEngine.SpokeConfigUpdate[] memory updates) {
    updates = new IConfigEngine.SpokeConfigUpdate[](1);
    updates[0] = IConfigEngine.SpokeConfigUpdate({
      hubConfigurator: HUB_CONFIGURATOR,
      hub: address(HUB),
      underlying: OUSD,
      spoke: address(SPOKE),
      addCap: addCap,
      drawCap: drawCap,
      riskPremiumThreshold: EngineFlags.KEEP_CURRENT,
      active: EngineFlags.KEEP_CURRENT,
      halted: EngineFlags.KEEP_CURRENT
    });
  }

  /// @dev Every role id of the aave-v4 `Roles` library. PUBLIC_ROLE is left out: the AccessManager
  /// holds it for every address by construction.
  function _allRoles() internal pure returns (uint64[10] memory) {
    return [uint64(0), 100, 101, 102, 103, 200, 300, 301, 302, 400];
  }

  function _hasRole(uint64 roleId, address account) internal view returns (bool isMember) {
    (isMember, ) = ACCESS_MANAGER.hasRole(roleId, account);
  }

  /// @dev The member count pins the set: `expected` lists distinct accounts.
  function _assertRoleMembers(uint64 roleId, address[] memory expected) internal view {
    string memory role = vm.toString(roleId);
    assertEq(
      ACCESS_MANAGER.getRoleMemberCount(roleId),
      expected.length,
      string.concat('member count of role ', role)
    );
    for (uint256 i; i < expected.length; ++i) {
      for (uint256 j; j < i; ++j) {
        assertNotEq(expected[i], expected[j], 'same member twice');
      }
      (bool isMember, uint32 executionDelay) = ACCESS_MANAGER.hasRole(roleId, expected[i]);
      assertTrue(isMember, string.concat('member of role ', role));
      assertEq(executionDelay, 0, string.concat('execution delay on role ', role));
    }
  }

  function _list() internal pure returns (address[] memory) {
    return new address[](0);
  }

  function _list(address a) internal pure returns (address[] memory list) {
    list = new address[](1);
    list[0] = a;
  }

  function _list(address a, address b) internal pure returns (address[] memory list) {
    list = new address[](2);
    (list[0], list[1]) = (a, b);
  }

  function _list(address a, address b, address c) internal pure returns (address[] memory list) {
    list = new address[](3);
    (list[0], list[1], list[2]) = (a, b, c);
  }
}
