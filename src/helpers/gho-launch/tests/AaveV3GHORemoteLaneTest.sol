// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IPool as IPool_CCIP} from 'src/interfaces/ccip/tokenPool/IPool.sol';
import {IClient} from 'src/interfaces/ccip/IClient.sol';
import {IInternal} from 'src/interfaces/ccip/IInternal.sol';
import {IRateLimiter} from 'src/interfaces/ccip/IRateLimiter.sol';
import {GhoCCIPChains} from '../constants/GhoCCIPChains.sol';
import {IOnRamp_1_6} from 'src/interfaces/ccip/IEVM2EVMOnRamp.sol';
import {ITypeAndVersion} from 'src/interfaces/ccip/ITypeAndVersion.sol';
import {Vm} from 'forge-std/Vm.sol';
import {AaveV3GHOLaneTest} from './AaveV3GHOLaneTest.sol';

abstract contract AaveV3GHORemoteLaneTest_PreExecution is AaveV3GHOLaneTest {
  constructor(
    GhoCCIPChains.ChainInfo memory localChainInfo,
    GhoCCIPChains.ChainInfo memory remoteChainInfo,
    string memory rpcAlias,
    uint256 blockNumber
  ) AaveV3GHOLaneTest(localChainInfo, remoteChainInfo, rpcAlias, blockNumber) {}

  // This test is not necessary but without it the compiler triggers stack too deep... very strange.
  function test_currentPoolConfig() public virtual {
    uint64[] memory supportedChains = LOCAL_TOKEN_POOL.getSupportedChains();

    for (uint256 i = 0; i < supportedChains.length; i++) {
      _assertAgainstSupportedChain(GhoCCIPChains.getChainInfoBySelector(supportedChains[i]));
    }
  }

  function _assertAgainstSupportedChain(
    GhoCCIPChains.ChainInfo memory supportedChain
  ) internal virtual {
    assertEq(
      LOCAL_TOKEN_POOL.getRemoteToken(supportedChain.chainSelector),
      abi.encode(supportedChain.ghoToken),
      'Remote token mismatch for supported chain'
    );

    assertEq(
      LOCAL_TOKEN_POOL.getRemotePools(supportedChain.chainSelector)[0],
      abi.encode(supportedChain.ghoCCIPTokenPool),
      'Remote pool mismatch for supported chain'
    );
  }
}

