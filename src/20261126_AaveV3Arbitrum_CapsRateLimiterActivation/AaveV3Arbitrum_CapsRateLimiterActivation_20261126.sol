// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {AaveV3Arbitrum, AaveV3ArbitrumAssets} from 'aave-address-book/AaveV3Arbitrum.sol';
import {MiscArbitrum} from 'aave-address-book/MiscArbitrum.sol';
import {ReserveConfiguration} from 'aave-v3-origin/contracts/protocol/libraries/configuration/ReserveConfiguration.sol';
import {DataTypes} from 'aave-v3-origin/contracts/protocol/libraries/types/DataTypes.sol';
import {IAgentHub, IAgentConfigurator} from '../interfaces/chaos-agents/IAgentHub.sol';
import {ICapsRangeValidationModule as IRvm} from '../interfaces/ICapsRangeValidationModule.sol';

/**
 * @dev LlamaGuard Caps contracts on Arbitrum, under the address book key names they move to once listed.
 *      Deployed from the LlamaRisk prod EOA and verified on Arbiscan.
 */
library ArbitrumLlamaGuardCaps {
  address internal constant LLAMARISK_RISK_ORACLE_ADMIN_SAFE =
    0x1a0267E9E5929a5914Ae9DbBf23Bc07B14365471;
  address internal constant LLAMARISK_CAPS_RISK_ORACLE = 0x556c75E6bbf0672bf3510b839Ad229450C474f23;
  address internal constant LLAMARISK_CAPS_RISK_ORACLE_ROUTER =
    0x74d8dd6CfCC3BeED9C4Db3fd6c4e471aD721d9F0;
  address internal constant LLAMARISK_CAPS_PARAMETER_REGISTRY =
    0x2662d3A9d07589DCAbAA10ea85F66572b51c260d;
  address internal constant LLAMARISK_CAPS_RANGE_VALIDATION_MODULE =
    0x039C0E59F728bA984dFAA96dFF977B977aA82Beb;
  address internal constant LLAMARISK_CAPS_REDUCER_ORACLE =
    0xC8D89bd6894C315Fb13bBD057357D1380771C181;
  address internal constant LLAMARISK_CAPS_RAISE_AGENT = 0x996126C29374EbBA1A3AC91c2564C29D0E634765;
  address internal constant LLAMARISK_CAPS_CUT_AGENT = 0x3Fe54E476007CB315B23284BC1064cCC01a1f666;
  address internal constant LLAMARISK_CAPS_BORROW_FORWARDER =
    0x6bDBAF2B3aCdA83391D1C30b58dD137C5767eAdd;
}

/**
 * @title Caps Rate Limiter Activation
 * @author LlamaRisk
 * - Snapshot: https://snapshot.box/#/s:aavedao.eth/proposal/0xd80bf15385e4f525108133bee1460b1907aabd1013b67821936fd52f3140793d
 * - Discussion: https://governance.aave.com/t/arfc-dynamic-caps-oracle-rate-limiter/26219
 */
