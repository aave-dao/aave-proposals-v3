// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IExecutor} from 'aave-address-book/governance-v3/IExecutor.sol';
import {Errors} from 'aave-address-book/governance-v3/Errors.sol';
import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {GhoEthereum} from 'aave-address-book/GhoEthereum.sol';
import {GhoXLayer} from 'aave-address-book/GhoXLayer.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {IAaveGhoCcipBridge} from 'aave-helpers/src/bridges/ccip/interfaces/IAaveGhoCcipBridge.sol';
import {CCIPChainSelectors} from 'src/helpers/gho-launch/constants/CCIPChainSelectors.sol';
import {GhoCCIPChains} from 'src/helpers/gho-launch/constants/GhoCCIPChains.sol';
import {IUpgradeableLockReleaseTokenPool, IRateLimiter} from 'src/interfaces/ccip/IUpgradeableLockReleaseTokenPool.sol';
import {IGhoToken} from 'src/interfaces/IGhoToken.sol';

import {AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part1} from './AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part1.sol';
import {AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part2} from './AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part2.sol';

import {RemoteGSMLaunchXLayerSetup} from './setup/RemoteGSMLaunchXLayerSetup.sol';

/**
 * @dev Test for AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part2
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20260729_Multi_RemoteGSMLaunchXLayer/AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part2.t.sol -vv
 */
