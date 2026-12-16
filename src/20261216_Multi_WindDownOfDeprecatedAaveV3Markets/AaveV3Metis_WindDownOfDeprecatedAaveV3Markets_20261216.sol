// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Metis, AaveV3MetisAssets} from 'aave-address-book/AaveV3Metis.sol';
import {AaveV3PayloadMetis} from 'aave-helpers/src/v3-config-engine/AaveV3PayloadMetis.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';

/**
 * @title Wind-Down of Deprecated Aave V3 Markets
 * @author LlamaRisk
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-wind-down-of-deprecated-aave-v3-markets/26742
 */
contract AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216 is AaveV3PayloadMetis {
  // TODO: fixed-price adapters at their predicted addresses from aave-price-feeds, not deployed yet.
  // Prices follow the forum Specification as revised on 16 December.
  // https://andromeda-explorer.metis.io/address/0x674D14b87f2302F12f98D02673136285E46733d0
  address public constant MDAI_FIXED_PRICE_ADAPTER = 0x674D14b87f2302F12f98D02673136285E46733d0;
  // https://andromeda-explorer.metis.io/address/0x163480C4354f68C639C0be1B768d161E45862F5d
  address public constant METIS_FIXED_PRICE_ADAPTER = 0x163480C4354f68C639C0be1B768d161E45862F5d;
  // https://andromeda-explorer.metis.io/address/0x27F8208F8391deD2c1a1CB55315b374Ad42F07cd
  address public constant MUSDC_FIXED_PRICE_ADAPTER = 0x27F8208F8391deD2c1a1CB55315b374Ad42F07cd;
  // https://andromeda-explorer.metis.io/address/0x85D63728eb217065Fb4E64b1A8eEbb866A59f915
  address public constant MUSDT_FIXED_PRICE_ADAPTER = 0x85D63728eb217065Fb4E64b1A8eEbb866A59f915;
  // https://andromeda-explorer.metis.io/address/0x53fEd8a8BAce9d7BE20B907f0483834c8BEFC1A6
  address public constant WETH_FIXED_PRICE_ADAPTER = 0x53fEd8a8BAce9d7BE20B907f0483834c8BEFC1A6;

  // The config engine on this instance predates the current BorrowUpdate struct, so the reserve factor is set directly.
  uint256 internal constant RESERVE_FACTOR = 100_00;

  function _postExecute() internal override {
    AaveV3Metis.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3MetisAssets.mDAI_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3Metis.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3MetisAssets.Metis_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3Metis.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3MetisAssets.mUSDC_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3Metis.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3MetisAssets.mUSDT_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3Metis.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3MetisAssets.WETH_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3Metis.POOL_ADDRESSES_PROVIDER.setPriceOracleSentinel(address(0));
  }

  function rateStrategiesUpdates()
    public
    pure
    override
    returns (IAaveV3ConfigEngine.RateStrategyUpdate[] memory)
  {
    IAaveV3ConfigEngine.RateStrategyUpdate[]
      memory rateStrategies = new IAaveV3ConfigEngine.RateStrategyUpdate[](5);
    rateStrategies[0] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3MetisAssets.mDAI_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });
    rateStrategies[1] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3MetisAssets.Metis_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });
    rateStrategies[2] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3MetisAssets.mUSDC_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });
    rateStrategies[3] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3MetisAssets.mUSDT_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });
    rateStrategies[4] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3MetisAssets.WETH_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });

    return rateStrategies;
  }

  function priceFeedsUpdates()
    public
    pure
    override
    returns (IAaveV3ConfigEngine.PriceFeedUpdate[] memory)
  {
    IAaveV3ConfigEngine.PriceFeedUpdate[]
      memory priceFeedUpdates = new IAaveV3ConfigEngine.PriceFeedUpdate[](5);

    priceFeedUpdates[0] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3MetisAssets.mDAI_UNDERLYING,
      priceFeed: MDAI_FIXED_PRICE_ADAPTER
    });
    priceFeedUpdates[1] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3MetisAssets.Metis_UNDERLYING,
      priceFeed: METIS_FIXED_PRICE_ADAPTER
    });
    priceFeedUpdates[2] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3MetisAssets.mUSDC_UNDERLYING,
      priceFeed: MUSDC_FIXED_PRICE_ADAPTER
    });
    priceFeedUpdates[3] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3MetisAssets.mUSDT_UNDERLYING,
      priceFeed: MUSDT_FIXED_PRICE_ADAPTER
    });
    priceFeedUpdates[4] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3MetisAssets.WETH_UNDERLYING,
      priceFeed: WETH_FIXED_PRICE_ADAPTER
    });

    return priceFeedUpdates;
  }
}
