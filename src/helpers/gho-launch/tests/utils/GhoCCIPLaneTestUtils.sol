// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Vm} from 'forge-std/Vm.sol';
import {StdConstants} from 'forge-std/StdConstants.sol';
import {GhoCCIPChains} from 'src/helpers/gho-launch/constants/GhoCCIPChains.sol';
import {IUpgradeableLockReleaseTokenPool_1_5_1} from 'src/interfaces/ccip/tokenPool/IUpgradeableLockReleaseTokenPool.sol';
import {IRateLimiter} from 'src/interfaces/ccip/IRateLimiter.sol';

/**
 * @title GhoCCIPLaneTestUtils
 * @author TokenLogic
 * @notice Lane and rate limiter assertions shared by every GHO CCIP token pool test family:
 * the gho-launch base tests and the proposal tests that do not inherit them.
 * @dev Asserts through the forge-std cheatcodes, so callers need not inherit `Test`.
 * The pool functions used here have the same selectors on the burn-mint and lock-release pools.
 */
library GhoCCIPLaneTestUtils {
  Vm private constant vm = StdConstants.VM;

  /**
   * @notice Asserts that the pool's supported chains equal `expected`, in any order.
   * @dev The order is not checked: the pool stores its chains in an EnumerableSet, which reorders
   * them on removal. Compares chain selectors only. Remote token and remote pool addresses are
   * checked by `assertRemoteTokenAndPool`.
   * @param pool The address of the GHO CCIP token pool to check.
   * @param expected The expected chains, without duplicates.
   */
  function assertSupportedChains(
    address pool,
    GhoCCIPChains.ChainInfo[] memory expected
  ) internal view {
    uint64[] memory supported = IUpgradeableLockReleaseTokenPool_1_5_1(pool).getSupportedChains();
    vm.assertEq(supported.length, expected.length, 'Amount of supported chains mismatch');
    for (uint256 i = 0; i < expected.length; i++) {
      bool found;
      for (uint256 j = 0; j < supported.length && !found; j++) {
        found = supported[j] == expected[i].chainSelector;
      }
      vm.assertTrue(found, 'Supported chain mismatch');
    }
  }

  /**
   * @notice Asserts that the pool's remote token and first remote pool for `chain` are the GHO token
   * and the GHO CCIP token pool of that chain.
   * @dev Does not check the number of remote pools. Reverts with an index error if the lane has no remote pool.
   * @param pool The address of the GHO CCIP token pool to check.
   * @param chain The remote chain whose lane is checked.
   */
  function assertRemoteTokenAndPool(
    address pool,
    GhoCCIPChains.ChainInfo memory chain
  ) internal view {
    IUpgradeableLockReleaseTokenPool_1_5_1 tokenPool = IUpgradeableLockReleaseTokenPool_1_5_1(pool);
    vm.assertEq(
      tokenPool.getRemoteToken(chain.chainSelector),
      abi.encode(chain.ghoToken),
      'Remote token mismatch for supported chain'
    );
    vm.assertEq(
      tokenPool.getRemotePools(chain.chainSelector)[0],
      abi.encode(chain.ghoCCIPTokenPool),
      'Remote pool mismatch for supported chain'
    );
  }

  /**
   * @notice Returns a hash of the rate limit configuration of `pool` for every GhoCCIPChains lane,
   * excluding `ownChainSelector` and `skipChainSelector`.
   * @dev Lets a test prove that a payload changed no lane except `skipChainSelector`. Includes CCIP 1.6 lanes.
   * Covers the inbound and outbound rate limiters: enabled state, capacity and refill rate.
   * Does not cover `tokens` or `lastUpdated`, which change with time.
   * @param pool The address of the GHO CCIP token pool to hash.
   * @param ownChainSelector The chain selector of the pool's own chain, excluded from the hash.
   * @param skipChainSelector An additional chain selector to exclude from the hash; 0 excludes nothing more.
   * @return hash The hash of the rate limiter configurations.
   */
  function hashLanesConfig(
    address pool,
    uint64 ownChainSelector,
    uint64 skipChainSelector
  ) internal view returns (bytes32 hash) {
    GhoCCIPChains.ChainInfo[] memory chains = GhoCCIPChains.getAllChainsExcept(
      ownChainSelector,
      false
    );
    IUpgradeableLockReleaseTokenPool_1_5_1 tokenPool = IUpgradeableLockReleaseTokenPool_1_5_1(pool);
    for (uint256 i = 0; i < chains.length; i++) {
      uint64 selector = chains[i].chainSelector;
      if (selector == skipChainSelector) continue;
      IRateLimiter.TokenBucket memory inbound = tokenPool.getCurrentInboundRateLimiterState(
        selector
      );
      IRateLimiter.TokenBucket memory outbound = tokenPool.getCurrentOutboundRateLimiterState(
        selector
      );
      hash = keccak256(
        abi.encode(
          hash,
          selector,
          inbound.isEnabled,
          inbound.capacity,
          inbound.rate,
          outbound.isEnabled,
          outbound.capacity,
          outbound.rate
        )
      );
    }
  }

  /**
   * @notice Asserts the bucket's isEnabled, capacity and rate equal the given values.
   * @dev Does not check `tokens` or `lastUpdated`, which change with time.
   * @param bucket The token bucket to verify.
   * @param isEnabled The expected enabled state.
   * @param capacity The expected capacity, in token base units.
   * @param rate The expected refill rate, in token base units per second.
   */
  function assertRateLimiterConfig(
    IRateLimiter.TokenBucket memory bucket,
    bool isEnabled,
    uint128 capacity,
    uint128 rate
  ) internal pure {
    vm.assertEq(bucket.isEnabled, isEnabled, 'rate limiter isEnabled');
    vm.assertEq(bucket.capacity, capacity, 'rate limiter capacity');
    vm.assertEq(bucket.rate, rate, 'rate limiter rate');
  }

  /**
   * @notice Asserts the bucket's isEnabled, capacity and rate equal the given rate limiter config.
   * @dev Same checks as the overload above, for callers that hold an `IRateLimiter.Config`.
   * @param bucket The token bucket to verify.
   * @param expected The expected rate limiter config.
   */
  function assertRateLimiterConfig(
    IRateLimiter.TokenBucket memory bucket,
    IRateLimiter.Config memory expected
  ) internal pure {
    assertRateLimiterConfig(bucket, expected.isEnabled, expected.capacity, expected.rate);
  }
}