contract AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part2_Test is ProtocolV3TestBase {
  AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part1 internal part1;
  AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part2 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26624986);
    part1 = new AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part1();
    proposal = new AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part2();

    // Run Part 1 so the GHO_CCIP_TOKEN_POOL bridge limit and outbound rate limiter are
    // raised before any Part 2 test runs. Without this, Part 2's `IAaveGhoCcipBridge.send`
    // would revert (rate-limit exceeded). Mirrors the real on-chain sequencing.
    executePayload(vm, address(part1));
    vm.warp(block.timestamp + 1); // let the outbound rate limiter refill to capacity
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   */
  /// forge-config: default.isolate = true
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part2',
      AaveV3Ethereum.POOL,
      address(proposal)
    );
  }

  function test_directFacilitatorName() public {
    executePayload(vm, address(proposal));

    assertEq(
      IGhoToken(AaveV3EthereumAssets.GHO_UNDERLYING)
        .getFacilitator(proposal.DIRECT_FACILITATOR())
        .label,
      proposal.DIRECT_FACILITATOR_NAME(),
      'direct facilitator name mismatch'
    );
  }

  /// @dev Confirms GhoEthereum.GHO_CCIP_BRIDGE is the AaveGhoCcipBridge that carries the Ethereum -> XLayer GHO lane
  function test_ccipBridgeIdentity() public view {
    IAaveGhoCcipBridge bridge = IAaveGhoCcipBridge(GhoEthereum.GHO_CCIP_BRIDGE);

    assertEq(
      bridge.GHO_TOKEN(),
      AaveV3EthereumAssets.GHO_UNDERLYING,
      'bridge does not move mainnet GHO'
    );
    assertEq(
      bridge.COLLECTOR(),
      address(AaveV3Ethereum.COLLECTOR),
      'bridge collector is not the Ethereum Collector'
    );
    assertEq(
      bridge.ROUTER(),
      IUpgradeableLockReleaseTokenPool(GhoEthereum.GHO_CCIP_TOKEN_POOL).getRouter(),
      'bridge router is not the router GHO_CCIP_TOKEN_POOL is registered under'
    );
    assertEq(
      IUpgradeableLockReleaseTokenPool(GhoEthereum.GHO_CCIP_TOKEN_POOL).getToken(),
      AaveV3EthereumAssets.GHO_UNDERLYING,
      'GHO_CCIP_TOKEN_POOL does not serve mainnet GHO'
    );
  }

  function test_ccipBridgeDestinationChainSetUp() public {
    IAaveGhoCcipBridge bridge = IAaveGhoCcipBridge(GhoEthereum.GHO_CCIP_BRIDGE);

    IAaveGhoCcipBridge.RemoteChainConfig memory config = bridge.getDestinationRemoteConfig(
      CCIPChainSelectors.XLAYER
    );

    assertEq(config.destination, new bytes(0));
    assertEq(config.extraArgsOverride, new bytes(0));
    assertEq(config.gasLimit, 0);

    executePayload(vm, address(proposal));

    config = bridge.getDestinationRemoteConfig(CCIPChainSelectors.XLAYER);

    assertEq(config.destination, abi.encode(GhoXLayer.GHO_CCIP_BRIDGE));
    assertEq(config.extraArgsOverride, new bytes(0));
    assertEq(config.gasLimit, proposal.XLAYER_BRIDGE_GAS_LIMIT());
  }

  function test_bridgeLaneRestored() public {
    // setUp already executed Part 1, which raised the outbound rate limiter for the XLayer lane to
    // (capacity = TEMP_BRIDGE_CAPACITY, rate = TEMP_BRIDGE_CAPACITY - 1) and warped 1 second so
    // the bucket refilled to capacity.
    IRateLimiter.TokenBucket memory bucket = IUpgradeableLockReleaseTokenPool(
      GhoEthereum.GHO_CCIP_TOKEN_POOL
    ).getCurrentOutboundRateLimiterState(CCIPChainSelectors.XLAYER);

    assertEq(
      bucket.capacity,
      RemoteGSMLaunchXLayerSetup.TEMP_BRIDGE_CAPACITY,
      'pre-proposal outbound capacity should be raised to TEMP_BRIDGE_CAPACITY'
    );

    executePayload(vm, address(proposal));

    // The XLayer lane finishes restored to the standard config after executing the proposal.
    bucket = IUpgradeableLockReleaseTokenPool(GhoEthereum.GHO_CCIP_TOKEN_POOL)
      .getCurrentOutboundRateLimiterState(CCIPChainSelectors.XLAYER);

    assertEq(
      bucket.capacity,
      RemoteGSMLaunchXLayerSetup.DEFAULT_RATE_LIMITER_CAPACITY,
      'post-proposal outbound capacity should be restored to standard'
    );
    assertEq(
      bucket.rate,
      RemoteGSMLaunchXLayerSetup.DEFAULT_LIMITER_RATE,
      'post-proposal outbound rate should be restored to standard'
    );
    assertTrue(bucket.isEnabled, 'post-proposal outbound rate limiter should be enabled');

    // The proposal restores both outbound and inbound configs; assert inbound too.
    bucket = IUpgradeableLockReleaseTokenPool(GhoEthereum.GHO_CCIP_TOKEN_POOL)
      .getCurrentInboundRateLimiterState(CCIPChainSelectors.XLAYER);

    assertEq(
      bucket.capacity,
      RemoteGSMLaunchXLayerSetup.DEFAULT_RATE_LIMITER_CAPACITY,
      'post-proposal inbound capacity should be restored to standard'
    );
    assertEq(
      bucket.rate,
      RemoteGSMLaunchXLayerSetup.DEFAULT_LIMITER_RATE,
      'post-proposal inbound rate should be restored to standard'
    );
    assertTrue(bucket.isEnabled, 'post-proposal inbound rate limiter should be enabled');
  }

  function test_bridge() public {
    // setUp already executed Part 1, raising the bridge limit and outbound rate limiter
    // on the GHO_CCIP_TOKEN_POOL so Part 2's bridge step has the headroom it needs.
    IGhoToken.Facilitator memory facilitator = IGhoToken(AaveV3EthereumAssets.GHO_UNDERLYING)
      .getFacilitator(proposal.DIRECT_FACILITATOR());

    assertEq(facilitator.bucketCapacity, 0, 'facilitator should not be registered before proposal');
    assertEq(facilitator.bucketLevel, 0, 'facilitator bucket level should be 0 before proposal');

    // The payload runs via delegatecall from the executor, so the minted GHO and the bridge
    // allowance live on the executor, not on the payload contract.
    IERC20 gho = IERC20(AaveV3EthereumAssets.GHO_UNDERLYING);
    uint256 executorGhoBefore = gho.balanceOf(GovernanceV3Ethereum.EXECUTOR_LVL_1);
    assertEq(
      gho.allowance(GovernanceV3Ethereum.EXECUTOR_LVL_1, GhoEthereum.GHO_CCIP_BRIDGE),
      0,
      'executor should have no GHO allowance to the bridge before proposal'
    );
    uint256 bridgedAmountBefore = IUpgradeableLockReleaseTokenPool(GhoEthereum.GHO_CCIP_TOKEN_POOL)
      .getCurrentBridgedAmount();

    // messageId is unknown ahead of time, so leave the first indexed topic unchecked.
    vm.expectEmit(false, true, true, true, GhoEthereum.GHO_CCIP_BRIDGE);
    emit IAaveGhoCcipBridge.BridgeMessageInitiated(
      bytes32(0),
      CCIPChainSelectors.XLAYER,
      GovernanceV3Ethereum.EXECUTOR_LVL_1,
      RemoteGSMLaunchXLayerSetup.GHO_BRIDGE_AMOUNT
    );

    executePayload(vm, address(proposal));

    facilitator = IGhoToken(AaveV3EthereumAssets.GHO_UNDERLYING).getFacilitator(
      proposal.DIRECT_FACILITATOR()
    );

    assertEq(
      facilitator.bucketCapacity,
      RemoteGSMLaunchXLayerSetup.DIRECT_FACILITATOR_CAPACITY,
      'facilitator capacity not set to DIRECT_FACILITATOR_CAPACITY'
    );
    assertEq(
      facilitator.bucketLevel,
      RemoteGSMLaunchXLayerSetup.GHO_BRIDGE_AMOUNT,
      'facilitator bucket level should match bridged amount'
    );

    // All 25M minted to the executor left with the bridge send; nothing is left behind.
    assertEq(
      gho.balanceOf(GovernanceV3Ethereum.EXECUTOR_LVL_1),
      executorGhoBefore,
      'left over GHO on executor'
    );
    assertEq(
      gho.allowance(GovernanceV3Ethereum.EXECUTOR_LVL_1, GhoEthereum.GHO_CCIP_BRIDGE),
      0,
      'left over GHO allowance from executor to bridge'
    );

    // The 25M is locked in the Ethereum lock-release pool (counted against the bridge limit).
    assertEq(
      IUpgradeableLockReleaseTokenPool(GhoEthereum.GHO_CCIP_TOKEN_POOL).getCurrentBridgedAmount(),
      bridgedAmountBefore + RemoteGSMLaunchXLayerSetup.GHO_BRIDGE_AMOUNT,
      'bridged amount on the Ethereum pool should increase by the bridge amount'
    );
  }

  function test_revertsWithoutPart1() public {
    // Re-fork to discard setUp's Part 1. Contracts deployed in setUp do not exist on the new fork.
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26624986);
    proposal = new AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part2();

    // Without Part 1 the XLayer lane's outbound bucket is capped at its default capacity.
    IRateLimiter.TokenBucket memory bucket = IUpgradeableLockReleaseTokenPool(
      GhoEthereum.GHO_CCIP_TOKEN_POOL
    ).getCurrentOutboundRateLimiterState(CCIPChainSelectors.XLAYER);
    assertEq(bucket.capacity, RemoteGSMLaunchXLayerSetup.DEFAULT_RATE_LIMITER_CAPACITY);

    _assertBridgeSendRevertsOnRateLimit(bucket.tokens);
    _assertPart2RevertsAtBridgeSend();
  }

  function test_revertsInSameSecondAsPart1() public {
    // Re-fork to discard setUp's Part 1 + 1s warp, then run Part 1 and Part 2 in the same second.
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26624986);
    part1 = new AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part1();
    proposal = new AaveV3Ethereum_RemoteGSMLaunchXLayer_20260729_Part2();

    executePayload(vm, address(part1));

    // Part 1 raised the capacity, but the bucket only refills as time passes, so in the same
    // second it still holds the pre-Part 1 tokens (at most the 5M default).
    IRateLimiter.TokenBucket memory bucket = IUpgradeableLockReleaseTokenPool(
      GhoEthereum.GHO_CCIP_TOKEN_POOL
    ).getCurrentOutboundRateLimiterState(CCIPChainSelectors.XLAYER);
    assertEq(bucket.capacity, RemoteGSMLaunchXLayerSetup.TEMP_BRIDGE_CAPACITY);

    _assertBridgeSendRevertsOnRateLimit(bucket.tokens);
    _assertPart2RevertsAtBridgeSend();
  }

  /// @dev Pins the cause the executor hides: with the lane configured on the bridge, a 25M send
  /// fails the bridge's own rate-limit check against the outbound bucket's current tokens.
  /// State changes here are reverted by `vm.revertToState`, so the payload run that follows sees
  /// the untouched pre-execution state.
  function _assertBridgeSendRevertsOnRateLimit(uint256 availableTokens) internal {
    assertLt(availableTokens, RemoteGSMLaunchXLayerSetup.GHO_BRIDGE_AMOUNT);

    uint256 snapshot = vm.snapshotState();
    IAaveGhoCcipBridge bridge = IAaveGhoCcipBridge(GhoEthereum.GHO_CCIP_BRIDGE);

    vm.startPrank(GovernanceV3Ethereum.EXECUTOR_LVL_1);
    bridge.setDestinationChain(
      CCIPChainSelectors.XLAYER,
      abi.encode(GhoXLayer.GHO_CCIP_BRIDGE),
      bytes(''),
      proposal.XLAYER_BRIDGE_GAS_LIMIT()
    );
    vm.expectRevert(
      abi.encodeWithSelector(IAaveGhoCcipBridge.RateLimitExceeded.selector, availableTokens)
    );
    bridge.send(
      CCIPChainSelectors.XLAYER,
      RemoteGSMLaunchXLayerSetup.GHO_BRIDGE_AMOUNT,
      AaveV3EthereumAssets.LINK_UNDERLYING
    );
    vm.stopPrank();

    vm.revertToState(snapshot);
  }

  /// @dev Executes Part 2 the way the PayloadsController does and asserts it reverts at the bridge
  /// send. The executor reverts every failed action with FAILED_ACTION_EXECUTION and hides the
  /// cause; expectCall checks that execution reaches the send.
  function _assertPart2RevertsAtBridgeSend() internal {
    vm.expectCall(
      GhoEthereum.GHO_CCIP_BRIDGE,
      abi.encodeCall(
        IAaveGhoCcipBridge.send,
        (
          CCIPChainSelectors.XLAYER,
          RemoteGSMLaunchXLayerSetup.GHO_BRIDGE_AMOUNT,
          AaveV3EthereumAssets.LINK_UNDERLYING
        )
      )
    );
    vm.prank(address(GovernanceV3Ethereum.PAYLOADS_CONTROLLER));
    vm.expectRevert(bytes(Errors.FAILED_ACTION_EXECUTION));
    IExecutor(GovernanceV3Ethereum.EXECUTOR_LVL_1).executeTransaction(
      address(proposal),
      0,
      'execute()',
      '',
      true
    );
  }

  function test_otherLanesUntouched() public {
    // This proposal must not change any lane other than the single Ethereum <> XLayer lane. Iterate
    // every supported chain except XLayer (the lane the proposal temporarily widens and then restores),
    // snapshot both directions before and after execution, and assert the config is unchanged.
    // Part 1 (run in setUp) likewise only touches the XLayer lane, so a delta here would mean the proposal leaked
    // into an unrelated lane.
    // Ethereum is included in the list (the proposal's own chain), but there's no need to skip it.
    GhoCCIPChains.ChainInfo[] memory chains = GhoCCIPChains.getAllChainsExcept(
      CCIPChainSelectors.XLAYER,
      false
    );

    IRateLimiter.TokenBucket[] memory inboundBefore = new IRateLimiter.TokenBucket[](chains.length);
    IRateLimiter.TokenBucket[] memory outboundBefore = new IRateLimiter.TokenBucket[](
      chains.length
    );
    for (uint256 i = 0; i < chains.length; i++) {
      inboundBefore[i] = IUpgradeableLockReleaseTokenPool(GhoEthereum.GHO_CCIP_TOKEN_POOL)
        .getCurrentInboundRateLimiterState(chains[i].chainSelector);
      outboundBefore[i] = IUpgradeableLockReleaseTokenPool(GhoEthereum.GHO_CCIP_TOKEN_POOL)
        .getCurrentOutboundRateLimiterState(chains[i].chainSelector);
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < chains.length; i++) {
      _assertLaneUnchanged(chains[i].chainSelector, inboundBefore[i], outboundBefore[i]);
    }
  }

  /// @dev Asserts the inbound/outbound rate-limit config of `remoteChainSelector` matches the
  /// pre-execution snapshot (capacity, rate and isEnabled — the fields the proposal could change).
  function _assertLaneUnchanged(
    uint64 remoteChainSelector,
    IRateLimiter.TokenBucket memory inboundBefore,
    IRateLimiter.TokenBucket memory outboundBefore
  ) internal view {
    IRateLimiter.TokenBucket memory inboundAfter = IUpgradeableLockReleaseTokenPool(
      GhoEthereum.GHO_CCIP_TOKEN_POOL
    ).getCurrentInboundRateLimiterState(remoteChainSelector);
    assertEq(inboundAfter.capacity, inboundBefore.capacity, 'inbound capacity changed');
    assertEq(inboundAfter.rate, inboundBefore.rate, 'inbound rate changed');
    assertEq(inboundAfter.isEnabled, inboundBefore.isEnabled, 'inbound isEnabled changed');

    IRateLimiter.TokenBucket memory outboundAfter = IUpgradeableLockReleaseTokenPool(
      GhoEthereum.GHO_CCIP_TOKEN_POOL
    ).getCurrentOutboundRateLimiterState(remoteChainSelector);
    assertEq(outboundAfter.capacity, outboundBefore.capacity, 'outbound capacity changed');
    assertEq(outboundAfter.rate, outboundBefore.rate, 'outbound rate changed');
    assertEq(outboundAfter.isEnabled, outboundBefore.isEnabled, 'outbound isEnabled changed');
  }
}