abstract contract BaseAaveV3GHORemoteLaneTest_PostExecution is AaveV3GHOLaneTest {
  event CCIPMessageSent(
    uint64 indexed destChainSelector,
    uint64 indexed sequenceNumber,
    IInternal.EVM2AnyRampMessage message
  );

  constructor(
    GhoCCIPChains.ChainInfo memory localChainInfo,
    GhoCCIPChains.ChainInfo memory remoteChainInfo,
    string memory rpcAlias,
    uint256 blockNumber
  ) AaveV3GHOLaneTest(localChainInfo, remoteChainInfo, rpcAlias, blockNumber) {}

  function setUp() public virtual override {
    super.setUp();
    _executePayload();
  }

  function _getLocalOutboundLaneToRemoteAddress() internal virtual returns (address) {
    return address(_localOutboundLaneToRemote());
  }

  function _getLocalInboundLaneFromRemoteAddress() internal virtual returns (address) {
    return address(_localInboundLaneFromRemote());
  }

  function _executePayload() internal virtual {
    executePayload(vm, address(proposal));
  }

  function _assertAgainstSupportedChain(
    GhoCCIPChains.ChainInfo memory supportedChain
  ) internal view virtual {
    assertEq(
      LOCAL_TOKEN_POOL.getRemoteToken(supportedChain.chainSelector),
      abi.encode(supportedChain.ghoToken),
      'Remote token mismatch for supported chain'
    );

    assertEq(
      LOCAL_TOKEN_POOL.getRemotePools(supportedChain.chainSelector).length,
      1,
      'Amount of remote pools mismatch for supported chain'
    );

    assertEq(
      LOCAL_TOKEN_POOL.getRemotePools(supportedChain.chainSelector)[0],
      abi.encode(supportedChain.ghoCCIPTokenPool),
      'Remote pool mismatch for supported chain'
    );
  }

  function _isEthLane_1_6() internal view returns (bool) {
    address onRamp = LOCAL_CCIP_ROUTER.getOnRamp(ETH_CHAIN_SELECTOR);
    return
      keccak256(bytes(ITypeAndVersion(onRamp).typeAndVersion())) ==
      keccak256(bytes('OnRamp 1.6.0'));
  }

  function _sendMessageToEth(uint256 amount, uint256 aliceBalance, uint256 bucketLevel) internal {
    (
      IClient.EVM2AnyMessage memory message,
      IInternal.EVM2EVMMessage memory eventArg
    ) = _getTokenMessage(
        CCIPSendParams({
          amount: amount,
          sender: alice,
          destChainSelector: ETH_CHAIN_SELECTOR,
          destToken: address(ETH_GHO_TOKEN)
        })
      );

    vm.expectEmit(address(LOCAL_TOKEN_POOL));
    emit Burned(address(_localOutboundLaneToEth()), amount);
    vm.expectEmit(address(_localOutboundLaneToEth()));
    emit CCIPSendRequested(eventArg);

    vm.prank(alice);
    LOCAL_CCIP_ROUTER.ccipSend{value: eventArg.feeTokenAmount}(ETH_CHAIN_SELECTOR, message);

    assertEq(LOCAL_GHO_TOKEN.balanceOf(alice), aliceBalance - amount);
    assertEq(
      LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel,
      bucketLevel - amount
    );
  }

  function _sendMessageToEth_1_6(
    uint256 amount,
    uint256 aliceBalance,
    uint256 bucketLevel
  ) internal {
    (
      IClient.EVM2AnyMessage memory message,
      IInternal.EVM2AnyRampMessage memory eventArg
    ) = _getTokenMessage_1_6(
        CCIPSendParams({
          amount: amount,
          sender: alice,
          destChainSelector: ETH_CHAIN_SELECTOR,
          destToken: address(ETH_GHO_TOKEN)
        })
      );

    IOnRamp_1_6 onRamp = IOnRamp_1_6(LOCAL_CCIP_ROUTER.getOnRamp(ETH_CHAIN_SELECTOR));
    uint64 sequenceNumber = onRamp.getExpectedNextSequenceNumber(ETH_CHAIN_SELECTOR);

    vm.expectEmit(address(LOCAL_TOKEN_POOL));
    emit Burned(address(onRamp), amount);
    vm.expectEmit(address(onRamp));
    emit CCIPMessageSent(ETH_CHAIN_SELECTOR, sequenceNumber, eventArg);

    vm.prank(alice);
    LOCAL_CCIP_ROUTER.ccipSend(ETH_CHAIN_SELECTOR, message);

    assertEq(LOCAL_GHO_TOKEN.balanceOf(alice), aliceBalance - amount);
    assertEq(
      LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel,
      bucketLevel - amount
    );
  }

  // OnRamp 2.0.0 emits a `CCIPMessageSent` whose body uses CCIP's compact custom encoding, so assert
  // the indexed lane + sender on the event (via recorded logs) instead of reconstructing the message.
  function _sendMessageToEth_2_0(
    uint256 amount,
    uint256 aliceBalance,
    uint256 bucketLevel
  ) internal {
    (IClient.EVM2AnyMessage memory message, ) = _buildUserMessage_1_6(
      CCIPSendParams({
        amount: amount,
        sender: alice,
        destChainSelector: ETH_CHAIN_SELECTOR,
        destToken: address(ETH_GHO_TOKEN)
      })
    );

    address onRamp = LOCAL_CCIP_ROUTER.getOnRamp(ETH_CHAIN_SELECTOR);

    vm.recordLogs();
    vm.prank(alice);
    LOCAL_CCIP_ROUTER.ccipSend(ETH_CHAIN_SELECTOR, message);

    _assertCCIPMessageSent_2_0(vm.getRecordedLogs(), onRamp, ETH_CHAIN_SELECTOR, alice);

    assertEq(LOCAL_GHO_TOKEN.balanceOf(alice), aliceBalance - amount);
    assertEq(
      LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel,
      bucketLevel - amount
    );
  }

  function test_currentPoolConfig() public view virtual {
    GhoCCIPChains.ChainInfo[] memory expectedSupportedChains = _expectedSupportedChains(false);

    assertEq(
      LOCAL_TOKEN_POOL.getSupportedChains().length,
      expectedSupportedChains.length,
      'Amount of supported chains mismatch'
    );

    for (uint256 i = 0; i < expectedSupportedChains.length; i++) {
      assertEq(
        LOCAL_TOKEN_POOL.getSupportedChains()[i],
        expectedSupportedChains[i].chainSelector,
        'Supported chain mismatch'
      );
      _assertAgainstSupportedChain(expectedSupportedChains[i]);
    }

    // Omit checking rate limit configs against other chains because it's dynamic and not an area of concern for this AIP
    _assertRateLimiterConfig(
      LOCAL_TOKEN_POOL.getCurrentInboundRateLimiterState(REMOTE_CHAIN_SELECTOR),
      _getRateLimiterConfig()
    );
    _assertRateLimiterConfig(
      LOCAL_TOKEN_POOL.getCurrentOutboundRateLimiterState(REMOTE_CHAIN_SELECTOR),
      _getRateLimiterConfig()
    );
  }

  function test_sendMessageToRemoteChainSucceeds(uint256 amount) public virtual {
    uint256 bridgeableAmount = _min(
      LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel,
      _ccipRateLimitCapacity()
    );
    amount = bound(amount, 1, bridgeableAmount);
    skip(_getOutboundRefillTime(amount)); // wait for the rate limiter to refill

    deal(address(LOCAL_GHO_TOKEN), alice, amount);
    vm.prank(alice);
    LOCAL_GHO_TOKEN.approve(address(LOCAL_CCIP_ROUTER), amount);

    uint256 aliceBalance = LOCAL_GHO_TOKEN.balanceOf(alice);
    uint256 bucketLevel = LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel;

    (
      IClient.EVM2AnyMessage memory message,
      IInternal.EVM2EVMMessage memory eventArg
    ) = _getTokenMessage(
        CCIPSendParams({
          amount: amount,
          sender: alice,
          destChainSelector: REMOTE_CHAIN_SELECTOR,
          destToken: address(REMOTE_GHO_TOKEN)
        })
      );

    vm.expectEmit(address(LOCAL_TOKEN_POOL));
    emit Burned(_getLocalOutboundLaneToRemoteAddress(), amount);
    vm.expectEmit(_getLocalOutboundLaneToRemoteAddress());
    emit CCIPSendRequested(eventArg);

    vm.prank(alice);
    LOCAL_CCIP_ROUTER.ccipSend{value: eventArg.feeTokenAmount}(REMOTE_CHAIN_SELECTOR, message);

    assertEq(LOCAL_GHO_TOKEN.balanceOf(alice), aliceBalance - amount);
    assertEq(
      LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel,
      bucketLevel - amount
    );
  }

  function test_sendMessageToEthSucceeds(uint256 amount) public virtual {
    vm.skip(LOCAL_CHAIN_SELECTOR == ETH_CHAIN_SELECTOR);

    IRateLimiter.TokenBucket memory ethRateLimits = LOCAL_TOKEN_POOL
      .getCurrentInboundRateLimiterState(ETH_CHAIN_SELECTOR);
    uint256 bridgeableAmount = _min(
      LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel,
      ethRateLimits.capacity
    );
    amount = bound(amount, 1, bridgeableAmount);
    skip(_getOutboundRefillTime(amount)); // wait for the rate limiter to refill

    deal(address(LOCAL_GHO_TOKEN), alice, amount);
    vm.prank(alice);
    LOCAL_GHO_TOKEN.approve(address(LOCAL_CCIP_ROUTER), amount);

    uint256 aliceBalance = LOCAL_GHO_TOKEN.balanceOf(alice);
    uint256 bucketLevel = LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel;

    if (_isOnRamp_2_0(LOCAL_CCIP_ROUTER.getOnRamp(ETH_CHAIN_SELECTOR))) {
      _sendMessageToEth_2_0(amount, aliceBalance, bucketLevel);
    } else if (_isEthLane_1_6()) {
      _sendMessageToEth_1_6(amount, aliceBalance, bucketLevel);
    } else {
      _sendMessageToEth(amount, aliceBalance, bucketLevel);
    }
  }

  function test_offRampViaRemoteChainSucceeds(uint256 amount) public virtual {
    (uint256 bucketCapacity, uint256 bucketLevel) = LOCAL_GHO_TOKEN.getFacilitatorBucket(
      address(LOCAL_TOKEN_POOL)
    );
    uint256 mintAbleAmount = _min(bucketCapacity - bucketLevel, _ccipRateLimitCapacity());
    amount = bound(amount, 1, mintAbleAmount);
    skip(_getInboundRefillTime(amount));

    uint256 aliceBalance = LOCAL_GHO_TOKEN.balanceOf(alice);

    vm.expectEmit(address(LOCAL_TOKEN_POOL));
    emit Minted(_getLocalInboundLaneFromRemoteAddress(), alice, amount);

    vm.prank(_getLocalInboundLaneFromRemoteAddress());
    LOCAL_TOKEN_POOL.releaseOrMint(
      IPool_CCIP.ReleaseOrMintInV1({
        originalSender: abi.encode(alice),
        remoteChainSelector: REMOTE_CHAIN_SELECTOR,
        receiver: alice,
        amount: amount,
        localToken: address(LOCAL_GHO_TOKEN),
        sourcePoolAddress: abi.encode(address(REMOTE_TOKEN_POOL)),
        sourcePoolData: new bytes(0),
        offchainTokenData: new bytes(0)
      })
    );

    assertEq(
      LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel,
      bucketLevel + amount
    );
    assertEq(LOCAL_GHO_TOKEN.balanceOf(alice), aliceBalance + amount);
  }

  function test_offRampViaEthSucceeds(uint256 amount) public virtual {
    vm.skip(LOCAL_CHAIN_SELECTOR == ETH_CHAIN_SELECTOR);

    (uint256 bucketCapacity, uint256 bucketLevel) = LOCAL_GHO_TOKEN.getFacilitatorBucket(
      address(LOCAL_TOKEN_POOL)
    );
    IRateLimiter.TokenBucket memory rateLimits = LOCAL_TOKEN_POOL.getCurrentInboundRateLimiterState(
      ETH_CHAIN_SELECTOR
    );
    uint256 mintAbleAmount = _min(bucketCapacity - bucketLevel, rateLimits.tokens);
    amount = bound(amount, 1, mintAbleAmount);
    skip(_getInboundRefillTime(amount));

    uint256 aliceBalance = LOCAL_GHO_TOKEN.balanceOf(alice);

    vm.expectEmit(address(LOCAL_TOKEN_POOL));
    emit Minted(address(_localInboundLaneFromEthAny()), alice, amount);

    vm.prank(address(_localInboundLaneFromEthAny()));
    LOCAL_TOKEN_POOL.releaseOrMint(
      IPool_CCIP.ReleaseOrMintInV1({
        originalSender: abi.encode(alice),
        remoteChainSelector: ETH_CHAIN_SELECTOR,
        receiver: alice,
        amount: amount,
        localToken: address(LOCAL_GHO_TOKEN),
        sourcePoolAddress: abi.encode(address(ETH_TOKEN_POOL)),
        sourcePoolData: new bytes(0),
        offchainTokenData: new bytes(0)
      })
    );

    assertEq(
      LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel,
      bucketLevel + amount
    );
    assertEq(LOCAL_GHO_TOKEN.balanceOf(alice), aliceBalance + amount);
  }

  function test_cannotUseRemoteChainOffRampForEthMessages() public virtual {
    vm.skip(LOCAL_CHAIN_SELECTOR == ETH_CHAIN_SELECTOR);

    uint256 amount = 100e18;
    skip(_getInboundRefillTime(amount));

    address offRamp = _getLocalInboundLaneFromRemoteAddress();

    vm.prank(offRamp);
    vm.expectRevert(abi.encodeWithSelector(CallerIsNotARampOnRouter.selector, offRamp));
    LOCAL_TOKEN_POOL.releaseOrMint(
      IPool_CCIP.ReleaseOrMintInV1({
        originalSender: abi.encode(alice),
        remoteChainSelector: ETH_CHAIN_SELECTOR,
        receiver: alice,
        amount: amount,
        localToken: address(LOCAL_GHO_TOKEN),
        sourcePoolAddress: abi.encode(address(ETH_TOKEN_POOL)),
        sourcePoolData: new bytes(0),
        offchainTokenData: new bytes(0)
      })
    );
  }

  function test_cannotOffRampOtherChainMessages() public virtual {
    uint256 amount = 100e18;
    skip(_getInboundRefillTime(amount));

    bytes memory ethTokenPoolEncoded = abi.encode(address(ETH_TOKEN_POOL));

    vm.prank(_getLocalInboundLaneFromRemoteAddress());
    vm.expectRevert(abi.encodeWithSelector(InvalidSourcePoolAddress.selector, ethTokenPoolEncoded));
    LOCAL_TOKEN_POOL.releaseOrMint(
      IPool_CCIP.ReleaseOrMintInV1({
        originalSender: abi.encode(alice),
        remoteChainSelector: REMOTE_CHAIN_SELECTOR,
        receiver: alice,
        amount: amount,
        localToken: address(LOCAL_GHO_TOKEN),
        sourcePoolAddress: ethTokenPoolEncoded,
        sourcePoolData: new bytes(0),
        offchainTokenData: new bytes(0)
      })
    );

    bytes memory remoteTokenPoolEncoded = abi.encode(address(REMOTE_TOKEN_POOL));

    vm.prank(address(_localInboundLaneFromEthAny()));
    vm.expectRevert(
      abi.encodeWithSelector(InvalidSourcePoolAddress.selector, remoteTokenPoolEncoded)
    );
    LOCAL_TOKEN_POOL.releaseOrMint(
      IPool_CCIP.ReleaseOrMintInV1({
        originalSender: abi.encode(alice),
        remoteChainSelector: ETH_CHAIN_SELECTOR,
        receiver: alice,
        amount: amount,
        localToken: address(LOCAL_GHO_TOKEN),
        sourcePoolAddress: remoteTokenPoolEncoded,
        sourcePoolData: new bytes(0),
        offchainTokenData: new bytes(0)
      })
    );
  }
}

