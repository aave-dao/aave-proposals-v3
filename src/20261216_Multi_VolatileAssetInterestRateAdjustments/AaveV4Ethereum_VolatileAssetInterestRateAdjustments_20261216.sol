// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV4Ethereum, AaveV4EthereumHubs, AaveV4EthereumAssets} from 'aave-address-book/AaveV4Ethereum.sol';
import {AaveV4PayloadEthereum} from 'aave-helpers/src/v4-config-engine/AaveV4PayloadEthereum.sol';
import {IAaveV4ConfigEngine as IConfigEngine} from 'aave-address-book/AaveV4.sol';
import {EngineFlags} from 'aave-v4/config-engine/libraries/EngineFlags.sol';
import {IAssetInterestRateStrategy} from 'aave-v4/hub/interfaces/IAssetInterestRateStrategy.sol';

/**
 * @title Volatile Asset Interest Rate Adjustments
 * @author @TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-volatile-asset-interest-rate-adjustments/26698
 */
contract AaveV4Ethereum_VolatileAssetInterestRateAdjustments_20261216 is AaveV4PayloadEthereum {
  function hubAssetConfigUpdates()
    public
    pure
    override
    returns (IConfigEngine.AssetConfigUpdate[] memory)
  {
    IConfigEngine.AssetConfigUpdate[] memory items = new IConfigEngine.AssetConfigUpdate[](1);
    items[0] = IConfigEngine.AssetConfigUpdate({
      hubConfigurator: AaveV4Ethereum.HUB_CONFIGURATOR,
      hub: address(AaveV4EthereumHubs.CORE_HUB),
      underlying: AaveV4EthereumAssets.cirBTC_UNDERLYING,
      liquidityFee: EngineFlags.KEEP_CURRENT,
      feeReceiver: EngineFlags.KEEP_CURRENT_ADDRESS,
      irStrategy: EngineFlags.KEEP_CURRENT_ADDRESS,
      irData: IAssetInterestRateStrategy.InterestRateData({
        optimalUsageRatio: uint16(60_00),
        baseDrawnRate: uint32(1_00),
        rateGrowthBeforeOptimal: uint32(4_00),
        rateGrowthAfterOptimal: uint32(45_00)
      }),
      reinvestmentController: EngineFlags.KEEP_CURRENT_ADDRESS
    });
    return items;
  }
}