contract AaveV3Arbitrum_CapsRateLimiterActivation_20261126 is IProposalGenericExecutor {
  using ReserveConfiguration for DataTypes.ReserveConfigurationMap;

  error UnexpectedAgentId(uint256 expected, uint256 actual);
  error NoLiveBorrowCap(address asset);

  /// @dev The AgentHub holds agents 0 to 2. The workflow and keeper configs name these ids, so the payload
  ///      reverts rather than wire the RVM to other ids if a registration lands first.
  uint256 public constant RAISE_AGENT_ID = 3;
  uint256 public constant CUT_AGENT_ID = 4;

  string public constant UPDATE_TYPE = 'BorrowCapUpdate_Core';
  uint256 public constant EXPIRATION_PERIOD = 1 minutes;
  uint256 public constant RAISE_DELAY = 30 minutes;

  uint16 public constant ALPHA_BPS = 10_00;
  uint16 public constant CUT_BAND_BPS = 10_00;
  uint16 public constant ALPHA_BPS_LIMIT = 20_00;
  uint16 public constant CUT_BAND_BPS_LIMIT = 20_00;
  uint16 public constant MAX_INCREASE_BPS = 50_00;
  uint40 public constant COOLDOWN = 1 days;

  /// @dev Buffer ceilings (maxHeadroom), whole tokens: $15M at Aave oracle prices of 15 Nov 2026.
  uint64 public constant WBTC_MAX_HEADROOM = 233;
  uint64 public constant WETH_MAX_HEADROOM = 8_282;
  uint64 public constant USDT_MAX_HEADROOM = 15_008_779;
  uint64 public constant USDCN_MAX_HEADROOM = 15_003_601;
  /// @dev wstETH borrowing is off, but eModes 3 and 5 allow it: an eMode borrow is checked against the
  ///      category only.
  uint64 public constant WSTETH_MAX_HEADROOM = 6_625;

  /// @dev Not borrowable today, listed so that a reserve re-enabled later is already rate limited. Their
  ///      caps are 1, so the hard maximum is 1 until governance raises it. Buffer ceilings: $15M at Aave
  ///      oracle prices of 26 Nov 2026. GHO stays with the Risk Stewards.
  uint64 public constant DAI_MAX_HEADROOM = 15_007_474;
  uint64 public constant LINK_MAX_HEADROOM = 1_636_027;
  uint64 public constant USDCE_MAX_HEADROOM = 15_001_800;
  uint64 public constant EURS_MAX_HEADROOM = 13_668_173;
  uint64 public constant MAI_MAX_HEADROOM = 15_739_769;
  uint64 public constant RETH_MAX_HEADROOM = 7_573;
  uint64 public constant LUSD_MAX_HEADROOM = 15_000_000;
  uint64 public constant FRAX_MAX_HEADROOM = 15_000_000;
  uint64 public constant ARB_MAX_HEADROOM = 133_219_653;
  uint64 public constant WEETH_MAX_HEADROOM = 8_034;
  uint64 public constant EZETH_MAX_HEADROOM = 8_173;
  uint64 public constant RSETH_MAX_HEADROOM = 8_209;
  uint64 public constant TBTC_MAX_HEADROOM = 248;
  /// @dev AAVE has no borrow cap (0), and a `maxCap` of 0 retires the entry, so its hard maximum is 1.
  uint64 public constant AAVE_MAX_CAP = 1;
  uint64 public constant AAVE_MAX_HEADROOM = 160_844;

  /// @dev USDG is not listed yet; aave-dao/aave-proposals-v3#1230 lists it with a 27,000,000 borrow cap and either
  ///      AIP can execute first. Not in the address book yet.
  address public constant USDG = 0x004B506865409877C9fA29bfb1ebA929984B9bbC;
  uint64 public constant USDG_MAX_CAP = 27_000_000;
  /// @dev $15M at $1.00002, the capped USDG/USD feed of the listing.
  uint64 public constant USDG_MAX_HEADROOM = 14_999_692;
  /// @dev Cuts wait this long after a listing, while the cap stays at most the listing cap.
  uint40 public constant USDG_ONBOARDING_PERIOD = 21 days;

  function execute() external {
    _grantRiskAdmin();
    _registerAgents();
    _configureRvm();
  }

  /// @dev Both agents and the forwarder write through the config engine by delegatecall, so the PoolConfigurator
  ///      sees them.
  function _grantRiskAdmin() internal {
    AaveV3Arbitrum.ACL_MANAGER.addRiskAdmin(ArbitrumLlamaGuardCaps.LLAMARISK_CAPS_RAISE_AGENT);
    AaveV3Arbitrum.ACL_MANAGER.addRiskAdmin(ArbitrumLlamaGuardCaps.LLAMARISK_CAPS_CUT_AGENT);
    // The forwarder raises a cap through the config engine too, for a Risk Council batch borrow.
    AaveV3Arbitrum.ACL_MANAGER.addRiskAdmin(ArbitrumLlamaGuardCaps.LLAMARISK_CAPS_BORROW_FORWARDER);
  }

  function _registerAgents() internal {
    _register(
      ArbitrumLlamaGuardCaps.LLAMARISK_CAPS_RAISE_AGENT,
      ArbitrumLlamaGuardCaps.LLAMARISK_CAPS_RISK_ORACLE,
      RAISE_DELAY,
      RAISE_AGENT_ID
    );
    _register(
      ArbitrumLlamaGuardCaps.LLAMARISK_CAPS_CUT_AGENT,
      ArbitrumLlamaGuardCaps.LLAMARISK_CAPS_REDUCER_ORACLE,
      0,
      CUT_AGENT_ID
    );
  }

  /// @dev Permissioned to the Router: only a routed CRE report can execute either agent.
  function _register(
    address agent,
    address riskOracle,
    uint256 minimumDelay,
    uint256 expectedId
  ) internal {
    address[] memory senders = new address[](1);
    senders[0] = ArbitrumLlamaGuardCaps.LLAMARISK_CAPS_RISK_ORACLE_ROUTER;
    uint256 id = IAgentHub(MiscArbitrum.AGENT_HUB).registerAgent(
      IAgentConfigurator.AgentRegistrationInput({
        admin: MiscArbitrum.PROTOCOL_GUARDIAN,
        riskOracle: riskOracle,
        isAgentEnabled: true,
        isAgentPermissioned: true,
        isMarketsFromAgentEnabled: true,
        agentAddress: agent,
        expirationPeriod: EXPIRATION_PERIOD,
        minimumDelay: minimumDelay,
        updateType: UPDATE_TYPE,
        agentContext: abi.encode(AaveV3Arbitrum.CONFIG_ENGINE),
        allowedMarkets: new address[](0),
        restrictedMarkets: new address[](0),
        permissionedSenders: senders
      })
    );
    if (id != expectedId) revert UnexpectedAgentId(expectedId, id);
  }

  function _configureRvm() internal {
    IRvm rvm = IRvm(ArbitrumLlamaGuardCaps.LLAMARISK_CAPS_RANGE_VALIDATION_MODULE);
    rvm.setAgent(RAISE_AGENT_ID, IRvm.Direction.RAISE);
    rvm.setAgent(CUT_AGENT_ID, IRvm.Direction.CUT);
    rvm.setBounds(
      IRvm.CapKind.BORROW,
      IRvm.Bounds({
        alphaBpsLimit: ALPHA_BPS_LIMIT,
        cutBandBpsLimit: CUT_BAND_BPS_LIMIT,
        maxIncreaseBps: MAX_INCREASE_BPS,
        cooldown: COOLDOWN
      })
    );

    _list(rvm, AaveV3ArbitrumAssets.WBTC_UNDERLYING, WBTC_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.WETH_UNDERLYING, WETH_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.USDT_UNDERLYING, USDT_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.USDCn_UNDERLYING, USDCN_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.wstETH_UNDERLYING, WSTETH_MAX_HEADROOM);

    _list(rvm, AaveV3ArbitrumAssets.DAI_UNDERLYING, DAI_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.LINK_UNDERLYING, LINK_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.USDCe_UNDERLYING, USDCE_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.EURS_UNDERLYING, EURS_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.MAI_UNDERLYING, MAI_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.rETH_UNDERLYING, RETH_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.LUSD_UNDERLYING, LUSD_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.FRAX_UNDERLYING, FRAX_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.ARB_UNDERLYING, ARB_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.weETH_UNDERLYING, WEETH_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.ezETH_UNDERLYING, EZETH_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.rsETH_UNDERLYING, RSETH_MAX_HEADROOM);
    _list(rvm, AaveV3ArbitrumAssets.tBTC_UNDERLYING, TBTC_MAX_HEADROOM);
    _setEntry(rvm, AaveV3ArbitrumAssets.AAVE_UNDERLYING, AAVE_MAX_CAP, AAVE_MAX_HEADROOM);
    _configureUsdg(rvm);
  }

  /// @dev The entry is set whether or not USDG is listed: before the listing it has no effect. If USDG is already
  ///      listed, the hard maximum is its live borrow cap and onboarding starts, so the first cut does not bring
  ///      the listing cap down. Onboarding has to follow the listing because it records the live cap.
  function _configureUsdg(IRvm rvm) internal {
    bool listed = AaveV3Arbitrum.POOL.getReserveAToken(USDG) != address(0);
    uint256 liveCap = listed ? AaveV3Arbitrum.POOL.getConfiguration(USDG).getBorrowCap() : 0;
    _setEntry(rvm, USDG, liveCap != 0 ? uint64(liveCap) : USDG_MAX_CAP, USDG_MAX_HEADROOM);
    if (listed) {
      rvm.setOnboarding(
        USDG,
        IRvm.CapKind.BORROW,
        uint40(block.timestamp) + USDG_ONBOARDING_PERIOD
      );
    }
  }

  /// @dev The hard maximum is the borrow cap at execution, so it stays the value the Risk Stewards set.
  function _list(IRvm rvm, address asset, uint64 maxHeadroom) internal {
    uint256 cap = AaveV3Arbitrum.POOL.getConfiguration(asset).getBorrowCap();
    if (cap == 0) revert NoLiveBorrowCap(asset); // maxCap 0 would retire the entry
    _setEntry(rvm, asset, uint64(cap), maxHeadroom);
  }

  function _setEntry(IRvm rvm, address asset, uint64 maxCap, uint64 maxHeadroom) internal {
    rvm.setRateLimitConfig(
      asset,
      IRvm.CapKind.BORROW,
      IRvm.RateLimitConfig({
        maxCap: maxCap,
        maxHeadroom: maxHeadroom,
        alphaBps: ALPHA_BPS,
        cutBandBps: CUT_BAND_BPS
      })
    );
  }
}
