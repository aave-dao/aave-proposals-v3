// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV4Ethereum, AaveV4EthereumAssets, AaveV4EthereumHubs, AaveV4EthereumTokenizationSpokes} from 'aave-address-book/AaveV4Ethereum.sol';
import {IAaveV4ConfigEngine as IConfigEngine} from 'aave-address-book/AaveV4.sol';
import {GhoEthereum} from 'aave-address-book/GhoEthereum.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {EngineFlags} from 'aave-v4/config-engine/libraries/EngineFlags.sol';
import {AaveV4PayloadEthereum} from 'aave-helpers/src/v4-config-engine/AaveV4PayloadEthereum.sol';

import {IGsm} from 'src/interfaces/IGsm.sol';
import {IGsmRegistry} from 'src/interfaces/IGsmRegistry.sol';
import {IGhoReserve} from 'src/interfaces/IGhoReserve.sol';

/**
 * @title Launch USDC GSM on Aave V4
 * @author TokenLogic
 * - Snapshot: https://snapshot.org/#/s:aavedao.eth/proposal/0xe928120e03d540efa13cad5a04a0c0f70bc7b89f35238d3af3260c382ff7235e
 * - Discussion: https://governance.aave.com/t/arfc-launch-usdc-gsm-on-aave-v4-ethereum-core-hub/26735
 */
contract AaveV4Ethereum_LaunchUsdcGsm_20261204 is AaveV4PayloadEthereum {
  uint256 public constant CORE_USDC_TOKENIZATION_SPOKE_ADD_CAP = 13_000_000; // 13M USDC (whole tokens; not in wei)

  // Gsm4626 over AaveV4EthereumTokenizationSpokes.CORE_USDC_TOKENIZATION_SPOKE
  // https://etherscan.io/address/0x382b8431B4b141A7420F0E01229B005309246fEe
  address public constant NEW_GSM_USDC = 0x382b8431B4b141A7420F0E01229B005309246fEe;

  // ChainlinkOracleSwapFreezer of NEW_GSM_USDC
  // https://etherscan.io/address/0x20621b503918Fc293ddaeb1A7CcDB93881939289
  address public constant NEW_USDC_ORACLE_SWAP_FREEZER = 0x20621b503918Fc293ddaeb1A7CcDB93881939289;

  uint128 public constant EXPOSURE_CAP_GSM_USDC = 10_000_000e6; // 10M waCoreUSDC, 6 decimals
  uint128 public constant RESERVE_LIMIT_GSM_USDC = 12_000_000e18; // 12M GHO, 18 decimals

  // FixedFeeStrategy of GhoEthereum.GSM_USDC at proposal creation: 0% mint fee, 0.15% redemption fee
  // https://etherscan.io/address/0xfDB0090A92d20EE39d82ac680477b1F58f0A23dE
  address public constant FEE_STRATEGY_GSM_USDC = 0xfDB0090A92d20EE39d82ac680477b1F58f0A23dE;

  bytes32 public immutable SWAP_FREEZER_ROLE = IGsm(NEW_GSM_USDC).SWAP_FREEZER_ROLE();
  bytes32 public immutable CONFIGURATOR_ROLE = IGsm(NEW_GSM_USDC).CONFIGURATOR_ROLE();

  function hubSpokeConfigUpdates()
    public
    pure
    override
    returns (IConfigEngine.SpokeConfigUpdate[] memory)
  {
    IConfigEngine.SpokeConfigUpdate[] memory items = new IConfigEngine.SpokeConfigUpdate[](1);
    items[0] = IConfigEngine.SpokeConfigUpdate({
      hubConfigurator: AaveV4Ethereum.HUB_CONFIGURATOR,
      hub: address(AaveV4EthereumHubs.CORE_HUB),
      underlying: AaveV4EthereumAssets.USDC_UNDERLYING,
      spoke: address(AaveV4EthereumTokenizationSpokes.CORE_USDC_TOKENIZATION_SPOKE),
      addCap: CORE_USDC_TOKENIZATION_SPOKE_ADD_CAP,
      drawCap: EngineFlags.KEEP_CURRENT,
      riskPremiumThreshold: EngineFlags.KEEP_CURRENT,
      active: EngineFlags.KEEP_CURRENT,
      halted: EngineFlags.KEEP_CURRENT
    });
    return items;
  }

  function _postExecute() internal override {
    _grantAccess();
    _updateFeeStrategy();
  }

  function _grantAccess() internal {
    IGhoReserve(GhoEthereum.GHO_RESERVE).addEntity(NEW_GSM_USDC);

    IGhoReserve(GhoEthereum.GHO_RESERVE).setLimit(NEW_GSM_USDC, RESERVE_LIMIT_GSM_USDC);

    IGsm(NEW_GSM_USDC).updateExposureCap(EXPOSURE_CAP_GSM_USDC);

    IGsm(NEW_GSM_USDC).grantRole(SWAP_FREEZER_ROLE, NEW_USDC_ORACLE_SWAP_FREEZER);
    IGsm(NEW_GSM_USDC).grantRole(SWAP_FREEZER_ROLE, GovernanceV3Ethereum.EXECUTOR_LVL_1);

    IGsmRegistry(GhoEthereum.GSM_REGISTRY).addGsm(NEW_GSM_USDC);

    IGsm(NEW_GSM_USDC).grantRole(CONFIGURATOR_ROLE, GhoEthereum.GHO_GSM_STEWARD);
  }

  function _updateFeeStrategy() internal {
    // V4 fee strategy uses the same parameters as the current v3 strategy: 0% mint fee, 0.15% redemption fee.
    // The existing GSM's fee strategy shall be updated using the GSM steward after the proposal is executed.
    // This will not affect the fee strategy of the new GSM, given that the parameters are immutable.
    IGsm(NEW_GSM_USDC).updateFeeStrategy(FEE_STRATEGY_GSM_USDC);
  }
}
