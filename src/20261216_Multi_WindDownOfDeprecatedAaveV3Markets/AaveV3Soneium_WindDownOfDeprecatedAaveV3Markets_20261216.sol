// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Soneium, AaveV3SoneiumAssets} from 'aave-address-book/AaveV3Soneium.sol';
import {AaveV3PayloadSoneium} from 'aave-helpers/src/v3-config-engine/AaveV3PayloadSoneium.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';

/**
 * @title Wind-Down of Deprecated Aave V3 Markets
 * @author LlamaRisk
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-wind-down-of-deprecated-aave-v3-markets/26742
 */
contract AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216 is AaveV3PayloadSoneium {
  // TODO: fixed-price adapters at their predicted addresses from aave-price-feeds, not deployed yet.
  // Prices follow the forum Specification as revised on 16 December.
  // https://soneium.blockscout.com/address/0x9385493066Dc3E2185cFf07F87ebBa56Bcc537bA
  address public constant WETH_FIXED_PRICE_ADAPTER = 0x9385493066Dc3E2185cFf07F87ebBa56Bcc537bA;
  // https://soneium.blockscout.com/address/0x736d9F2CCc7aD967446788368CB5E37D7c9675F8
  address public constant USDCE_FIXED_PRICE_ADAPTER = 0x736d9F2CCc7aD967446788368CB5E37D7c9675F8;
  // https://soneium.blockscout.com/address/0x90c114205dE2341CdBeafCC88F093f75E6C6231D
  address public constant USDT_FIXED_PRICE_ADAPTER = 0x90c114205dE2341CdBeafCC88F093f75E6C6231D;

  // The config engine on this instance predates the current BorrowUpdate struct, so the reserve factor is set directly.
  uint256 internal constant RESERVE_FACTOR = 100_00;

  function _postExecute() internal override {
    AaveV3Soneium.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3SoneiumAssets.WETH_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3Soneium.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3SoneiumAssets.USDCe_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3Soneium.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3SoneiumAssets.USDT_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3Soneium.POOL_ADDRESSES_PROVIDER.setPriceOracleSentinel(address(0));
  }

  function rateStrategiesUpdates()
    public
    pure
    override
    returns (IAaveV3ConfigEngine.RateStrategyUpdate[] memory)
  {
    IAaveV3ConfigEngine.RateStrategyUpdate[]
      memory rateStrategies = new IAaveV3ConfigEngine.RateStrategyUpdate[](3);
    rateStrategies[0] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3SoneiumAssets.WETH_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });
    rateStrategies[1] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3SoneiumAssets.USDCe_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });
    rateStrategies[2] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3SoneiumAssets.USDT_UNDERLYING,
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
      memory priceFeedUpdates = new IAaveV3ConfigEngine.PriceFeedUpdate[](3);

    priceFeedUpdates[0] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3SoneiumAssets.WETH_UNDERLYING,
      priceFeed: WETH_FIXED_PRICE_ADAPTER
    });
    priceFeedUpdates[1] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3SoneiumAssets.USDCe_UNDERLYING,
      priceFeed: USDCE_FIXED_PRICE_ADAPTER
    });
    priceFeedUpdates[2] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3SoneiumAssets.USDT_UNDERLYING,
      priceFeed: USDT_FIXED_PRICE_ADAPTER
    });

    return priceFeedUpdates;
  }
}
