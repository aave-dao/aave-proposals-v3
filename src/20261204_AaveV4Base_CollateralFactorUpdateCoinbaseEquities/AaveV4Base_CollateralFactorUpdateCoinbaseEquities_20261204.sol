// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV4Base, AaveV4BaseSpokes, AaveV4BaseHubs, AaveV4BaseAssets} from 'aave-address-book/AaveV4Base.sol';
import {AaveV4PayloadBase} from 'aave-helpers/src/v4-config-engine/AaveV4PayloadBase.sol';
import {IAaveV4ConfigEngine as IConfigEngine} from 'aave-address-book/AaveV4.sol';
import {ISpoke} from 'aave-v4/spoke/interfaces/ISpoke.sol';

/**
 * @title Collateral Factor Update for Coinbase Tokenized Equities on Base
 * @author LlamaRisk
 * - Snapshot: https://snapshot.box/#/s:aavedao.eth/proposal/0xc477e52b43154d7cd9fa799e2af87d3fce389172a3da1a21126e8dd926587b66
 * - Discussion: https://governance.aave.com/t/arfc-collateral-factor-update-for-coinbase-tokenized-equities-on-base/26482
 */
contract AaveV4Base_CollateralFactorUpdateCoinbaseEquities_20261204 is AaveV4PayloadBase {
  /// @dev new collateral factor of AAPLc, AMZNc, GOOGLc, MSFTc and NVDAc
  uint16 public constant COLLATERAL_FACTOR = 65_00;
  /// @dev current maximum liquidation bonus of AAPLc, AMZNc, GOOGLc, MSFTc and NVDAc, unchanged
  uint32 public constant MAX_LIQUIDATION_BONUS = 105_50;
  uint16 public constant SPCXc_COLLATERAL_FACTOR = 53_00;
  /// @dev current maximum liquidation bonus of SPCXc, unchanged
  uint32 public constant SPCXc_MAX_LIQUIDATION_BONUS = 106_50;
  /// @dev current liquidation fee of all six reserves, unchanged
  uint16 public constant LIQUIDATION_FEE = 10_00;

  function spokeDynamicReserveConfigAdditions()
    public
    pure
    override
    returns (IConfigEngine.DynamicReserveConfigAddition[] memory)
  {
    IConfigEngine.DynamicReserveConfigAddition[]
      memory items = new IConfigEngine.DynamicReserveConfigAddition[](6);
    items[0] = IConfigEngine.DynamicReserveConfigAddition({
      spokeConfigurator: AaveV4Base.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: AaveV4BaseAssets.AAPLc_UNDERLYING,
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: COLLATERAL_FACTOR,
        maxLiquidationBonus: MAX_LIQUIDATION_BONUS,
        liquidationFee: LIQUIDATION_FEE
      })
    });
    items[1] = IConfigEngine.DynamicReserveConfigAddition({
      spokeConfigurator: AaveV4Base.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: AaveV4BaseAssets.AMZNc_UNDERLYING,
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: COLLATERAL_FACTOR,
        maxLiquidationBonus: MAX_LIQUIDATION_BONUS,
        liquidationFee: LIQUIDATION_FEE
      })
    });
    items[2] = IConfigEngine.DynamicReserveConfigAddition({
      spokeConfigurator: AaveV4Base.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: AaveV4BaseAssets.GOOGLc_UNDERLYING,
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: COLLATERAL_FACTOR,
        maxLiquidationBonus: MAX_LIQUIDATION_BONUS,
        liquidationFee: LIQUIDATION_FEE
      })
    });
    items[3] = IConfigEngine.DynamicReserveConfigAddition({
      spokeConfigurator: AaveV4Base.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: AaveV4BaseAssets.MSFTc_UNDERLYING,
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: COLLATERAL_FACTOR,
        maxLiquidationBonus: MAX_LIQUIDATION_BONUS,
        liquidationFee: LIQUIDATION_FEE
      })
    });
    items[4] = IConfigEngine.DynamicReserveConfigAddition({
      spokeConfigurator: AaveV4Base.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: AaveV4BaseAssets.NVDAc_UNDERLYING,
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: COLLATERAL_FACTOR,
        maxLiquidationBonus: MAX_LIQUIDATION_BONUS,
        liquidationFee: LIQUIDATION_FEE
      })
    });
    items[5] = IConfigEngine.DynamicReserveConfigAddition({
      spokeConfigurator: AaveV4Base.SPOKE_CONFIGURATOR,
      spoke: address(AaveV4BaseSpokes.MAG7_SPOKE),
      hub: address(AaveV4BaseHubs.EQUITIES_HUB),
      underlying: AaveV4BaseAssets.SPCXc_UNDERLYING,
      dynamicConfig: ISpoke.DynamicReserveConfig({
        collateralFactor: SPCXc_COLLATERAL_FACTOR,
        maxLiquidationBonus: SPCXc_MAX_LIQUIDATION_BONUS,
        liquidationFee: LIQUIDATION_FEE
      })
    });
    return items;
  }
}
