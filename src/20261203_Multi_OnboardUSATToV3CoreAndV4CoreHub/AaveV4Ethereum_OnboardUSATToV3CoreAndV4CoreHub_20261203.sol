// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV4Ethereum, AaveV4EthereumHubs, AaveV4EthereumIRStrategies, AaveV4EthereumSpokes} from 'aave-address-book/AaveV4Ethereum.sol';
import {MiscEthereum} from 'aave-address-book/MiscEthereum.sol';
import {AaveV4PayloadEthereum} from 'aave-helpers/src/v4-config-engine/AaveV4PayloadEthereum.sol';
import {IAaveV4ConfigEngine as IConfigEngine} from 'aave-address-book/AaveV4.sol';
import {IHub} from 'aave-v4/hub/interfaces/IHub.sol';
import {ISpoke} from 'aave-v4/spoke/interfaces/ISpoke.sol';
import {IAssetInterestRateStrategy} from 'aave-v4/hub/interfaces/IAssetInterestRateStrategy.sol';

/**
 * @title Onboard USAT to Aave V3 Core Instance and Aave V4 Core Hub on Ethereum
 * @author Aave Labs
 * - Snapshot: https://snapshot.org/#/s:aavedao.eth/proposal/0x025fab1017e6da146fd56affe33737bd6b8476c9ace78466090156c8ea09f7ab
 * - Discussion: https://governance.aave.com/t/arfc-onboard-usat-to-aave-v3-core-instance-and-aave-v4-core-hub-on-ethereum/25817
 */
contract AaveV4Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203 is AaveV4PayloadEthereum {
  // https://etherscan.io/address/0x07041776f5007ACa2A54844F50503a18A72A8b68
  address public constant USAT = 0x07041776f5007ACa2A54844F50503a18A72A8b68;

  // https://etherscan.io/address/0xD9428a9151946F7CCbDBb2Cb7809955373aDDa90
  address public constant MAIN_SPOKE_USAT_PRICE_FEED = 0xD9428a9151946F7CCbDBb2Cb7809955373aDDa90;

  function hubAssetListings() public pure override returns (IConfigEngine.AssetListing[] memory) {
    IConfigEngine.AssetListing[] memory items = new IConfigEngine.AssetListing[](1);
    items[0] = IConfigEngine.AssetListing({
      hubConfigurator: AaveV4Ethereum.HUB_CONFIGURATOR,
      hub: address(AaveV4EthereumHubs.CORE_HUB),
      underlying: USAT,
      feeReceiver: address(AaveV4Ethereum.TREASURY_SPOKE),
      liquidityFee: 10_00,
      irStrategy: address(AaveV4EthereumIRStrategies.CORE_USDT_IR_STRATEGY),
      irData: IAssetInterestRateStrategy.InterestRateData({
        optimalUsageRatio: uint16(90_00),
        baseDrawnRate: uint32(0),
        rateGrowthBeforeOptimal: uint32(4_70),
        rateGrowthAfterOptimal: uint32(20_00)
      }),
      tokenization: IConfigEngine.TokenizationSpokeConfig({
        addCap: 1_000_000,
        proxyAdminOwner: address(MiscEthereum.V4_SECURITY_COUNCIL),
        name: 'Wrapped Aave Core USAT',
        symbol: 'waCoreUSAT'
      })
    });
    return items;
  }

  function spokeReserveListings()
    public
    pure
    override
    returns (IConfigEngine.ReserveListing[] memory)
  {
    IConfigEngine.ReserveListing[] memory items = new IConfigEngine.ReserveListing[](1);
    items[0] = IConfigEngine.ReserveListing({
      spokeConfigurator: AaveV4Ethereum.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4EthereumSpokes.MAIN_SPOKE),
      hub: address(AaveV4EthereumHubs.CORE_HUB),
      underlying: USAT,
      priceSource: MAIN_SPOKE_USAT_PRICE_FEED,
      config: ISpoke.ReserveConfig({
        collateralRisk: uint24(0),
        paused: false,
        frozen: false,
        borrowable: true,
        receiveSharesEnabled: true
      }),
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: uint16(0),
        maxLiquidationBonus: uint32(100_00),
        liquidationFee: uint16(0)
      })
    });
    return items;
  }

  function hubSpokeToAssetsAdditions()
    public
    pure
    override
    returns (IConfigEngine.SpokeToAssetsAddition[] memory)
  {
    IConfigEngine.SpokeToAssetsAddition[] memory items = new IConfigEngine.SpokeToAssetsAddition[](
      1
    );
    {
      IConfigEngine.SpokeAssetConfig[] memory subAssets = new IConfigEngine.SpokeAssetConfig[](1);
      subAssets[0] = IConfigEngine.SpokeAssetConfig({
        underlying: USAT,
        config: IHub.SpokeConfig({
          addCap: 5_000_000,
          drawCap: 4_000_000,
          riskPremiumThreshold: 0,
          active: true,
          halted: false
        })
      });
      items[0] = IConfigEngine.SpokeToAssetsAddition({
        hubConfigurator: AaveV4Ethereum.HUB_CONFIGURATOR,
        hub: address(AaveV4EthereumHubs.CORE_HUB),
        spoke: address(AaveV4EthereumSpokes.MAIN_SPOKE),
        assets: subAssets
      });
    }
    return items;
  }
}
