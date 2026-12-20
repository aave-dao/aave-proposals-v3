// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {MiscEthereum} from 'aave-address-book/MiscEthereum.sol';
import {ReserveConfiguration} from 'aave-v3-origin/contracts/protocol/libraries/configuration/ReserveConfiguration.sol';
import {DataTypes} from 'aave-v3-origin/contracts/protocol/libraries/types/DataTypes.sol';
import {IAgentHub, IAgentConfigurator} from '../interfaces/chaos-agents/IAgentHub.sol';
import {ICapsRangeValidationModule as IRvm} from '../interfaces/ICapsRangeValidationModule.sol';

/**
 * @title Caps Rate Limiter Activation
 * @author LlamaRisk
 * - Snapshot: https://snapshot.box/#/s:aavedao.eth/proposal/0xd80bf15385e4f525108133bee1460b1907aabd1013b67821936fd52f3140793d
 * - Discussion: https://governance.aave.com/t/arfc-dynamic-caps-oracle-rate-limiter/26219
 */
contract AaveV3Ethereum_CapsRateLimiterActivation_20261209 is IProposalGenericExecutor {
  using ReserveConfiguration for DataTypes.ReserveConfigurationMap;

  error UnexpectedAgentId(uint256 expected, uint256 actual);
  error NoLiveBorrowCap(address asset);

  /// @dev The AgentHub holds agents 0 to 6. The workflow and keeper configs name these ids, so the payload
  ///      reverts rather than wire the RVM to other ids if a registration lands first.
  uint256 public constant RAISE_AGENT_ID = 7;
  uint256 public constant CUT_AGENT_ID = 8;

  /// @dev Both deployed agents return this update type.
  string public constant UPDATE_TYPE = 'BorrowCapUpdate_Core';
  uint256 public constant EXPIRATION_PERIOD = 1 minutes;
  uint256 public constant RAISE_DELAY = 30 minutes;

  /// @dev Buffer share (alpha) and cut band, the same for every reserve as on Arbitrum.
  uint16 public constant ALPHA_BPS = 10_00;
  uint16 public constant CUT_BAND_BPS = 10_00;

  /// @dev Risk Council limits (setBounds, borrow caps).
  uint16 public constant ALPHA_BPS_LIMIT = 20_00;
  uint16 public constant CUT_BAND_BPS_LIMIT = 20_00;
  uint16 public constant MAX_INCREASE_BPS = 50_00;
  uint40 public constant COOLDOWN = 1 days;

  // Hard maximum: as on Arbitrum, `_list` sets it to each reserve's borrow cap at execution.

  // Buffer ceilings (maxHeadroom), whole tokens: L_max ($15M) at Aave oracle prices of Ethereum block
  // 26,656,635 (18 December 2026), rounded down. As on Arbitrum, the floor is a 25th of the ceiling.

  /// @dev Borrowable today.
  uint64 public constant WETH_MAX_HEADROOM = 10_538;
  /// @dev wstETH borrowing is off, but eModes 22 and 26 allow it: an eMode borrow is checked against the
  ///      category only.
  uint64 public constant WSTETH_MAX_HEADROOM = 8_416;
  uint64 public constant WBTC_MAX_HEADROOM = 337;
  uint64 public constant USDC_MAX_HEADROOM = 15_002_424;
  uint64 public constant DAI_MAX_HEADROOM = 15_006_753;
  uint64 public constant LINK_MAX_HEADROOM = 1_999_682;
  uint64 public constant USDT_MAX_HEADROOM = 15_016_825;
  uint64 public constant PYUSD_MAX_HEADROOM = 15_000_473;
  uint64 public constant USDE_MAX_HEADROOM = 15_016_825;
  uint64 public constant CBBTC_MAX_HEADROOM = 337;
  uint64 public constant USDS_MAX_HEADROOM = 15_000_817;
  uint64 public constant RLUSD_MAX_HEADROOM = 15_000_593;
  uint64 public constant USDTB_MAX_HEADROOM = 15_000_000;
  uint64 public constant EURC_MAX_HEADROOM = 13_976_017;
  uint64 public constant USDG_MAX_HEADROOM = 14_999_550;
  uint64 public constant CIRBTC_MAX_HEADROOM = 337;
  /// @dev $15M at $1.00, the fixed USAT/USD feed of the listing.
  uint64 public constant USAT_MAX_HEADROOM = 15_000_000;
  /// @dev Cuts wait this long after activation while the cap stays at most the listing cap, as on Arbitrum for
  ///      USDG. Without it the first cut would bring the listing cap down to one buffer above debt.
  uint40 public constant USAT_ONBOARDING_PERIOD = 21 days;

  /// @dev Not borrowable today (frozen, borrowing disabled with no eMode allowing it, or a borrow cap of 1),
  ///      listed so that a reserve re-enabled later is already rate limited.
  uint64 public constant CBETH_MAX_HEADROOM = 9_189;
  uint64 public constant RETH_MAX_HEADROOM = 8_945;
  uint64 public constant LUSD_MAX_HEADROOM = 15_000_000;
  uint64 public constant CRV_MAX_HEADROOM = 117_218_471;
  uint64 public constant MKR_MAX_HEADROOM = 14_771;
  uint64 public constant SNX_MAX_HEADROOM = 133_570_792;
  uint64 public constant BAL_MAX_HEADROOM = 112_191_473;
  uint64 public constant UNI_MAX_HEADROOM = 3_768_412;
  uint64 public constant LDO_MAX_HEADROOM = 73_204_820;
  uint64 public constant ENS_MAX_HEADROOM = 5_240_559;
  uint64 public constant ONE_INCH_MAX_HEADROOM = 317_438_550;
  uint64 public constant FRAX_MAX_HEADROOM = 15_000_000;
  uint64 public constant RPL_MAX_HEADROOM = 8_651_516;
  uint64 public constant SDAI_MAX_HEADROOM = 12_671_016;
  uint64 public constant STG_MAX_HEADROOM = 54_864_667;
  uint64 public constant KNC_MAX_HEADROOM = 107_142_857;
  uint64 public constant FXS_MAX_HEADROOM = 42_111_173;
  uint64 public constant CRVUSD_MAX_HEADROOM = 15_056_073;
  uint64 public constant WEETH_MAX_HEADROOM = 9_487;
  uint64 public constant OSETH_MAX_HEADROOM = 9_710;
  uint64 public constant ETHX_MAX_HEADROOM = 9_547;
  uint64 public constant TBTC_MAX_HEADROOM = 337;
  uint64 public constant RSETH_MAX_HEADROOM = 9_695;
  uint64 public constant LBTC_MAX_HEADROOM = 335;
  uint64 public constant EBTC_MAX_HEADROOM = 336;
  uint64 public constant PT_EUSDE_29MAY2025_MAX_HEADROOM = 15_016_825;
  uint64 public constant PT_SUSDE_31JUL2025_MAX_HEADROOM = 15_016_825;
  uint64 public constant PT_USDE_31JUL2025_MAX_HEADROOM = 15_016_825;
  uint64 public constant PT_EUSDE_14AUG2025_MAX_HEADROOM = 15_016_825;
  uint64 public constant EUSDE_MAX_HEADROOM = 15_016_825;
  uint64 public constant FBTC_MAX_HEADROOM = 337;
  uint64 public constant PT_SUSDE_25SEP2025_MAX_HEADROOM = 15_016_825;
  uint64 public constant PT_USDE_25SEP2025_MAX_HEADROOM = 15_016_825;
  uint64 public constant EZETH_MAX_HEADROOM = 9_653;
  uint64 public constant XAUT_MAX_HEADROOM = 4_115;
  uint64 public constant PT_SUSDE_27NOV2025_MAX_HEADROOM = 15_016_825;
  uint64 public constant PT_USDE_27NOV2025_MAX_HEADROOM = 15_016_825;
  uint64 public constant PT_USDE_5FEB2026_MAX_HEADROOM = 15_016_825;
  uint64 public constant PT_SUSDE_5FEB2026_MAX_HEADROOM = 15_016_825;
  uint64 public constant MUSD_MAX_HEADROOM = 15_000_000;
  uint64 public constant SYRUPUSDT_MAX_HEADROOM = 12_970_922;
  uint64 public constant PT_USDE_7MAY2026_MAX_HEADROOM = 15_016_825;
  uint64 public constant PT_SUSDE_7MAY2026_MAX_HEADROOM = 15_016_825;
  uint64 public constant PT_SRUSDE_2APR2026_MAX_HEADROOM = 15_016_825;
  uint64 public constant BTCB_MAX_HEADROOM = 337;
  uint64 public constant PT_SRUSDE_25JUN2026_MAX_HEADROOM = 15_016_825;
  uint64 public constant PT_USDG_28MAY2026_MAX_HEADROOM = 14_999_550;
  uint64 public constant PT_SRUSDE_22OCT2026_MAX_HEADROOM = 15_016_825;
  /// @dev No borrow cap (0), and a `maxCap` of 0 retires the entry, so the hard maximum is set to 1, as for AAVE
  ///      on Arbitrum.
  uint64 public constant AAVE_MAX_CAP = 1;
  uint64 public constant AAVE_MAX_HEADROOM = 163_905;
  uint64 public constant SUSDE_MAX_CAP = 1;
  uint64 public constant SUSDE_MAX_HEADROOM = 11_878_835;
  uint64 public constant TETH_MAX_CAP = 1;
  uint64 public constant TETH_MAX_HEADROOM = 8_345;

  function execute() external {
    _grantRiskAdmin();
    _registerAgents();
    _configureRvm();
  }

  /// @dev Both agents and the forwarder write through the config engine by delegatecall, so the PoolConfigurator
  ///      sees them.
  function _grantRiskAdmin() internal {
    AaveV3Ethereum.ACL_MANAGER.addRiskAdmin(MiscEthereum.LLAMARISK_CAPS_RAISE_AGENT);
    AaveV3Ethereum.ACL_MANAGER.addRiskAdmin(MiscEthereum.LLAMARISK_CAPS_CUT_AGENT);
    // The forwarder raises a cap through the config engine too, for a Risk Council batch borrow.
    AaveV3Ethereum.ACL_MANAGER.addRiskAdmin(MiscEthereum.LLAMARISK_CAPS_BORROW_FORWARDER);
  }

  function _registerAgents() internal {
    _register(
      MiscEthereum.LLAMARISK_CAPS_RAISE_AGENT,
      MiscEthereum.LLAMARISK_CAPS_RISK_ORACLE,
      RAISE_DELAY,
      RAISE_AGENT_ID
    );
    _register(
      MiscEthereum.LLAMARISK_CAPS_CUT_AGENT,
      MiscEthereum.LLAMARISK_CAPS_REDUCER_ORACLE,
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
    senders[0] = MiscEthereum.LLAMARISK_RISK_ORACLE_ROUTER;
    uint256 id = IAgentHub(MiscEthereum.AGENT_HUB).registerAgent(
      IAgentConfigurator.AgentRegistrationInput({
        admin: MiscEthereum.PROTOCOL_GUARDIAN,
        riskOracle: riskOracle,
        isAgentEnabled: true,
        isAgentPermissioned: true,
        isMarketsFromAgentEnabled: true,
        agentAddress: agent,
        expirationPeriod: EXPIRATION_PERIOD,
        minimumDelay: minimumDelay,
        updateType: UPDATE_TYPE,
        agentContext: abi.encode(AaveV3Ethereum.CONFIG_ENGINE),
        allowedMarkets: new address[](0),
        restrictedMarkets: new address[](0),
        permissionedSenders: senders
      })
    );
    if (id != expectedId) revert UnexpectedAgentId(expectedId, id);
  }

  function _configureRvm() internal {
    IRvm rvm = IRvm(MiscEthereum.LLAMARISK_CAPS_RANGE_VALIDATION_MODULE);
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

    // GHO is left out: its supply cap of 1 would block it (the module bounds a borrow cap by the supply cap, so a
    // cut could bring the GHO cap down to debt), and its borrow cap is managed by the GHO Aave Steward. The other 68
    // Core reserves are listed below.
    // As on Arbitrum, the 39 frozen reserves with a supply cap of 1 are listed too, with a hard maximum of 1: the
    // module neither raises nor cuts a cap of 1.

    _list(rvm, AaveV3EthereumAssets.WETH_UNDERLYING, WETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.wstETH_UNDERLYING, WSTETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.WBTC_UNDERLYING, WBTC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.USDC_UNDERLYING, USDC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.DAI_UNDERLYING, DAI_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.LINK_UNDERLYING, LINK_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.USDT_UNDERLYING, USDT_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PYUSD_UNDERLYING, PYUSD_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.USDe_UNDERLYING, USDE_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.cbBTC_UNDERLYING, CBBTC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.USDS_UNDERLYING, USDS_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.RLUSD_UNDERLYING, RLUSD_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.USDtb_UNDERLYING, USDTB_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.EURC_UNDERLYING, EURC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.USDG_UNDERLYING, USDG_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.cirBTC_UNDERLYING, CIRBTC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.USAT_UNDERLYING, USAT_MAX_HEADROOM);
    // Onboarding records the live cap, so it follows the entry.
    rvm.setOnboarding(
      AaveV3EthereumAssets.USAT_UNDERLYING,
      IRvm.CapKind.BORROW,
      uint40(block.timestamp) + USAT_ONBOARDING_PERIOD
    );

    _setEntry(rvm, AaveV3EthereumAssets.AAVE_UNDERLYING, AAVE_MAX_CAP, AAVE_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.cbETH_UNDERLYING, CBETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.rETH_UNDERLYING, RETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.LUSD_UNDERLYING, LUSD_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.CRV_UNDERLYING, CRV_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.MKR_UNDERLYING, MKR_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.SNX_UNDERLYING, SNX_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.BAL_UNDERLYING, BAL_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.UNI_UNDERLYING, UNI_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.LDO_UNDERLYING, LDO_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.ENS_UNDERLYING, ENS_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.ONE_INCH_UNDERLYING, ONE_INCH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.FRAX_UNDERLYING, FRAX_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.RPL_UNDERLYING, RPL_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.sDAI_UNDERLYING, SDAI_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.STG_UNDERLYING, STG_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.KNC_UNDERLYING, KNC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.FXS_UNDERLYING, FXS_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.crvUSD_UNDERLYING, CRVUSD_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.weETH_UNDERLYING, WEETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.osETH_UNDERLYING, OSETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.ETHx_UNDERLYING, ETHX_MAX_HEADROOM);
    _setEntry(rvm, AaveV3EthereumAssets.sUSDe_UNDERLYING, SUSDE_MAX_CAP, SUSDE_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.tBTC_UNDERLYING, TBTC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.rsETH_UNDERLYING, RSETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.LBTC_UNDERLYING, LBTC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.eBTC_UNDERLYING, EBTC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_eUSDE_29MAY2025_UNDERLYING, PT_EUSDE_29MAY2025_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_sUSDE_31JUL2025_UNDERLYING, PT_SUSDE_31JUL2025_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_USDe_31JUL2025_UNDERLYING, PT_USDE_31JUL2025_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_eUSDE_14AUG2025_UNDERLYING, PT_EUSDE_14AUG2025_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.eUSDe_UNDERLYING, EUSDE_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.FBTC_UNDERLYING, FBTC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_sUSDE_25SEP2025_UNDERLYING, PT_SUSDE_25SEP2025_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_USDe_25SEP2025_UNDERLYING, PT_USDE_25SEP2025_MAX_HEADROOM);
    _setEntry(rvm, AaveV3EthereumAssets.tETH_UNDERLYING, TETH_MAX_CAP, TETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.ezETH_UNDERLYING, EZETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.XAUt_UNDERLYING, XAUT_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_sUSDE_27NOV2025_UNDERLYING, PT_SUSDE_27NOV2025_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_USDe_27NOV2025_UNDERLYING, PT_USDE_27NOV2025_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_USDe_5FEB2026_UNDERLYING, PT_USDE_5FEB2026_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_sUSDE_5FEB2026_UNDERLYING, PT_SUSDE_5FEB2026_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.mUSD_UNDERLYING, MUSD_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.syrupUSDT_UNDERLYING, SYRUPUSDT_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_USDe_7MAY2026_UNDERLYING, PT_USDE_7MAY2026_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_sUSDE_7MAY2026_UNDERLYING, PT_SUSDE_7MAY2026_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_srUSDe_2APR2026_UNDERLYING, PT_SRUSDE_2APR2026_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.BTCb_UNDERLYING, BTCB_MAX_HEADROOM);
    _list(
      rvm,
      AaveV3EthereumAssets.PT_srUSDe_25JUN2026_UNDERLYING,
      PT_SRUSDE_25JUN2026_MAX_HEADROOM
    );
    _list(rvm, AaveV3EthereumAssets.PT_USDG_28MAY2026_UNDERLYING, PT_USDG_28MAY2026_MAX_HEADROOM);
    _list(
      rvm,
      AaveV3EthereumAssets.PT_srUSDe_22OCT2026_UNDERLYING,
      PT_SRUSDE_22OCT2026_MAX_HEADROOM
    );
  }

  /// @dev The hard maximum is the borrow cap at execution, so it stays the value the Risk Stewards set.
  function _list(IRvm rvm, address asset, uint64 maxHeadroom) internal {
    uint256 cap = AaveV3Ethereum.POOL.getConfiguration(asset).getBorrowCap();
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