abstract contract AaveV3GHORemoteLaneTest_PostExecution is
  BaseAaveV3GHORemoteLaneTest_PostExecution
{
  constructor(
    GhoCCIPChains.ChainInfo memory localChainInfo,
    GhoCCIPChains.ChainInfo memory remoteChainInfo,
    string memory rpcAlias,
    uint256 blockNumber
  )
    BaseAaveV3GHORemoteLaneTest_PostExecution(
      localChainInfo,
      remoteChainInfo,
      rpcAlias,
      blockNumber
    )
  {}

  function setUp() public virtual override {
    super.setUp();
  }

  function test_sendMessageToRemoteChainSucceeds(uint256 amount) public override {
    uint256 bridgeableAmount = _min(
      LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel,
      _ccipRateLimitCapacity()
    );
    amount = bound(amount, 1, bridgeableAmount);
    skip(_getOutboundRefillTime(amount)); // wait for the rate limiter to refill

    deal(address(LOCAL_GHO_TOKEN), alice, amount);
    vm.prank(alice);
    LOCAL_GHO_TOKEN.approve(address(LOCAL_CCIP_ROUTER), amount);

    uint256 aliceBalance = LOCAL_GHO_TOKEN.balanceOf(alice);
    uint256 bucketLevel = LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel;

    (
      IClient.EVM2AnyMessage memory message,
      IInternal.EVM2EVMMessage memory eventArg
    ) = _getTokenMessage(
        CCIPSendParams({
          amount: amount,
          sender: alice,
          destChainSelector: REMOTE_CHAIN_SELECTOR,
          destToken: address(REMOTE_GHO_TOKEN)
        })
      );

    vm.expectEmit(address(LOCAL_TOKEN_POOL));
    emit Burned(_getLocalOutboundLaneToRemoteAddress(), amount);
    vm.expectEmit(_getLocalOutboundLaneToRemoteAddress());
    emit CCIPSendRequested(eventArg);

    vm.prank(alice);
    LOCAL_CCIP_ROUTER.ccipSend{value: eventArg.feeTokenAmount}(REMOTE_CHAIN_SELECTOR, message);

    assertEq(LOCAL_GHO_TOKEN.balanceOf(alice), aliceBalance - amount);
    assertEq(
      LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel,
      bucketLevel - amount
    );
  }
}

