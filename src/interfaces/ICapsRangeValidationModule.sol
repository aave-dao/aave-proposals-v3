// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title ICapsRangeValidationModule
 * @author LlamaRisk
 * @notice Owner setters and getters of the LlamaGuard Caps range validation module
 *         (`CapsRangeValidationModuleV3`) used by the activation payload and its tests.
 * @dev Adapted from https://github.com/llama-risk/llamaguard-contracts/blob/148c22b109247fe8f457ee13dc9bc1ca5b26fabb/src/caps-oracle/interfaces/ICapsRangeValidationModule.sol
 */
interface ICapsRangeValidationModule {
  enum CapKind {
    BORROW,
    SUPPLY
  }

  enum Direction {
    NONE,
    RAISE,
    CUT
  }

  struct AgentConfig {
    Direction direction;
    CapKind kind;
  }

  struct RateLimitConfig {
    uint64 maxCap; // hard maximum cap, whole tokens, at most 2^36 - 1
    uint64 maxHeadroom; // ceiling of the buffer, whole tokens. Floor is ceil(maxHeadroom / 25)
    uint16 alphaBps; // buffer as a share of debt
    uint16 cutBandBps; // a cut needs headroom above (1 + band) * buffer
  }

  struct KeyState {
    uint64 maxCap;
    uint64 maxHeadroom;
    uint16 alphaBps;
    uint16 cutBandBps;
    uint40 holdUntil; // cuts are rejected before it
    uint40 lastIncreaseAt; // last Risk Council raise of maxCap or maxHeadroom
    uint40 onboardingUntil; // no cuts before it while the cap is at most listingCap
    uint64 listingCap;
  }

  struct ReserveState {
    uint256 cap; // current cap, whole tokens. 0 means no cap
    uint256 usage; // whole tokens
    uint256 supplyBound; // whole tokens
    uint256 headroomTarget; // whole tokens
    uint256 raiseCap; // highest accepted raise
    uint256 cutFloor; // lowest accepted cut
    uint256 cutTrigger; // a cut needs cap > cutTrigger
    uint40 holdUntil; // end of the hold or of onboarding, unix seconds. 0 or past means no hold
    bool raiseBlocked; // reserve frozen or paused
    uint256 maxCap; // the maxCap the rule uses, at most the largest cap Aave stores
  }

  struct Bounds {
    uint16 alphaBpsLimit; // max alphaBps the Risk Council can set
    uint16 cutBandBpsLimit; // max cutBandBps the Risk Council can set
    uint16 maxIncreaseBps; // max Risk Council raise of maxCap or maxHeadroom per cooldown
    uint40 cooldown; // seconds between two Risk Council raises
  }

  function POOL() external view returns (address);

  function AGENT_HUB() external view returns (address);

  function riskCouncil() external view returns (address);

  function setAgent(uint256 agentId, Direction direction) external;

  function setBounds(CapKind kind, Bounds calldata bounds) external;

  function setRateLimitConfig(
    address asset,
    CapKind kind,
    RateLimitConfig calldata rateLimitConfig
  ) external;

  function setOnboarding(address asset, CapKind kind, uint40 until) external;

  function getAgent(uint256 agentId) external view returns (AgentConfig memory);

  function getKeyState(address asset, CapKind kind) external view returns (KeyState memory);

  function getBounds(CapKind kind) external view returns (Bounds memory);

  function getReserveState(address asset, CapKind kind) external view returns (ReserveState memory);
}
