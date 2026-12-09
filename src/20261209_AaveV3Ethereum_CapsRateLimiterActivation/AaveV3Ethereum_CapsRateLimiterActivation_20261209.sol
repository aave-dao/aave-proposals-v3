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
 * @dev LlamaGuard Caps contracts on Ethereum Core, under the address book key names they move to once listed.
 *      Deployed 9 Dec 2026 from the LlamaRisk prod EOA.
 *      TODO: MiscEthereum.LLAMARISK_CAPS_* once the address book ships.
 *      The Router is the existing `MiscEthereum.LLAMARISK_RISK_ORACLE_ROUTER` (reused PT Router), already listed.
 */
library EthereumLlamaGuardCaps {
  address internal constant LLAMARISK_CAPS_RISK_ORACLE = 0x1dc77289a6f6A03419d6773047A479b1A42dfE41;
  address internal constant LLAMARISK_CAPS_PARAMETER_REGISTRY =
    0xf2482741fD460ED5177eF252B0BD33641D721019;
  address internal constant LLAMARISK_CAPS_RANGE_VALIDATION_MODULE =
    0x0668c12F4B50FFb124CCB0aDD2f3C0E5097fEEcE;
  address internal constant LLAMARISK_CAPS_REDUCER_ORACLE =
    0x4523904BC22C54468C9D5622705Bf507a8cd3420;
  address internal constant LLAMARISK_CAPS_RAISE_AGENT = 0xC85f0960d56C4634F3BE6dd3630533995210ce32;
  address internal constant LLAMARISK_CAPS_CUT_AGENT = 0x6e73d99Ff60384771e04091Eb9d16C165FD5cf17;
  /// TODO: CapsBorrowForwarder is not deployed on Ethereum yet. Set its address here; the payload reverts while
  ///       it is address(0).
  address internal constant LLAMARISK_CAPS_BORROW_FORWARDER = address(0);
}

/**
 * @title Caps Rate Limiter Activation
 * @author LlamaRisk
 * - Snapshot: https://snapshot.box/#/s:aavedao.eth/proposal/0xd80bf15385e4f525108133bee1460b1907aabd1013b67821936fd52f3140793d
 * - Discussion: https://governance.aave.com/t/arfc-dynamic-caps-oracle-rate-limiter/26219 (TODO: Ethereum Core post number)
 *
 * DRAFT: every risk parameter below is a 0 placeholder pending LlamaRisk R&D. Nothing here is final, and the payload
 * cannot execute until they are set (the module rejects a 0 cooldown and a 0 buffer ceiling).
 */
