// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import 'forge-std/Test.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {IGovernanceCore} from 'aave-address-book/GovernanceV3.sol';
import {AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {AaveSafetyModule} from 'aave-address-book/AaveSafetyModule.sol';

struct Envelope {
  uint256 nonce;
  address origin;
  address destination;
  uint256 originChainId;
  uint256 destinationChainId;
  bytes message;
}

struct Transaction {
  uint256 nonce;
  bytes encodedEnvelope;
}

struct TransactionStateWithoutAdapters {
  uint8 confirmations;
  uint120 firstBridgedAt;
}

struct EVMTokenAmount {
  address token;
  uint256 amount;
}

struct Any2EVMMessage {
  bytes32 messageId;
  uint64 sourceChainSelector;
  bytes sender;
  bytes data;
  EVMTokenAmount[] destTokenAmounts;
}

struct LzOrigin {
  uint32 srcEid;
  bytes32 sender;
  uint64 nonce;
}

interface ICrossChainReceiver {
  enum EnvelopeState {
    None,
    Confirmed,
    Delivered
  }

  function getTransactionState(
    bytes32 transactionId
  ) external view returns (TransactionStateWithoutAdapters memory);

  function getEnvelopeState(bytes32 envelopeId) external view returns (EnvelopeState);

  function deliverEnvelope(Envelope memory envelope) external;
}

interface ICCIPAdapter {
  function CCIP_ROUTER() external view returns (address);

  function infraToNativeChainId(uint256 infraChainId) external view returns (uint256);

  function ccipReceive(Any2EVMMessage calldata message) external;
}

interface ILayerZeroAdapter {
  function LZ_ENDPOINT() external view returns (address);

  function infraToNativeChainId(uint256 infraChainId) external view returns (uint256);

  function lzReceive(
    LzOrigin calldata origin,
    bytes32 guid,
    bytes calldata message,
    address executor,
    bytes calldata extraData
  ) external payable;
}

interface IHyperLaneAdapter {
  function HL_MAIL_BOX() external view returns (address);

  function infraToNativeChainId(uint256 infraChainId) external view returns (uint256);

  function handle(uint32 origin, bytes32 sender, bytes calldata messageBody) external payable;
}

/**
 * @dev Replays a vote result on an Ethereum fork the way the bridges deliver it: each receiver
 * adapter is called from its bridge entry point (CCIP router, LayerZero endpoint, Hyperlane mailbox)
 * with the vote result gas limit as the call's gas cap.
 * forge-config hardfork annotations only apply to functions declared in the test contract itself,
 * so each chain's test contract declares the test functions and calls the checks below.
 */
abstract contract VoteResultDeliveryTestBase is Test {
  uint256 internal constant CURRENT_GAS_LIMIT = 250_000;
  uint256 internal constant NEW_GAS_LIMIT = 600_000;
  // under Amsterdam the last confirmation lands but the delivery runs out of gas (~404k-499k for proposal 558)
  uint256 internal constant GAP_GAS_LIMIT = 450_000;

  // a.DI receiver adapters on Ethereum
  address internal constant ETH_CCIP_ADAPTER = 0xB7a6618df58626C3a122ABAFD6Ee63Af63f3Ef29;
  address internal constant ETH_LZ_ADAPTER = 0x8410d9BD353b420ebA8C48ff1B0518426C280FCC;
  address internal constant ETH_HL_ADAPTER = 0x01dcb90Cf13b82Cde4A0BAcC655585a83Af3cCC1;

  ICrossChainReceiver internal constant ETH_CCC =
    ICrossChainReceiver(GovernanceV3Ethereum.CROSS_CHAIN_CONTROLLER);
  IGovernanceCore internal constant GOVERNANCE = GovernanceV3Ethereum.GOVERNANCE;

  uint256 internal ethereumFork;

  struct VoteResult {
    uint256 proposalId;
    bytes encodedTransaction;
    Envelope envelope;
    uint256 gasLimit;
  }

  /// @dev produces the vote result as the origin chain would bridge it, with the payload executed or not
  function _voteResult(bool executePayload) internal virtual returns (VoteResult memory);

  /// @dev origin chain id in a.DI notation and its trusted remote (the origin CrossChainController)
  function _originChainId() internal pure virtual returns (uint256);

  function _originCrossChainController() internal pure virtual returns (address);

  /// @dev receiver adapters, in delivery order, one per required confirmation on Ethereum
  function _adapters() internal pure virtual returns (address[] memory);

  function _votingPortal() internal pure virtual returns (address);

  /// @dev on the bridge the receive runs in its own transaction: earlier test reads must not warm what it touches
  function _coolEthereumSide(address adapter) internal {
    address powerStrategy = address(GOVERNANCE.getPowerStrategy());
    vm.cool(adapter);
    vm.cool(address(ETH_CCC));
    vm.cool(address(GOVERNANCE));
    vm.cool(_votingPortal());
    vm.cool(powerStrategy);
    vm.cool(AaveV3EthereumAssets.AAVE_UNDERLYING);
    vm.cool(AaveV3EthereumAssets.AAVE_A_TOKEN);
    vm.cool(AaveSafetyModule.STK_AAVE);
  }

  function _deliverAll(
    VoteResult memory result,
    uint256 gasCap
  ) internal returns (bool[] memory oks) {
    address[] memory adapters = _adapters();
    oks = new bool[](adapters.length);
    for (uint256 i = 0; i < adapters.length; i++) {
      oks[i] = _deliver(adapters[i], result.encodedTransaction, gasCap);
    }
  }

  function _deliver(
    address adapter,
    bytes memory encodedTransaction,
    uint256 gasCap
  ) internal returns (bool ok) {
    address remote = _originCrossChainController();
    if (adapter == ETH_CCIP_ADAPTER) {
      ICCIPAdapter ccip = ICCIPAdapter(adapter);
      Any2EVMMessage memory message = Any2EVMMessage({
        messageId: keccak256(abi.encode(adapter, encodedTransaction)),
        sourceChainSelector: uint64(ccip.infraToNativeChainId(_originChainId())),
        sender: abi.encode(remote),
        data: encodedTransaction,
        destTokenAmounts: new EVMTokenAmount[](0)
      });
      address router = ccip.CCIP_ROUTER();
      _coolEthereumSide(adapter);
      vm.prank(router);
      (ok, ) = adapter.call{gas: gasCap}(abi.encodeCall(ICCIPAdapter.ccipReceive, (message)));
    } else if (adapter == ETH_LZ_ADAPTER) {
      ILayerZeroAdapter lz = ILayerZeroAdapter(adapter);
      LzOrigin memory origin = LzOrigin({
        srcEid: uint32(lz.infraToNativeChainId(_originChainId())),
        sender: bytes32(uint256(uint160(remote))),
        nonce: 1
      });
      address endpoint = lz.LZ_ENDPOINT();
      _coolEthereumSide(adapter);
      vm.prank(endpoint);
      (ok, ) = adapter.call{gas: gasCap}(
        abi.encodeCall(
          ILayerZeroAdapter.lzReceive,
          (origin, bytes32(0), encodedTransaction, address(0), '')
        )
      );
    } else if (adapter == ETH_HL_ADAPTER) {
      IHyperLaneAdapter hl = IHyperLaneAdapter(adapter);
      address mailbox = hl.HL_MAIL_BOX();
      uint32 domain = uint32(hl.infraToNativeChainId(_originChainId()));
      _coolEthereumSide(adapter);
      vm.prank(mailbox);
      (ok, ) = adapter.call{gas: gasCap}(
        abi.encodeCall(
          IHyperLaneAdapter.handle,
          (domain, bytes32(uint256(uint160(remote))), encodedTransaction)
        )
      );
    } else {
      revert('unknown adapter');
    }
  }

  function _confirmations(VoteResult memory result) internal view returns (uint8) {
    return ETH_CCC.getTransactionState(keccak256(result.encodedTransaction)).confirmations;
  }

  function _envelopeState(
    VoteResult memory result
  ) internal view returns (ICrossChainReceiver.EnvelopeState) {
    return ETH_CCC.getEnvelopeState(keccak256(abi.encode(result.envelope)));
  }

  function _assertDelivered(VoteResult memory result, bool[] memory oks) internal view {
    for (uint256 i = 0; i < oks.length; i++) assertTrue(oks[i], 'adapter call failed');
    assertEq(_confirmations(result), _adapters().length);
    assertEq(uint8(_envelopeState(result)), uint8(ICrossChainReceiver.EnvelopeState.Delivered));
    IGovernanceCore.State state = GOVERNANCE.getProposalState(result.proposalId);
    assertTrue(
      state == IGovernanceCore.State.Queued || state == IGovernanceCore.State.Failed,
      'proposal still active'
    );
  }

  function _checkDelivers(bool executePayload, uint256 expectedGasLimit) internal {
    VoteResult memory result = _voteResult(executePayload);
    assertEq(result.gasLimit, expectedGasLimit);
    _assertDelivered(result, _deliverAll(result, result.gasLimit));
  }

  function _checkFirstConfirmationOutOfGas() internal {
    VoteResult memory result = _voteResult({executePayload: false});
    assertEq(result.gasLimit, CURRENT_GAS_LIMIT);

    assertFalse(_deliver(_adapters()[0], result.encodedTransaction, result.gasLimit));
    assertEq(_confirmations(result), 0);
    assertEq(uint8(_envelopeState(result)), uint8(ICrossChainReceiver.EnvelopeState.None));
    assertEq(
      uint8(GOVERNANCE.getProposalState(result.proposalId)),
      uint8(IGovernanceCore.State.Active)
    );
  }

  function _checkConfirmsWithoutDelivery() internal {
    VoteResult memory result = _voteResult({executePayload: true});

    bool[] memory oks = _deliverAll(result, GAP_GAS_LIMIT);
    for (uint256 i = 0; i < oks.length; i++) assertTrue(oks[i], 'adapter call failed');
    assertEq(_confirmations(result), _adapters().length);
    assertEq(uint8(_envelopeState(result)), uint8(ICrossChainReceiver.EnvelopeState.Confirmed));
    assertEq(
      uint8(GOVERNANCE.getProposalState(result.proposalId)),
      uint8(IGovernanceCore.State.Active)
    );

    // anyone can finish the delivery with enough gas
    ETH_CCC.deliverEnvelope(result.envelope);
    assertEq(uint8(_envelopeState(result)), uint8(ICrossChainReceiver.EnvelopeState.Delivered));
    assertTrue(GOVERNANCE.getProposalState(result.proposalId) != IGovernanceCore.State.Active);
  }
}
