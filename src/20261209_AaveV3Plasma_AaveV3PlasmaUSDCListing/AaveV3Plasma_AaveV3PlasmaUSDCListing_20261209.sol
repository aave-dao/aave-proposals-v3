// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Plasma, AaveV3PlasmaEModes} from 'aave-address-book/AaveV3Plasma.sol';
import {AaveV3PayloadPlasma} from 'aave-helpers/src/v3-config-engine/AaveV3PayloadPlasma.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {SafeERC20} from 'openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol';

/**
 * @title Onboard USDC to Aave V3 Plasma
 * @author @TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-asset-listing-usdc-plasma/26438
 */
contract AaveV3Plasma_AaveV3PlasmaUSDCListing_20261209 is AaveV3PayloadPlasma {
  using SafeERC20 for IERC20;

  // https://plasmascan.to/address/0x2d661C89D812261039AF9764eceaAee884f5F67F
  address public constant USDC = 0x2d661C89D812261039AF9764eceaAee884f5F67F;
  uint256 public constant USDC_SEED_AMOUNT = 100e6;
  // https://plasmascan.to/address/0x4723A2273808d8bA0c9844309ff6deFDb904fE96
  address public constant USDC_PRICE_FEED = 0x4723A2273808d8bA0c9844309ff6deFDb904fE96;

  function _postExecute() internal override {
    IERC20(USDC).forceApprove(address(AaveV3Plasma.POOL), USDC_SEED_AMOUNT);
    AaveV3Plasma.POOL.supply({
      asset: USDC,
      amount: USDC_SEED_AMOUNT,
      onBehalfOf: AaveV3Plasma.DUST_BIN,
      referralCode: 0
    });
  }

  function newListings() public pure override returns (IAaveV3ConfigEngine.Listing[] memory) {
    IAaveV3ConfigEngine.Listing[] memory listings = new IAaveV3ConfigEngine.Listing[](1);

    listings[0] = IAaveV3ConfigEngine.Listing({
      asset: USDC,
      assetSymbol: 'USDC',
      priceFeed: USDC_PRICE_FEED,
      enabledToBorrow: EngineFlags.ENABLED,
      flashloanable: EngineFlags.ENABLED,
      ltv: 75_00,
      liqThreshold: 78_00,
      liqBonus: 4_50,
      reserveFactor: 10_00,
      supplyCap: 50_000_000,
      borrowCap: 45_000_000,
      liqProtocolFee: 10_00,
      rateStrategyParams: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: 90_00,
        baseVariableBorrowRate: 0,
        variableRateSlope1: 4_10,
        variableRateSlope2: 10_00
      })
    });

    return listings;
  }

  function assetsEModeUpdates()
    public
    pure
    override
    returns (IAaveV3ConfigEngine.AssetEModeUpdate[] memory)
  {
    IAaveV3ConfigEngine.AssetEModeUpdate[]
      memory assetEModeUpdates = new IAaveV3ConfigEngine.AssetEModeUpdate[](8);

    assetEModeUpdates[0] = IAaveV3ConfigEngine.AssetEModeUpdate({
      asset: USDC,
      eModeCategory: AaveV3PlasmaEModes.USDe__USDT0,
      borrowable: EngineFlags.ENABLED,
      collateral: EngineFlags.DISABLED,
      ltvzero: EngineFlags.DISABLED
    });
    assetEModeUpdates[1] = IAaveV3ConfigEngine.AssetEModeUpdate({
      asset: USDC,
      eModeCategory: AaveV3PlasmaEModes.USDe_sUSDe__USDT0_GHO,
      borrowable: EngineFlags.ENABLED,
      collateral: EngineFlags.DISABLED,
      ltvzero: EngineFlags.DISABLED
    });
    assetEModeUpdates[2] = IAaveV3ConfigEngine.AssetEModeUpdate({
      asset: USDC,
      eModeCategory: AaveV3PlasmaEModes.weETH__USDT0,
      borrowable: EngineFlags.ENABLED,
      collateral: EngineFlags.DISABLED,
      ltvzero: EngineFlags.DISABLED
    });
    assetEModeUpdates[3] = IAaveV3ConfigEngine.AssetEModeUpdate({
      asset: USDC,
      eModeCategory: AaveV3PlasmaEModes.syrupUSDT__USDT0,
      borrowable: EngineFlags.ENABLED,
      collateral: EngineFlags.DISABLED,
      ltvzero: EngineFlags.DISABLED
    });
    assetEModeUpdates[4] = IAaveV3ConfigEngine.AssetEModeUpdate({
      asset: USDC,
      eModeCategory: AaveV3PlasmaEModes.WXPL__USDT0,
      borrowable: EngineFlags.ENABLED,
      collateral: EngineFlags.DISABLED,
      ltvzero: EngineFlags.DISABLED
    });
    assetEModeUpdates[5] = IAaveV3ConfigEngine.AssetEModeUpdate({
      asset: USDC,
      eModeCategory: AaveV3PlasmaEModes.GHO__USDT0,
      borrowable: EngineFlags.ENABLED,
      collateral: EngineFlags.DISABLED,
      ltvzero: EngineFlags.DISABLED
    });
    assetEModeUpdates[6] = IAaveV3ConfigEngine.AssetEModeUpdate({
      asset: USDC,
      eModeCategory: AaveV3PlasmaEModes.syrupUSDT_GHO__USDT0,
      borrowable: EngineFlags.ENABLED,
      collateral: EngineFlags.DISABLED,
      ltvzero: EngineFlags.DISABLED
    });
    assetEModeUpdates[7] = IAaveV3ConfigEngine.AssetEModeUpdate({
      asset: USDC,
      eModeCategory: AaveV3PlasmaEModes.sUSDe_PT_sUSDE_22OCT2026__USDT0_USDe_GHO,
      borrowable: EngineFlags.ENABLED,
      collateral: EngineFlags.DISABLED,
      ltvzero: EngineFlags.DISABLED
    });

    return assetEModeUpdates;
  }
}