contract AaveV3Ethereum_CapsRateLimiterActivation_20261209 is IProposalGenericExecutor {
  using ReserveConfiguration for DataTypes.ReserveConfigurationMap;

  error UnexpectedAgentId(uint256 expected, uint256 actual);
  error NoLiveBorrowCap(address asset);
  error BorrowForwarderNotSet();

  /// @dev The AgentHub holds agents 0 to 6 (getAgentCount() = 7 at block 26,594,313, 9 Dec 2026). The workflow
  ///      and keeper configs name these ids, so the payload reverts rather than wire the RVM to other ids if a
  ///      registration lands first. TODO: re-read getAgentCount() right before the AIP is submitted.
  uint256 public constant RAISE_AGENT_ID = 7;
  uint256 public constant CUT_AGENT_ID = 8;

  /// @dev Both deployed agents return this update type.
  string public constant UPDATE_TYPE = 'BorrowCapUpdate_Core';
  uint256 public constant EXPIRATION_PERIOD = 0; // TODO(R&D): Arbitrum uses 1 minutes
  uint256 public constant RAISE_DELAY = 0; // TODO(R&D): raise agent minimum delay, Arbitrum uses 30 minutes

  /// @dev Buffer share (alpha) and cut band, the same for every reserve as on Arbitrum.
  ///      TODO(R&D): if Core needs per-reserve values, move them into each entry.
  uint16 public constant ALPHA_BPS = 0; // TODO(R&D): Arbitrum uses 10_00
  uint16 public constant CUT_BAND_BPS = 0; // TODO(R&D): Arbitrum uses 10_00

  /// @dev Risk Council limits (setBounds, borrow caps).
  uint16 public constant ALPHA_BPS_LIMIT = 0; // TODO(R&D): Arbitrum uses 20_00
  uint16 public constant CUT_BAND_BPS_LIMIT = 0; // TODO(R&D): Arbitrum uses 20_00
  uint16 public constant MAX_INCREASE_BPS = 0; // TODO(R&D): Arbitrum uses 50_00
  uint40 public constant COOLDOWN = 0; // TODO(R&D): Arbitrum uses 1 days

  // TODO(R&D): hard maximum. As on Arbitrum, `_list` sets it to each reserve's borrow cap at execution. Confirm
  // this for Core, or replace it with per-reserve constants.

  /// @dev Borrowable today. Buffer ceilings (maxHeadroom), whole tokens.
  ///      TODO(R&D): every value below is a placeholder (0), not a proposal.
  uint64 public constant WETH_MAX_HEADROOM = 0; // TODO
  /// @dev wstETH borrowing is off, but eModes 22 and 26 allow it: an eMode borrow is checked against the
  ///      category only.
  uint64 public constant WSTETH_MAX_HEADROOM = 0; // TODO
  uint64 public constant WBTC_MAX_HEADROOM = 0; // TODO
  uint64 public constant USDC_MAX_HEADROOM = 0; // TODO
  uint64 public constant DAI_MAX_HEADROOM = 0; // TODO
  uint64 public constant LINK_MAX_HEADROOM = 0; // TODO
  uint64 public constant USDT_MAX_HEADROOM = 0; // TODO
  /// @dev GHO has a supply cap of 1 on Core. The module bounds a borrow cap by the supply cap, so a raise
  ///      stops at 1 and a cut can bring the cap down to debt. TODO(R&D): list GHO or leave it to the Risk Stewards.
  uint64 public constant GHO_MAX_HEADROOM = 0; // TODO
  uint64 public constant PYUSD_MAX_HEADROOM = 0; // TODO
  uint64 public constant USDE_MAX_HEADROOM = 0; // TODO
  uint64 public constant CBBTC_MAX_HEADROOM = 0; // TODO
  uint64 public constant USDS_MAX_HEADROOM = 0; // TODO
  uint64 public constant RLUSD_MAX_HEADROOM = 0; // TODO
  uint64 public constant USDTB_MAX_HEADROOM = 0; // TODO
  uint64 public constant EURC_MAX_HEADROOM = 0; // TODO
  uint64 public constant USDG_MAX_HEADROOM = 0; // TODO
  uint64 public constant CIRBTC_MAX_HEADROOM = 0; // TODO

  /// @dev Not borrowable today (frozen, borrowing disabled with no eMode allowing it, or a borrow cap of 1),
  ///      listed so that a reserve re-enabled later is already rate limited. TODO(R&D): buffer ceilings.
  uint64 public constant CBETH_MAX_HEADROOM = 0; // TODO
  uint64 public constant RETH_MAX_HEADROOM = 0; // TODO
  uint64 public constant LUSD_MAX_HEADROOM = 0; // TODO
  uint64 public constant CRV_MAX_HEADROOM = 0; // TODO
  uint64 public constant MKR_MAX_HEADROOM = 0; // TODO
  uint64 public constant SNX_MAX_HEADROOM = 0; // TODO
  uint64 public constant BAL_MAX_HEADROOM = 0; // TODO
  uint64 public constant UNI_MAX_HEADROOM = 0; // TODO
  uint64 public constant LDO_MAX_HEADROOM = 0; // TODO
  uint64 public constant ENS_MAX_HEADROOM = 0; // TODO
  uint64 public constant ONE_INCH_MAX_HEADROOM = 0; // TODO
  uint64 public constant FRAX_MAX_HEADROOM = 0; // TODO
  uint64 public constant RPL_MAX_HEADROOM = 0; // TODO
  uint64 public constant SDAI_MAX_HEADROOM = 0; // TODO
  uint64 public constant STG_MAX_HEADROOM = 0; // TODO
  uint64 public constant KNC_MAX_HEADROOM = 0; // TODO
  uint64 public constant FXS_MAX_HEADROOM = 0; // TODO
  uint64 public constant CRVUSD_MAX_HEADROOM = 0; // TODO
  uint64 public constant WEETH_MAX_HEADROOM = 0; // TODO
  uint64 public constant OSETH_MAX_HEADROOM = 0; // TODO
  uint64 public constant ETHX_MAX_HEADROOM = 0; // TODO
  uint64 public constant TBTC_MAX_HEADROOM = 0; // TODO
  uint64 public constant RSETH_MAX_HEADROOM = 0; // TODO
  uint64 public constant LBTC_MAX_HEADROOM = 0; // TODO
  uint64 public constant EBTC_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_EUSDE_29MAY2025_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_SUSDE_31JUL2025_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_USDE_31JUL2025_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_EUSDE_14AUG2025_MAX_HEADROOM = 0; // TODO
  uint64 public constant EUSDE_MAX_HEADROOM = 0; // TODO
  uint64 public constant FBTC_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_SUSDE_25SEP2025_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_USDE_25SEP2025_MAX_HEADROOM = 0; // TODO
  uint64 public constant EZETH_MAX_HEADROOM = 0; // TODO
  uint64 public constant XAUT_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_SUSDE_27NOV2025_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_USDE_27NOV2025_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_USDE_5FEB2026_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_SUSDE_5FEB2026_MAX_HEADROOM = 0; // TODO
  uint64 public constant MUSD_MAX_HEADROOM = 0; // TODO
  uint64 public constant SYRUPUSDT_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_USDE_7MAY2026_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_SUSDE_7MAY2026_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_SRUSDE_2APR2026_MAX_HEADROOM = 0; // TODO
  uint64 public constant BTCB_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_SRUSDE_25JUN2026_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_USDG_28MAY2026_MAX_HEADROOM = 0; // TODO
  uint64 public constant PT_SRUSDE_22OCT2026_MAX_HEADROOM = 0; // TODO
  /// @dev No borrow cap (0), and a `maxCap` of 0 retires the entry, so the hard maximum is set explicitly.
  ///      Arbitrum used 1 for AAVE. TODO(R&D): hard maximum and buffer ceiling.
  uint64 public constant AAVE_MAX_CAP = 0; // TODO
  uint64 public constant AAVE_MAX_HEADROOM = 0; // TODO
  uint64 public constant SUSDE_MAX_CAP = 0; // TODO
  uint64 public constant SUSDE_MAX_HEADROOM = 0; // TODO
  uint64 public constant TETH_MAX_CAP = 0; // TODO
  uint64 public constant TETH_MAX_HEADROOM = 0; // TODO

  function execute() external {
    _grantRiskAdmin();
    _registerAgents();
    _configureRvm();
  }

  /// @dev Both agents and the forwarder write through the config engine by delegatecall, so the PoolConfigurator
  ///      sees them.
  function _grantRiskAdmin() internal {
    AaveV3Ethereum.ACL_MANAGER.addRiskAdmin(EthereumLlamaGuardCaps.LLAMARISK_CAPS_RAISE_AGENT);
    AaveV3Ethereum.ACL_MANAGER.addRiskAdmin(EthereumLlamaGuardCaps.LLAMARISK_CAPS_CUT_AGENT);
    // The forwarder raises a cap through the config engine too, for a Risk Council batch borrow.
    // TODO: not deployed yet, see EthereumLlamaGuardCaps.
    if (EthereumLlamaGuardCaps.LLAMARISK_CAPS_BORROW_FORWARDER == address(0)) {
      revert BorrowForwarderNotSet();
    }
    AaveV3Ethereum.ACL_MANAGER.addRiskAdmin(EthereumLlamaGuardCaps.LLAMARISK_CAPS_BORROW_FORWARDER);
  }

  function _registerAgents() internal {
    _register(
      EthereumLlamaGuardCaps.LLAMARISK_CAPS_RAISE_AGENT,
      EthereumLlamaGuardCaps.LLAMARISK_CAPS_RISK_ORACLE,
      RAISE_DELAY,
      RAISE_AGENT_ID
    );
    _register(
      EthereumLlamaGuardCaps.LLAMARISK_CAPS_CUT_AGENT,
      EthereumLlamaGuardCaps.LLAMARISK_CAPS_REDUCER_ORACLE,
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
    IRvm rvm = IRvm(EthereumLlamaGuardCaps.LLAMARISK_CAPS_RANGE_VALIDATION_MODULE);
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

    // TODO(R&D): exclusions. Every one of the 68 Core reserves is listed below. Still to decide: GHO, and the
    // 39 reserves with a supply cap of 1 (marked). The module bounds a borrow cap by the supply cap, so for
    // these a raise stops at 1 and a cut can bring the cap down to debt. Remove the lines of any reserve left out,
    // and update the test (entry list and reserve count) and the AIP text to match.

    _list(rvm, AaveV3EthereumAssets.WETH_UNDERLYING, WETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.wstETH_UNDERLYING, WSTETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.WBTC_UNDERLYING, WBTC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.USDC_UNDERLYING, USDC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.DAI_UNDERLYING, DAI_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.LINK_UNDERLYING, LINK_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.USDT_UNDERLYING, USDT_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.GHO_UNDERLYING, GHO_MAX_HEADROOM); // TODO exclusion? GHO, supply cap 1
    _list(rvm, AaveV3EthereumAssets.PYUSD_UNDERLYING, PYUSD_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.USDe_UNDERLYING, USDE_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.cbBTC_UNDERLYING, CBBTC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.USDS_UNDERLYING, USDS_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.RLUSD_UNDERLYING, RLUSD_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.USDtb_UNDERLYING, USDTB_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.EURC_UNDERLYING, EURC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.USDG_UNDERLYING, USDG_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.cirBTC_UNDERLYING, CIRBTC_MAX_HEADROOM);

    _setEntry(rvm, AaveV3EthereumAssets.AAVE_UNDERLYING, AAVE_MAX_CAP, AAVE_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.cbETH_UNDERLYING, CBETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.rETH_UNDERLYING, RETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.LUSD_UNDERLYING, LUSD_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.CRV_UNDERLYING, CRV_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.MKR_UNDERLYING, MKR_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.SNX_UNDERLYING, SNX_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.BAL_UNDERLYING, BAL_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.UNI_UNDERLYING, UNI_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.LDO_UNDERLYING, LDO_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.ENS_UNDERLYING, ENS_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.ONE_INCH_UNDERLYING, ONE_INCH_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.FRAX_UNDERLYING, FRAX_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.RPL_UNDERLYING, RPL_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.sDAI_UNDERLYING, SDAI_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.STG_UNDERLYING, STG_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.KNC_UNDERLYING, KNC_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.FXS_UNDERLYING, FXS_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.crvUSD_UNDERLYING, CRVUSD_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.weETH_UNDERLYING, WEETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.osETH_UNDERLYING, OSETH_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.ETHx_UNDERLYING, ETHX_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _setEntry(rvm, AaveV3EthereumAssets.sUSDe_UNDERLYING, SUSDE_MAX_CAP, SUSDE_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.tBTC_UNDERLYING, TBTC_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.rsETH_UNDERLYING, RSETH_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.LBTC_UNDERLYING, LBTC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.eBTC_UNDERLYING, EBTC_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_eUSDE_29MAY2025_UNDERLYING, PT_EUSDE_29MAY2025_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.PT_sUSDE_31JUL2025_UNDERLYING, PT_SUSDE_31JUL2025_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.PT_USDe_31JUL2025_UNDERLYING, PT_USDE_31JUL2025_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.PT_eUSDE_14AUG2025_UNDERLYING, PT_EUSDE_14AUG2025_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.eUSDe_UNDERLYING, EUSDE_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.FBTC_UNDERLYING, FBTC_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.PT_sUSDE_25SEP2025_UNDERLYING, PT_SUSDE_25SEP2025_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.PT_USDe_25SEP2025_UNDERLYING, PT_USDE_25SEP2025_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _setEntry(rvm, AaveV3EthereumAssets.tETH_UNDERLYING, TETH_MAX_CAP, TETH_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.ezETH_UNDERLYING, EZETH_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.XAUt_UNDERLYING, XAUT_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_sUSDE_27NOV2025_UNDERLYING, PT_SUSDE_27NOV2025_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.PT_USDe_27NOV2025_UNDERLYING, PT_USDE_27NOV2025_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.PT_USDe_5FEB2026_UNDERLYING, PT_USDE_5FEB2026_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.PT_sUSDE_5FEB2026_UNDERLYING, PT_SUSDE_5FEB2026_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.mUSD_UNDERLYING, MUSD_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.syrupUSDT_UNDERLYING, SYRUPUSDT_MAX_HEADROOM);
    _list(rvm, AaveV3EthereumAssets.PT_USDe_7MAY2026_UNDERLYING, PT_USDE_7MAY2026_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.PT_sUSDE_7MAY2026_UNDERLYING, PT_SUSDE_7MAY2026_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.PT_srUSDe_2APR2026_UNDERLYING, PT_SRUSDE_2APR2026_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.BTCb_UNDERLYING, BTCB_MAX_HEADROOM);
    _list(
      rvm,
      AaveV3EthereumAssets.PT_srUSDe_25JUN2026_UNDERLYING,
      PT_SRUSDE_25JUN2026_MAX_HEADROOM
    ); // TODO exclusion? supply cap 1
    _list(rvm, AaveV3EthereumAssets.PT_USDG_28MAY2026_UNDERLYING, PT_USDG_28MAY2026_MAX_HEADROOM); // TODO exclusion? supply cap 1
    _list(
      rvm,
      AaveV3EthereumAssets.PT_srUSDe_22OCT2026_UNDERLYING,
      PT_SRUSDE_22OCT2026_MAX_HEADROOM
    ); // TODO exclusion? supply cap 1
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
