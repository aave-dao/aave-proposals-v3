// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Test, Vm} from 'forge-std/Test.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {IOwnable} from 'aave-address-book/common/IOwnable.sol';
import {IBaseAdapter} from 'aave-address-book/common/IBaseAdapter.sol';
import {ICrossChainForwarder, ICrossChainReceiver} from 'aave-address-book/common/ICrossChainController.sol';
import {ChainIds} from 'solidity-utils/contracts/utils/ChainHelpers.sol';
import {PAYLOAD} from './TempoADIPathActivation_20261118.s.sol';

interface IOptimalBandwidth {
  function getOptimalBandwidthByChain(uint256 chainId) external view returns (uint256);
}

interface IWithGuardian {
  function guardian() external view returns (address);
}

interface IGranularGuardian {
  function DEFAULT_ADMIN_ROLE() external view returns (bytes32);

  function RETRY_ROLE() external view returns (bytes32);

  function SOLVE_EMERGENCY_ROLE() external view returns (bytes32);

  function getRoleMemberCount(bytes32 role) external view returns (uint256);

  function getRoleMember(bytes32 role, uint256 index) external view returns (address);
}

interface ITempoPathPayload {
  function CROSS_CHAIN_CONTROLLER() external view returns (address);

  function DESTINATION_CHAIN_ID() external view returns (uint256);

  function CURRENT_CHAIN_CCIP_BRIDGE_ADAPTER() external view returns (address);

  function DESTINATION_CHAIN_CCIP_BRIDGE_ADAPTER() external view returns (address);

  function CURRENT_CHAIN_HL_BRIDGE_ADAPTER() external view returns (address);

  function DESTINATION_CHAIN_HL_BRIDGE_ADAPTER() external view returns (address);

  function CURRENT_CHAIN_WORMHOLE_EXECUTOR_BRIDGE_ADAPTER() external view returns (address);

  function DESTINATION_CHAIN_WORMHOLE_EXECUTOR_BRIDGE_ADAPTER() external view returns (address);

  function getForwarderBridgeAdaptersToEnable()
    external
    view
    returns (ICrossChainForwarder.ForwarderBridgeAdapterConfigInput[] memory);

  function getForwarderBridgeAdaptersToRemove()
    external
    view
    returns (ICrossChainForwarder.BridgeAdapterToDisable[] memory);

  function getReceiverBridgeAdaptersToAllow()
    external
    view
    returns (ICrossChainReceiver.ReceiverBridgeAdapterConfigInput[] memory);

  function getReceiverBridgeAdaptersToRemove()
    external
    view
    returns (ICrossChainReceiver.ReceiverBridgeAdapterConfigInput[] memory);
}

/**
 * @dev Test for the Tempo a.DI path activation on Ethereum
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261118_AaveV3Ethereum_TempoADIPathActivation/AaveV3Ethereum_TempoADIPathActivation_20261118.t.sol -vv
 * The Tempo-side checks fork Tempo through RPC_TEMPO (no rpc alias in foundry.toml yet) and are skipped when it is unset.
 * Only the Ethereum -> Tempo direction is covered: messages from Tempo are not expected to work (no native token),
 * and Tempo has no governance PayloadsController yet.
 */
