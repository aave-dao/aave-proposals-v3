// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {GovernanceV3Polygon} from 'aave-address-book/GovernanceV3Polygon.sol';
import {MiscEthereum} from 'aave-address-book/MiscEthereum.sol';
import {IGovernanceCore, PayloadsControllerUtils} from 'aave-address-book/GovernanceV3.sol';
import {IVotingMachine} from 'src/interfaces/IVotingMachine.sol';
import {VoteResultDeliveryTestBase, Envelope, Transaction} from './VoteResultDeliveryTestBase.sol';
import {AaveV3Polygon_MaintenanceRaiseVoteResultGasLimit_20261214} from './AaveV3Polygon_MaintenanceRaiseVoteResultGasLimit_20261214.sol';

/**
 * @dev No Ethereum proposal votes on Polygon today: creates and activates one on the Eth->Pol portal,
 * builds the vote result envelope the Polygon VotingMachine would send, and replays it on Ethereum
 * under Osaka and Amsterdam with the Polygon VotingMachine's gas limit.
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261214_Multi_MaintenanceRaiseVoteResultGasLimit/VoteResultDeliveryPolygon.t.sol -vv
 */
contract VoteResultDeliveryPolygonTest is VoteResultDeliveryTestBase {
  uint128 internal constant FOR_VOTES = 500_000 ether;
  uint256 internal constant SYNTHETIC_NONCE = type(uint128).max;

  uint256 internal polygonFork;

  function setUp() public {
    polygonFork = vm.createFork(vm.rpcUrl('polygon'), 99031753);
    ethereumFork = vm.createFork(vm.rpcUrl('mainnet'), 26637500);
  }

  /// forge-config: default.hardfork = "osaka"
  function test_osaka_currentGasLimit_delivers() public {
    _checkDelivers({executePayload: false, expectedGasLimit: CURRENT_GAS_LIMIT});
  }

  /// forge-config: default.hardfork = "osaka"
  function test_osaka_newGasLimit_delivers() public {
    _checkDelivers({executePayload: true, expectedGasLimit: NEW_GAS_LIMIT});
  }

  /// forge-config: default.hardfork = "amsterdam"
  function test_amsterdam_currentGasLimit_firstConfirmationOutOfGas() public {
    _checkFirstConfirmationOutOfGas();
  }

  /// forge-config: default.hardfork = "amsterdam"
  function test_amsterdam_newGasLimit_delivers() public {
    _checkDelivers({executePayload: true, expectedGasLimit: NEW_GAS_LIMIT});
  }

  /// forge-config: default.hardfork = "amsterdam"
  function test_amsterdam_gapGasLimit_confirmsWithoutDelivery() public {
    _checkConfirmsWithoutDelivery();
  }

  function _originChainId() internal pure override returns (uint256) {
    return 137;
  }

  function _originCrossChainController() internal pure override returns (address) {
    return GovernanceV3Polygon.CROSS_CHAIN_CONTROLLER;
  }

  function _votingPortal() internal pure override returns (address) {
    return GovernanceV3Ethereum.VOTING_PORTAL_ETH_POL;
  }

  function _adapters() internal pure override returns (address[] memory adapters) {
    adapters = new address[](3);
    adapters[0] = ETH_CCIP_ADAPTER;
    adapters[1] = ETH_LZ_ADAPTER;
    adapters[2] = ETH_HL_ADAPTER;
  }

  function _voteResult(bool executePayload) internal override returns (VoteResult memory result) {
    vm.selectFork(polygonFork);
    if (executePayload) {
      GovV3Helpers.executePayload(
        vm,
        address(new AaveV3Polygon_MaintenanceRaiseVoteResultGasLimit_20261214())
      );
    }
    result.gasLimit = IVotingMachine(GovernanceV3Polygon.VOTING_MACHINE).getGasLimit();

    vm.selectFork(ethereumFork);
    result.proposalId = _createActiveProposal();

    result.envelope = Envelope({
      nonce: SYNTHETIC_NONCE,
      origin: GovernanceV3Polygon.VOTING_MACHINE,
      destination: GovernanceV3Ethereum.VOTING_PORTAL_ETH_POL,
      originChainId: 137,
      destinationChainId: 1,
      message: abi.encode(result.proposalId, FOR_VOTES, uint128(0))
    });
    result.encodedTransaction = abi.encode(
      Transaction({nonce: SYNTHETIC_NONCE, encodedEnvelope: abi.encode(result.envelope)})
    );
  }

  function _createActiveProposal() internal returns (uint256 proposalId) {
    PayloadsControllerUtils.Payload[] memory payloads = new PayloadsControllerUtils.Payload[](1);
    payloads[0] = PayloadsControllerUtils.Payload({
      chain: 137,
      accessLevel: PayloadsControllerUtils.AccessControl.Level_1,
      payloadsController: address(GovernanceV3Polygon.PAYLOADS_CONTROLLER),
      payloadId: 0
    });
    uint256 fee = GOVERNANCE.getCancellationFee();
    vm.deal(MiscEthereum.ECOSYSTEM_RESERVE, fee);
    vm.prank(MiscEthereum.ECOSYSTEM_RESERVE);
    proposalId = GOVERNANCE.createProposal{value: fee}(
      payloads,
      GovernanceV3Ethereum.VOTING_PORTAL_ETH_POL,
      keccak256('vote result delivery test')
    );

    IGovernanceCore.VotingConfig memory config = GOVERNANCE.getVotingConfig(
      PayloadsControllerUtils.AccessControl.Level_1
    );
    vm.warp(block.timestamp + config.coolDownBeforeVotingStart + 1);
    GOVERNANCE.activateVoting(proposalId);
    vm.warp(block.timestamp + config.votingDuration + 1);
  }
}
