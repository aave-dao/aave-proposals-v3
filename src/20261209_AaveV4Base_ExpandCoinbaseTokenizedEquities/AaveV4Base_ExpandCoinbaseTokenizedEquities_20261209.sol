// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV4Base, AaveV4BaseHubs, AaveV4BaseIRStrategies, AaveV4BaseSpokes} from 'aave-address-book/AaveV4Base.sol';
import {AaveV4PayloadBase} from 'aave-helpers/src/v4-config-engine/AaveV4PayloadBase.sol';
import {IAaveV4ConfigEngine as IConfigEngine} from 'aave-address-book/AaveV4.sol';
import {IHub} from 'aave-v4/hub/interfaces/IHub.sol';
import {ISpoke} from 'aave-v4/spoke/interfaces/ISpoke.sol';
import {V4EngineDefaults} from 'aave-helpers/src/v4-config-engine/V4EngineDefaults.sol';

/**
 * @title Expand Coinbase Tokenized Equities on Base
 * @author LlamaRisk
 * - Snapshot: https://snapshot.box/#/s:aavedao.eth/proposal/0xf17a31524dcdba99714f7e7283f2c05c22050257168f5f18f2fb4eb09e4fe8fd
 * - Discussion: https://governance.aave.com/t/arfc-expand-coinbase-tokenized-equities-on-base/26441
 * @dev NFLXc, MSTRc and ANTc are listed with the parameters of the addendum to the collateral factor update:
 * - Snapshot: https://snapshot.box/#/s:aavedao.eth/proposal/0xc477e52b43154d7cd9fa799e2af87d3fce389172a3da1a21126e8dd926587b66
 * - Discussion: https://governance.aave.com/t/arfc-collateral-factor-update-for-coinbase-tokenized-equities-on-base/26482/3
 */