contract AaveV3Ethereum_TempoADIPathActivation_20261118_Test is Test {
  uint256 internal constant ETHEREUM_BLOCK = 26529000;
  uint256 internal constant TEMPO_BLOCK = 51583000;

  uint256 internal constant TEMPO_CHAIN_ID = 4217;
  uint256 internal constant OPTIMAL_BANDWIDTH = 2;
  uint256 internal constant BASE_GAS_LIMIT = 700_000;

  address internal constant ETHEREUM_CCC = GovernanceV3Ethereum.CROSS_CHAIN_CONTROLLER;
  address internal constant ETHEREUM_CCIP_ADAPTER = 0x4aCcbe478fF4C99503B4D267a1f204113F44AE44;
  address internal constant ETHEREUM_HL_ADAPTER = 0x1fc487d8a0342Eec64CCA197F11582A39B253B5a;
  address internal constant ETHEREUM_WORMHOLE_EXECUTOR_ADAPTER =
    0x65237F21F4A416aae011Dd21e47b8d0dCC454a24;

  // TODO: use GovernanceV3Tempo.CROSS_CHAIN_CONTROLLER once aave-dao/aave-address-book#1727 is released
  address internal constant TEMPO_CCC = 0x913020De1C53903d53f29eeD57468448C8CD9442;
  address internal constant TEMPO_CCIP_ADAPTER = 0x738614faB4Ec86ADB69AFEedACCcF6Ae8808F219;
  address internal constant TEMPO_HL_ADAPTER = 0xF9e4aF1f72C20239362E6cD7c7613573078AFFde;
  address internal constant TEMPO_WORMHOLE_EXECUTOR_ADAPTER =
    0x19Dee5cf4F38D8e7e6D8dE5d551445846320671A;

  // native chain ids of Tempo on each bridge
  uint256 internal constant CCIP_TEMPO_CHAIN_SELECTOR = 7281642695469137430;
  uint256 internal constant HL_TEMPO_DOMAIN = 4217;
  uint256 internal constant WORMHOLE_TEMPO_CHAIN_ID = 68;

  bytes32 internal constant EIP1967_IMPLEMENTATION_SLOT =
    0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;

  uint256 internal ethereumFork;

  function setUp() public {
    ethereumFork = vm.createSelectFork(vm.rpcUrl('mainnet'), ETHEREUM_BLOCK);
  }

  /// @dev the deployed payload targets the Ethereum CCC and the expected Tempo adapter pairs
  function test_payloadConfig() public view {
    ITempoPathPayload payload = ITempoPathPayload(PAYLOAD);
    assertEq(payload.CROSS_CHAIN_CONTROLLER(), ETHEREUM_CCC);
    assertEq(payload.DESTINATION_CHAIN_ID(), TEMPO_CHAIN_ID);
    assertEq(payload.CURRENT_CHAIN_CCIP_BRIDGE_ADAPTER(), ETHEREUM_CCIP_ADAPTER);
    assertEq(payload.DESTINATION_CHAIN_CCIP_BRIDGE_ADAPTER(), TEMPO_CCIP_ADAPTER);
    assertEq(payload.CURRENT_CHAIN_HL_BRIDGE_ADAPTER(), ETHEREUM_HL_ADAPTER);
    assertEq(payload.DESTINATION_CHAIN_HL_BRIDGE_ADAPTER(), TEMPO_HL_ADAPTER);
    assertEq(
      payload.CURRENT_CHAIN_WORMHOLE_EXECUTOR_BRIDGE_ADAPTER(),
      ETHEREUM_WORMHOLE_EXECUTOR_ADAPTER
    );
    assertEq(
      payload.DESTINATION_CHAIN_WORMHOLE_EXECUTOR_BRIDGE_ADAPTER(),
      TEMPO_WORMHOLE_EXECUTOR_ADAPTER
    );

    // the payload only enables forwarders: no receiver changes and nothing removed
    assertEq(payload.getForwarderBridgeAdaptersToEnable().length, 3);
    assertEq(payload.getForwarderBridgeAdaptersToRemove().length, 0);
    assertEq(payload.getReceiverBridgeAdaptersToAllow().length, 0);
    assertEq(payload.getReceiverBridgeAdaptersToRemove().length, 0);
  }

  /// @dev the new Ethereum adapters carry the Tempo gas limit and only trust the Tempo CCC
  function test_ethereumAdapters() public {
    address[3] memory adapters = _ethereumAdapters();
    for (uint256 i = 0; i < adapters.length; i++) {
      IBaseAdapter adapter = IBaseAdapter(adapters[i]);
      assertEq(adapter.BASE_GAS_LIMIT(), BASE_GAS_LIMIT);
      assertEq(address(adapter.CROSS_CHAIN_CONTROLLER()), ETHEREUM_CCC);
      assertEq(adapter.getTrustedRemoteByChainId(TEMPO_CHAIN_ID), TEMPO_CCC);
    }
    assertEq(
      IBaseAdapter(ETHEREUM_CCIP_ADAPTER).infraToNativeChainId(TEMPO_CHAIN_ID),
      CCIP_TEMPO_CHAIN_SELECTOR
    );
    assertEq(
      IBaseAdapter(ETHEREUM_HL_ADAPTER).infraToNativeChainId(TEMPO_CHAIN_ID),
      HL_TEMPO_DOMAIN
    );
    assertEq(
      IBaseAdapter(ETHEREUM_WORMHOLE_EXECUTOR_ADAPTER).infraToNativeChainId(TEMPO_CHAIN_ID),
      WORMHOLE_TEMPO_CHAIN_ID
    );
    assertEq(
      IBaseAdapter(ETHEREUM_CCIP_ADAPTER).nativeToInfraChainId(CCIP_TEMPO_CHAIN_SELECTOR),
      TEMPO_CHAIN_ID
    );
    assertEq(
      IBaseAdapter(ETHEREUM_HL_ADAPTER).nativeToInfraChainId(HL_TEMPO_DOMAIN),
      TEMPO_CHAIN_ID
    );
    assertEq(
      IBaseAdapter(ETHEREUM_WORMHOLE_EXECUTOR_ADAPTER).nativeToInfraChainId(
        WORMHOLE_TEMPO_CHAIN_ID
      ),
      TEMPO_CHAIN_ID
    );
  }

  /// @dev the path goes from no forwarders to the 3 expected adapter pairs with an optimal bandwidth of 2
  function test_pathEnabledWithBandwidth() public {
    assertEq(_forwarders(TEMPO_CHAIN_ID).length, 0);
    assertEq(_bandwidth(TEMPO_CHAIN_ID), 0);

    GovV3Helpers.executePayload(vm, PAYLOAD);

    ICrossChainForwarder.ChainIdBridgeConfig[] memory forwarders = _forwarders(TEMPO_CHAIN_ID);
    assertEq(forwarders.length, 3);
    assertEq(forwarders[0].currentChainBridgeAdapter, ETHEREUM_CCIP_ADAPTER);
    assertEq(forwarders[0].destinationBridgeAdapter, TEMPO_CCIP_ADAPTER);
    assertEq(forwarders[1].currentChainBridgeAdapter, ETHEREUM_HL_ADAPTER);
    assertEq(forwarders[1].destinationBridgeAdapter, TEMPO_HL_ADAPTER);
    assertEq(forwarders[2].currentChainBridgeAdapter, ETHEREUM_WORMHOLE_EXECUTOR_ADAPTER);
    assertEq(forwarders[2].destinationBridgeAdapter, TEMPO_WORMHOLE_EXECUTOR_ADAPTER);
    assertEq(_bandwidth(TEMPO_CHAIN_ID), OPTIMAL_BANDWIDTH);
  }

  /**
   * @dev the rest of the Ethereum CCC configuration is untouched: owner, guardian and its roles, implementation,
   * receiver adapters and confirmations, approved governance sender, and every other forwarding path and bandwidth
   */
  function test_onlyTempoPathChanges() public {
    bytes memory snapshotBefore = _cccSnapshot();

    GovV3Helpers.executePayload(vm, PAYLOAD);

    assertEq(keccak256(_cccSnapshot()), keccak256(snapshotBefore));
  }

  /// @dev a governance-sized message to Tempo goes out through 2 of the 3 bridges (optimal bandwidth)
  function test_forwardToTempo() public {
    GovV3Helpers.executePayload(vm, PAYLOAD);

    address[] memory senders = new address[](1);
    senders[0] = address(this);
    vm.prank(IOwnable(ETHEREUM_CCC).owner());
    ICrossChainForwarder(ETHEREUM_CCC).approveSenders(senders);

    vm.recordLogs();
    ICrossChainForwarder(ETHEREUM_CCC).forwardMessage(
      TEMPO_CHAIN_ID,
      address(this),
      300_000,
      abi.encode(uint40(1), uint8(1), uint40(block.timestamp))
    );

    Vm.Log[] memory logs = vm.getRecordedLogs();
    bytes32 topic = ICrossChainForwarder.TransactionForwardingAttempted.selector;
    address[] memory used = new address[](OPTIMAL_BANDWIDTH);
    uint256 attempts;
    for (uint256 i = 0; i < logs.length; i++) {
      if (logs[i].topics.length == 0 || logs[i].topics[0] != topic) continue;
      assertLt(attempts, OPTIMAL_BANDWIDTH, 'more bridges used than the optimal bandwidth');
      assertEq(uint256(logs[i].topics[3]), 1, 'bridge adapter forwarding failed');
      used[attempts] = address(uint160(uint256(logs[i].topics[2])));
      assertTrue(_isEthereumAdapter(used[attempts]), 'unexpected bridge adapter');
      attempts++;
    }
    assertEq(attempts, OPTIMAL_BANDWIDTH);
    assertTrue(used[0] != used[1], 'same bridge adapter used twice');
  }

  /// @dev on Tempo, the CCC accepts exactly the 3 counterpart adapters from Ethereum, with 2 required confirmations
  function test_tempoReceiverConfig() public {
    _selectTempoFork();

    address[] memory receivers = ICrossChainReceiver(TEMPO_CCC).getReceiverBridgeAdaptersByChain(
      ChainIds.MAINNET
    );
    assertEq(receivers.length, 3);
    address[3] memory adapters = _tempoAdapters();
    for (uint256 i = 0; i < adapters.length; i++) {
      assertEq(receivers[i], adapters[i]);
      assertTrue(
        ICrossChainReceiver(TEMPO_CCC).isReceiverBridgeAdapterAllowed(adapters[i], ChainIds.MAINNET)
      );
    }

    // 2 of the 3 bridges must confirm, matching the optimal bandwidth set on Ethereum
    assertEq(
      ICrossChainReceiver(TEMPO_CCC).getConfigurationByChain(ChainIds.MAINNET).requiredConfirmation,
      uint8(OPTIMAL_BANDWIDTH)
    );
  }

  /// @dev the Tempo adapters only trust the Ethereum CCC and report to the Tempo CCC
  function test_tempoAdaptersTrustEthereum() public {
    _selectTempoFork();

    address[3] memory adapters = _tempoAdapters();
    for (uint256 i = 0; i < adapters.length; i++) {
      IBaseAdapter adapter = IBaseAdapter(adapters[i]);
      assertEq(adapter.getTrustedRemoteByChainId(ChainIds.MAINNET), ETHEREUM_CCC);
      assertEq(address(adapter.CROSS_CHAIN_CONTROLLER()), TEMPO_CCC);
      assertTrue(adapter.infraToNativeChainId(ChainIds.MAINNET) != 0);
    }
  }

  function _selectTempoFork() internal {
    string memory rpc = vm.envOr('RPC_TEMPO', string(''));
    vm.skip(bytes(rpc).length == 0, 'RPC_TEMPO is not set');
    vm.createSelectFork(rpc, TEMPO_BLOCK);
  }

  function _ethereumAdapters() internal pure returns (address[3] memory) {
    return [ETHEREUM_CCIP_ADAPTER, ETHEREUM_HL_ADAPTER, ETHEREUM_WORMHOLE_EXECUTOR_ADAPTER];
  }

  function _tempoAdapters() internal pure returns (address[3] memory) {
    return [TEMPO_CCIP_ADAPTER, TEMPO_HL_ADAPTER, TEMPO_WORMHOLE_EXECUTOR_ADAPTER];
  }

  function _isEthereumAdapter(address adapter) internal pure returns (bool) {
    address[3] memory adapters = _ethereumAdapters();
    for (uint256 i = 0; i < adapters.length; i++) {
      if (adapters[i] == adapter) return true;
    }
    return false;
  }

  function _forwarders(
    uint256 chainId
  ) internal view returns (ICrossChainForwarder.ChainIdBridgeConfig[] memory) {
    return ICrossChainForwarder(ETHEREUM_CCC).getForwarderBridgeAdaptersByChain(chainId);
  }

  function _bandwidth(uint256 chainId) internal view returns (uint256) {
    return IOptimalBandwidth(ETHEREUM_CCC).getOptimalBandwidthByChain(chainId);
  }

  /// @dev every a.DI destination served from Ethereum except Tempo
  function _otherForwardingChains() internal pure returns (uint256[23] memory) {
    return [
      ChainIds.MAINNET,
      ChainIds.POLYGON,
      ChainIds.AVALANCHE,
      ChainIds.BNB,
      ChainIds.GNOSIS,
      ChainIds.ARBITRUM,
      ChainIds.OPTIMISM,
      ChainIds.METIS,
      ChainIds.BASE,
      ChainIds.SCROLL,
      ChainIds.ZKSYNC,
      ChainIds.LINEA,
      ChainIds.CELO,
      ChainIds.SONIC,
      ChainIds.MANTLE,
      ChainIds.INK,
      ChainIds.SONEIUM,
      ChainIds.BOB,
      ChainIds.PLASMA,
      ChainIds.XLAYER,
      ChainIds.MEGAETH,
      ChainIds.MONAD,
      ChainIds.ARC
    ];
  }

  /// @dev same coverage as the a.DI configuration snapshot (ADITestBase), minus the Tempo path
  function _cccSnapshot() internal view returns (bytes memory snapshot) {
    address guardian = IWithGuardian(ETHEREUM_CCC).guardian();
    snapshot = abi.encode(
      IOwnable(ETHEREUM_CCC).owner(),
      guardian,
      vm.load(ETHEREUM_CCC, EIP1967_IMPLEMENTATION_SLOT),
      _granularGuardianRoles(guardian),
      ICrossChainForwarder(ETHEREUM_CCC).isSenderApproved(address(GovernanceV3Ethereum.GOVERNANCE))
    );

    uint256[] memory receiverChains = ICrossChainReceiver(ETHEREUM_CCC).getSupportedChains();
    snapshot = bytes.concat(snapshot, abi.encode(receiverChains));
    for (uint256 i = 0; i < receiverChains.length; i++) {
      ICrossChainReceiver.ReceiverConfiguration memory config = ICrossChainReceiver(ETHEREUM_CCC)
        .getConfigurationByChain(receiverChains[i]);
      snapshot = bytes.concat(
        snapshot,
        abi.encode(
          config.requiredConfirmation,
          config.validityTimestamp,
          ICrossChainReceiver(ETHEREUM_CCC).getReceiverBridgeAdaptersByChain(receiverChains[i])
        )
      );
    }

    uint256[23] memory forwardingChains = _otherForwardingChains();
    for (uint256 i = 0; i < forwardingChains.length; i++) {
      snapshot = bytes.concat(
        snapshot,
        abi.encode(_forwarders(forwardingChains[i]), _bandwidth(forwardingChains[i]))
      );
    }
  }

  function _granularGuardianRoles(address guardian) internal view returns (bytes memory) {
    IGranularGuardian granularGuardian = IGranularGuardian(guardian);
    bytes32[3] memory roles = [
      granularGuardian.DEFAULT_ADMIN_ROLE(),
      granularGuardian.RETRY_ROLE(),
      granularGuardian.SOLVE_EMERGENCY_ROLE()
    ];
    bytes memory members;
    for (uint256 i = 0; i < roles.length; i++) {
      uint256 count = granularGuardian.getRoleMemberCount(roles[i]);
      members = bytes.concat(members, abi.encode(count));
      for (uint256 j = 0; j < count; j++) {
        members = bytes.concat(members, abi.encode(granularGuardian.getRoleMember(roles[i], j)));
      }
    }
    return members;
  }
}
