// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3ZkSync, AaveV3ZkSyncAssets} from 'aave-address-book/AaveV3ZkSync.sol';
import {AaveV3PayloadZkSync} from 'aave-helpers/src/v3-config-engine/AaveV3PayloadZkSync.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';

/**
 * @title Wind-Down of Deprecated Aave V3 Markets
 * @author LlamaRisk
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-wind-down-of-deprecated-aave-v3-markets/26742
 */
contract AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216 is AaveV3PayloadZkSync {
  // TODO: fixed-price adapters at their predicted addresses from aave-price-feeds, not deployed yet.
  // Prices follow the forum Specification as revised on 16 December.
  // https://era.zksync.network/address/0xf152c14E2bd2eB5Af8E9a416A79da6A2DBBe82Aa
  address public constant USDC_FIXED_PRICE_ADAPTER = 0xf152c14E2bd2eB5Af8E9a416A79da6A2DBBe82Aa;
  // https://era.zksync.network/address/0xC786AB1b80efDf8cB8942Fa778516C0C741D6398
  address public constant USDT_FIXED_PRICE_ADAPTER = 0xC786AB1b80efDf8cB8942Fa778516C0C741D6398;
  // https://era.zksync.network/address/0x0c202D533af16D47c9B46aae21F445f235453084
  address public constant WETH_FIXED_PRICE_ADAPTER = 0x0c202D533af16D47c9B46aae21F445f235453084;
  // https://era.zksync.network/address/0xa6c13Ee0104F6682372DC7F2Af4a3C391f2dB69A
  address public constant WSTETH_FIXED_PRICE_ADAPTER = 0xa6c13Ee0104F6682372DC7F2Af4a3C391f2dB69A;
  // https://era.zksync.network/address/0xEaad8ef59a6A64A930460eF83a928D0649a271a3
  address public constant ZK_FIXED_PRICE_ADAPTER = 0xEaad8ef59a6A64A930460eF83a928D0649a271a3;
  // https://era.zksync.network/address/0x962f2886039a1126467230Ee6A0268b644C8F2b8
  address public constant WEETH_FIXED_PRICE_ADAPTER = 0x962f2886039a1126467230Ee6A0268b644C8F2b8;
  // https://era.zksync.network/address/0x1EE43a90e775dB76Be8748dE91Be61E73C1F40c4
  address public constant SUSDE_FIXED_PRICE_ADAPTER = 0x1EE43a90e775dB76Be8748dE91Be61E73C1F40c4;
  // https://era.zksync.network/address/0xC3eF2EBEe0529499e7351721776fD1eAaA5E0911
  address public constant WRSETH_FIXED_PRICE_ADAPTER = 0xC3eF2EBEe0529499e7351721776fD1eAaA5E0911;

  // The config engine on this instance predates the current BorrowUpdate struct, so the reserve factor is set directly.
  uint256 internal constant RESERVE_FACTOR = 100_00;

  function _postExecute() internal override {
    AaveV3ZkSync.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3ZkSyncAssets.USDC_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3ZkSync.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3ZkSyncAssets.USDT_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3ZkSync.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3ZkSyncAssets.WETH_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3ZkSync.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3ZkSyncAssets.wstETH_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3ZkSync.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3ZkSyncAssets.ZK_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3ZkSync.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3ZkSyncAssets.weETH_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3ZkSync.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3ZkSyncAssets.sUSDe_UNDERLYING,
      RESERVE_FACTOR
    );
    AaveV3ZkSync.POOL_CONFIGURATOR.setReserveFactor(
      AaveV3ZkSyncAssets.wrsETH_UNDERLYING,
      RESERVE_FACTOR
    );
  }

  function rateStrategiesUpdates()
    public
    pure
    override
    returns (IAaveV3ConfigEngine.RateStrategyUpdate[] memory)
  {
    IAaveV3ConfigEngine.RateStrategyUpdate[]
      memory rateStrategies = new IAaveV3ConfigEngine.RateStrategyUpdate[](8);
    rateStrategies[0] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3ZkSyncAssets.USDC_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });
    rateStrategies[1] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3ZkSyncAssets.USDT_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });
    rateStrategies[2] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3ZkSyncAssets.WETH_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });
    rateStrategies[3] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3ZkSyncAssets.wstETH_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });
    rateStrategies[4] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3ZkSyncAssets.ZK_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });
    rateStrategies[5] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3ZkSyncAssets.weETH_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });
    rateStrategies[6] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3ZkSyncAssets.sUSDe_UNDERLYING,
      params: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT,
        baseVariableBorrowRate: 20_00,
        variableRateSlope1: EngineFlags.KEEP_CURRENT,
        variableRateSlope2: 40_00
      })
    });
    rateStrategies[7] = IAaveV3ConfigEngine.RateStrategyUpdate({
      asset: AaveV3ZkSyncAssets.wrsETH_UNDERLYING,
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
      memory priceFeedUpdates = new IAaveV3ConfigEngine.PriceFeedUpdate[](8);

    priceFeedUpdates[0] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3ZkSyncAssets.USDC_UNDERLYING,
      priceFeed: USDC_FIXED_PRICE_ADAPTER
    });
    priceFeedUpdates[1] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3ZkSyncAssets.USDT_UNDERLYING,
      priceFeed: USDT_FIXED_PRICE_ADAPTER
    });
    priceFeedUpdates[2] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3ZkSyncAssets.WETH_UNDERLYING,
      priceFeed: WETH_FIXED_PRICE_ADAPTER
    });
    priceFeedUpdates[3] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3ZkSyncAssets.wstETH_UNDERLYING,
      priceFeed: WSTETH_FIXED_PRICE_ADAPTER
    });
    priceFeedUpdates[4] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3ZkSyncAssets.ZK_UNDERLYING,
      priceFeed: ZK_FIXED_PRICE_ADAPTER
    });
    priceFeedUpdates[5] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3ZkSyncAssets.weETH_UNDERLYING,
      priceFeed: WEETH_FIXED_PRICE_ADAPTER
    });
    priceFeedUpdates[6] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3ZkSyncAssets.sUSDe_UNDERLYING,
      priceFeed: SUSDE_FIXED_PRICE_ADAPTER
    });
    priceFeedUpdates[7] = IAaveV3ConfigEngine.PriceFeedUpdate({
      asset: AaveV3ZkSyncAssets.wrsETH_UNDERLYING,
      priceFeed: WRSETH_FIXED_PRICE_ADAPTER
    });

    return priceFeedUpdates;
  }
}