contract AaveV4Base_ExpandCoinbaseTokenizedEquities_20261209 is AaveV4PayloadBase {
  // https://basescan.org/address/0xb20000000000000000000058B8c947e44011dFE6
  address public constant NFLXC = 0xb20000000000000000000058B8c947e44011dFE6;

  // https://basescan.org/address/0xb200000000000000000000347AFbA223D7B6b63C
  address public constant ORCLC = 0xb200000000000000000000347AFbA223D7B6b63C;

  // https://basescan.org/address/0xb2000000000000000000007d16372840dF4dAbbe
  address public constant PLTRC = 0xb2000000000000000000007d16372840dF4dAbbe;

  // https://basescan.org/address/0xB2000000000000000000000d8Ce462E99ee7A47B
  address public constant AMDC = 0xB2000000000000000000000d8Ce462E99ee7A47B;

  // https://basescan.org/address/0xB20000000000000000000082Cd2C7801305808Df
  address public constant NOWC = 0xB20000000000000000000082Cd2C7801305808Df;

  // https://basescan.org/address/0xb2000000000000000000004884b426556b92883d
  address public constant MSTRC = 0xb2000000000000000000004884b426556b92883d;

  // https://basescan.org/address/0xb20000000000000000000016e38FD364d271Ba28
  address public constant ANTC = 0xb20000000000000000000016e38FD364d271Ba28;

  // https://basescan.org/address/0x47B87f45bD4b579c39384BfDEc9B22aF43946E23
  address public constant MAG7_SPOKE_NFLXC_PRICE_FEED = 0x47B87f45bD4b579c39384BfDEc9B22aF43946E23;

  // https://basescan.org/address/0xA38eE6B67F266FdAcAcf7555226C792c75104687
  address public constant MAG7_SPOKE_ORCLC_PRICE_FEED = 0xA38eE6B67F266FdAcAcf7555226C792c75104687;

  // https://basescan.org/address/0xe4A7ae370fbaed5B05F9bA1af56D2B5E10c8A0a5
  address public constant MAG7_SPOKE_PLTRC_PRICE_FEED = 0xe4A7ae370fbaed5B05F9bA1af56D2B5E10c8A0a5;

  // https://basescan.org/address/0xCF5fc199F6Fd382c06268Eb68205C134E533baF1
  address public constant MAG7_SPOKE_AMDC_PRICE_FEED = 0xCF5fc199F6Fd382c06268Eb68205C134E533baF1;

  // https://basescan.org/address/0x5DC18AD2c67B136f56B17352fFEC2B7685691269
  address public constant MAG7_SPOKE_NOWC_PRICE_FEED = 0x5DC18AD2c67B136f56B17352fFEC2B7685691269;

  // https://basescan.org/address/0xB3cE282CD188b35DA0E38D8Bc7d58e33173D202a
  address public constant MAG7_SPOKE_MSTRC_PRICE_FEED = 0xB3cE282CD188b35DA0E38D8Bc7d58e33173D202a;

  // https://basescan.org/address/0xeEDc7412E991a3F2BD693eb2aC7fB0F27d4660dA
  address public constant MAG7_SPOKE_ANTC_PRICE_FEED = 0xeEDc7412E991a3F2BD693eb2aC7fB0F27d4660dA;

  // Collateral factors
  uint16 public constant NFLXC_COLLATERAL_FACTOR = 60_00;
  uint16 public constant ORCLC_COLLATERAL_FACTOR = 58_00;
  uint16 public constant PLTRC_COLLATERAL_FACTOR = 58_00;
  uint16 public constant AMDC_COLLATERAL_FACTOR = 49_00;
  uint16 public constant NOWC_COLLATERAL_FACTOR = 50_00;
  uint16 public constant MSTRC_COLLATERAL_FACTOR = 40_00;
  uint16 public constant ANTC_COLLATERAL_FACTOR = 45_00;

  /// @dev maximum liquidation bonus of NFLXc, ORCLc, PLTRc, AMDc and NOWc
  uint32 public constant MAX_LIQUIDATION_BONUS = 105_50;
  uint32 public constant MSTRC_MAX_LIQUIDATION_BONUS = 108_00;
  uint32 public constant ANTC_MAX_LIQUIDATION_BONUS = 106_50;

  /// @dev liquidation fee of all seven reserves
  uint16 public constant LIQUIDATION_FEE = 10_00;

  /// @dev collateral risk of MSTRc and ANTc, the other five reserves carry none
  uint24 public constant MSTRC_COLLATERAL_RISK = 10_00;
  uint24 public constant ANTC_COLLATERAL_RISK = 10_00;

  /// @dev add caps on the Mag-7 Spoke, in whole tokens
  uint40 public constant NFLXC_ADD_CAP = 79_038;
  uint40 public constant ORCLC_ADD_CAP = 42_378;
  uint40 public constant PLTRC_ADD_CAP = 29_617;
  uint40 public constant AMDC_ADD_CAP = 9_704;
  uint40 public constant NOWC_ADD_CAP = 50_195;
  uint40 public constant MSTRC_ADD_CAP = 20_649;
  uint40 public constant ANTC_ADD_CAP = 10_291;

  function hubAssetListings() public pure override returns (IConfigEngine.AssetListing[] memory) {
    IConfigEngine.AssetListing[] memory items = new IConfigEngine.AssetListing[](7);
    items[0] = IConfigEngine.AssetListing({
      hubConfigurator: AaveV4Base.HUB_CONFIGURATOR,
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: NFLXC,
      feeReceiver: address(AaveV4Base.TREASURY_SPOKE),
      liquidityFee: 0,
      // the hub has one interest rate strategy contract shared by all assets, AAPLc is only its address-book alias
      irStrategy: address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      irData: V4EngineDefaults.nonBorrowableIRData(),
      tokenization: V4EngineDefaults.noTokenization()
    });
    items[1] = IConfigEngine.AssetListing({
      hubConfigurator: AaveV4Base.HUB_CONFIGURATOR,
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: ORCLC,
      feeReceiver: address(AaveV4Base.TREASURY_SPOKE),
      liquidityFee: 0,
      irStrategy: address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      irData: V4EngineDefaults.nonBorrowableIRData(),
      tokenization: V4EngineDefaults.noTokenization()
    });
    items[2] = IConfigEngine.AssetListing({
      hubConfigurator: AaveV4Base.HUB_CONFIGURATOR,
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: PLTRC,
      feeReceiver: address(AaveV4Base.TREASURY_SPOKE),
      liquidityFee: 0,
      irStrategy: address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      irData: V4EngineDefaults.nonBorrowableIRData(),
      tokenization: V4EngineDefaults.noTokenization()
    });
    items[3] = IConfigEngine.AssetListing({
      hubConfigurator: AaveV4Base.HUB_CONFIGURATOR,
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: AMDC,
      feeReceiver: address(AaveV4Base.TREASURY_SPOKE),
      liquidityFee: 0,
      irStrategy: address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      irData: V4EngineDefaults.nonBorrowableIRData(),
      tokenization: V4EngineDefaults.noTokenization()
    });
    items[4] = IConfigEngine.AssetListing({
      hubConfigurator: AaveV4Base.HUB_CONFIGURATOR,
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: NOWC,
      feeReceiver: address(AaveV4Base.TREASURY_SPOKE),
      liquidityFee: 0,
      irStrategy: address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      irData: V4EngineDefaults.nonBorrowableIRData(),
      tokenization: V4EngineDefaults.noTokenization()
    });
    items[5] = IConfigEngine.AssetListing({
      hubConfigurator: AaveV4Base.HUB_CONFIGURATOR,
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: MSTRC,
      feeReceiver: address(AaveV4Base.TREASURY_SPOKE),
      liquidityFee: 0,
      irStrategy: address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      irData: V4EngineDefaults.nonBorrowableIRData(),
      tokenization: V4EngineDefaults.noTokenization()
    });
    items[6] = IConfigEngine.AssetListing({
      hubConfigurator: AaveV4Base.HUB_CONFIGURATOR,
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: ANTC,
      feeReceiver: address(AaveV4Base.TREASURY_SPOKE),
      liquidityFee: 0,
      irStrategy: address(AaveV4BaseIRStrategies.EQUITIES_AAPLc_IR_STRATEGY),
      irData: V4EngineDefaults.nonBorrowableIRData(),
      tokenization: V4EngineDefaults.noTokenization()
    });
    return items;
  }

  function spokeReserveListings()
    public
    pure
    override
    returns (IConfigEngine.ReserveListing[] memory)
  {
    IConfigEngine.ReserveListing[] memory items = new IConfigEngine.ReserveListing[](7);
    items[0] = IConfigEngine.ReserveListing({
      spokeConfigurator: AaveV4Base.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: NFLXC,
      priceSource: MAG7_SPOKE_NFLXC_PRICE_FEED,
      config: ISpoke.ReserveConfig({
        collateralRisk: 0,
        paused: false,
        frozen: false,
        borrowable: false,
        receiveSharesEnabled: true
      }),
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: NFLXC_COLLATERAL_FACTOR,
        maxLiquidationBonus: MAX_LIQUIDATION_BONUS,
        liquidationFee: LIQUIDATION_FEE
      })
    });
    items[1] = IConfigEngine.ReserveListing({
      spokeConfigurator: AaveV4Base.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: ORCLC,
      priceSource: MAG7_SPOKE_ORCLC_PRICE_FEED,
      config: ISpoke.ReserveConfig({
        collateralRisk: 0,
        paused: false,
        frozen: false,
        borrowable: false,
        receiveSharesEnabled: true
      }),
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: ORCLC_COLLATERAL_FACTOR,
        maxLiquidationBonus: MAX_LIQUIDATION_BONUS,
        liquidationFee: LIQUIDATION_FEE
      })
    });
    items[2] = IConfigEngine.ReserveListing({
      spokeConfigurator: AaveV4Base.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: PLTRC,
      priceSource: MAG7_SPOKE_PLTRC_PRICE_FEED,
      config: ISpoke.ReserveConfig({
        collateralRisk: 0,
        paused: false,
        frozen: false,
        borrowable: false,
        receiveSharesEnabled: true
      }),
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: PLTRC_COLLATERAL_FACTOR,
        maxLiquidationBonus: MAX_LIQUIDATION_BONUS,
        liquidationFee: LIQUIDATION_FEE
      })
    });
    items[3] = IConfigEngine.ReserveListing({
      spokeConfigurator: AaveV4Base.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: AMDC,
      priceSource: MAG7_SPOKE_AMDC_PRICE_FEED,
      config: ISpoke.ReserveConfig({
        collateralRisk: 0,
        paused: false,
        frozen: false,
        borrowable: false,
        receiveSharesEnabled: true
      }),
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: AMDC_COLLATERAL_FACTOR,
        maxLiquidationBonus: MAX_LIQUIDATION_BONUS,
        liquidationFee: LIQUIDATION_FEE
      })
    });
    items[4] = IConfigEngine.ReserveListing({
      spokeConfigurator: AaveV4Base.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: NOWC,
      priceSource: MAG7_SPOKE_NOWC_PRICE_FEED,
      config: ISpoke.ReserveConfig({
        collateralRisk: 0,
        paused: false,
        frozen: false,
        borrowable: false,
        receiveSharesEnabled: true
      }),
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: NOWC_COLLATERAL_FACTOR,
        maxLiquidationBonus: MAX_LIQUIDATION_BONUS,
        liquidationFee: LIQUIDATION_FEE
      })
    });
    items[5] = IConfigEngine.ReserveListing({
      spokeConfigurator: AaveV4Base.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: MSTRC,
      priceSource: MAG7_SPOKE_MSTRC_PRICE_FEED,
      config: ISpoke.ReserveConfig({
        collateralRisk: MSTRC_COLLATERAL_RISK,
        paused: false,
        frozen: false,
        borrowable: false,
        receiveSharesEnabled: true
      }),
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: MSTRC_COLLATERAL_FACTOR,
        maxLiquidationBonus: MSTRC_MAX_LIQUIDATION_BONUS,
        liquidationFee: LIQUIDATION_FEE
      })
    });
    items[6] = IConfigEngine.ReserveListing({
      spokeConfigurator: AaveV4Base.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: ANTC,
      priceSource: MAG7_SPOKE_ANTC_PRICE_FEED,
      config: ISpoke.ReserveConfig({
        collateralRisk: ANTC_COLLATERAL_RISK,
        paused: false,
        frozen: false,
        borrowable: false,
        receiveSharesEnabled: true
      }),
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: ANTC_COLLATERAL_FACTOR,
        maxLiquidationBonus: ANTC_MAX_LIQUIDATION_BONUS,
        liquidationFee: LIQUIDATION_FEE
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
      IConfigEngine.SpokeAssetConfig[] memory subAssets = new IConfigEngine.SpokeAssetConfig[](7);
      subAssets[0] = IConfigEngine.SpokeAssetConfig({
        underlying: NFLXC,
        config: IHub.SpokeConfig({
          addCap: NFLXC_ADD_CAP,
          drawCap: 0,
          riskPremiumThreshold: 0,
          active: true,
          halted: false
        })
      });
      subAssets[1] = IConfigEngine.SpokeAssetConfig({
        underlying: ORCLC,
        config: IHub.SpokeConfig({
          addCap: ORCLC_ADD_CAP,
          drawCap: 0,
          riskPremiumThreshold: 0,
          active: true,
          halted: false
        })
      });
      subAssets[2] = IConfigEngine.SpokeAssetConfig({
        underlying: PLTRC,
        config: IHub.SpokeConfig({
          addCap: PLTRC_ADD_CAP,
          drawCap: 0,
          riskPremiumThreshold: 0,
          active: true,
          halted: false
        })
      });
      subAssets[3] = IConfigEngine.SpokeAssetConfig({
        underlying: AMDC,
        config: IHub.SpokeConfig({
          addCap: AMDC_ADD_CAP,
          drawCap: 0,
          riskPremiumThreshold: 0,
          active: true,
          halted: false
        })
      });
      subAssets[4] = IConfigEngine.SpokeAssetConfig({
        underlying: NOWC,
        config: IHub.SpokeConfig({
          addCap: NOWC_ADD_CAP,
          drawCap: 0,
          riskPremiumThreshold: 0,
          active: true,
          halted: false
        })
      });
      subAssets[5] = IConfigEngine.SpokeAssetConfig({
        underlying: MSTRC,
        config: IHub.SpokeConfig({
          addCap: MSTRC_ADD_CAP,
          drawCap: 0,
          riskPremiumThreshold: 0,
          active: true,
          halted: false
        })
      });
      subAssets[6] = IConfigEngine.SpokeAssetConfig({
        underlying: ANTC,
        config: IHub.SpokeConfig({
          addCap: ANTC_ADD_CAP,
          drawCap: 0,
          riskPremiumThreshold: 0,
          active: true,
          halted: false
        })
      });
      items[0] = IConfigEngine.SpokeToAssetsAddition({
        hubConfigurator: AaveV4Base.HUB_CONFIGURATOR,
        hub: address(AaveV4BaseHubs.EQUITIES_HUB),
        spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
        assets: subAssets
      });
    }
    return items;
  }
}