abstract contract AaveV3GHORemoteLane_1_6_Test_PostExecution is
  BaseAaveV3GHORemoteLaneTest_PostExecution
{
  constructor(
    GhoCCIPChains.ChainInfo memory localChainInfo,
    GhoCCIPChains.ChainInfo memory remoteChainInfo,
    string memory rpcAlias,
    uint256 blockNumber
  )
    BaseAaveV3GHORemoteLaneTest_PostExecution(
      localChainInfo,
      remoteChainInfo,
      rpcAlias,
      blockNumber
    )
  {}

  function setUp() public virtual override {
    super.setUp();
  }

  function _getLocalOutboundLaneToRemoteAddress() internal view override returns (address) {
    return address(_localOutboundLaneToRemote_1_6());
  }

  function _getLocalInboundLaneFromRemoteAddress() internal view override returns (address) {
    return address(_localInboundLaneFromRemote_1_6());
  }

  function test_cannotUseRemoteChainOffRampForEthMessages() public override {
    // In CCIP 1.6, the singleton OffRamp handles all source chains,
    // so it is a valid offRamp for both ETH and remote chain selectors.
    // This access control test only applies to 1.5 dedicated offRamps.
    vm.skip(true);
  }

  function test_sendMessageToRemoteChainSucceeds(uint256 amount) public override {
    uint256 bridgeableAmount = _min(
      LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel,
      _ccipRateLimitCapacity()
    );
    amount = bound(amount, 1, bridgeableAmount);
    skip(_getOutboundRefillTime(amount)); // wait for the rate limiter to refill

    deal(address(LOCAL_GHO_TOKEN), alice, amount);
    vm.prank(alice);
    LOCAL_GHO_TOKEN.approve(address(LOCAL_CCIP_ROUTER), amount);

    uint256 aliceBalance = LOCAL_GHO_TOKEN.balanceOf(alice);
    uint256 bucketLevel = LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel;

    address onRamp = LOCAL_CCIP_ROUTER.getOnRamp(REMOTE_CHAIN_SELECTOR);

    if (_isOnRamp_2_0(onRamp)) {
      (IClient.EVM2AnyMessage memory message, ) = _buildUserMessage_1_6(
        CCIPSendParams({
          amount: amount,
          sender: alice,
          destChainSelector: REMOTE_CHAIN_SELECTOR,
          destToken: address(REMOTE_GHO_TOKEN)
        })
      );

      vm.recordLogs();
      vm.prank(alice);
      LOCAL_CCIP_ROUTER.ccipSend(REMOTE_CHAIN_SELECTOR, message);

      _assertCCIPMessageSent_2_0(vm.getRecordedLogs(), onRamp, REMOTE_CHAIN_SELECTOR, alice);
    } else {
      (
        IClient.EVM2AnyMessage memory message,
        IInternal.EVM2AnyRampMessage memory eventArg
      ) = _getTokenMessage_1_6(
          CCIPSendParams({
            amount: amount,
            sender: alice,
            destChainSelector: REMOTE_CHAIN_SELECTOR,
            destToken: address(REMOTE_GHO_TOKEN)
          })
        );

      uint64 sequenceNumber = IOnRamp_1_6(onRamp).getExpectedNextSequenceNumber(
        REMOTE_CHAIN_SELECTOR
      );

      vm.expectEmit(address(LOCAL_TOKEN_POOL));
      emit Burned(_getLocalOutboundLaneToRemoteAddress(), amount);
      vm.expectEmit(_getLocalOutboundLaneToRemoteAddress());
      emit CCIPMessageSent(REMOTE_CHAIN_SELECTOR, sequenceNumber, eventArg);

      vm.prank(alice);
      LOCAL_CCIP_ROUTER.ccipSend(REMOTE_CHAIN_SELECTOR, message);
    }

    assertEq(LOCAL_GHO_TOKEN.balanceOf(alice), aliceBalance - amount);
    assertEq(
      LOCAL_GHO_TOKEN.getFacilitator(address(LOCAL_TOKEN_POOL)).bucketLevel,
      bucketLevel - amount
    );
  }
}
