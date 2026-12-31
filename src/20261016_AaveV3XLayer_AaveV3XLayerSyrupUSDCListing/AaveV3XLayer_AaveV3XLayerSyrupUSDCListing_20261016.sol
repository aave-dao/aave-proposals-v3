// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3XLayer, AaveV3XLayerAssets} from 'aave-address-book/AaveV3XLayer.sol';
import {AaveV3PayloadXLayer} from 'aave-helpers/src/v3-config-engine/AaveV3PayloadXLayer.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {SafeERC20} from 'openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol';

/**
 * @title Onboard syrupUSDC to Aave V3 X Layer
 * @author @TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-asset-listing-syrupusdc-x-layer/25855
 */
contract AaveV3XLayer_AaveV3XLayerSyrupUSDCListing_20261016 is AaveV3PayloadXLayer {
  using SafeERC20 for IERC20;

  // https://www.oklink.com/x-layer/address/0xD503b0581aa504e75B345bF4Cb8c359D8D1a042f
  address public constant syrupUSDC = 0xD503b0581aa504e75B345bF4Cb8c359D8D1a042f;
  uint256 public constant syrupUSDC_SEED_AMOUNT = 150e6;
  // https://www.oklink.com/x-layer/address/0x728468E6972A72d36Fd5B998A09748CA8C699025
  address public constant syrupUSDC_PRICE_FEED = 0x728468E6972A72d36Fd5B998A09748CA8C699025;

  uint256 public constant syrupUSDC_LTV = 0;
  uint256 public constant syrupUSDC_LIQ_THRESHOLD = 0;
  uint256 public constant syrupUSDC_LIQ_BONUS = 0;
  uint256 public constant syrupUSDC_RESERVE_FACTOR = 50_00;
  uint256 public constant syrupUSDC_SUPPLY_CAP = 50_000_000;
  uint256 public constant syrupUSDC_BORROW_CAP = 1;
  uint256 public constant syrupUSDC_LIQ_PROTOCOL_FEE = 10_00;
  uint256 public constant syrupUSDC_OPTIMAL_USAGE_RATIO = 45_00;
  uint256 public constant syrupUSDC_BASE_VARIABLE_BORROW_RATE = 0;
  uint256 public constant syrupUSDC_VARIABLE_RATE_SLOPE_1 = 10_00;
  uint256 public constant syrupUSDC_VARIABLE_RATE_SLOPE_2 = 300_00;

  string public constant EMODE_LABEL = 'syrupUSDC__Stablecoins';
  uint256 public constant EMODE_LTV = 90_00;
  uint256 public constant EMODE_LIQ_THRESHOLD = 92_00;
  uint256 public constant EMODE_LIQ_BONUS = 4_00;
  bool public constant EMODE_ISOLATED = false;

  function _postExecute() internal override {
    IERC20(syrupUSDC).forceApprove(address(AaveV3XLayer.POOL), syrupUSDC_SEED_AMOUNT);
    AaveV3XLayer.POOL.supply(syrupUSDC, syrupUSDC_SEED_AMOUNT, address(AaveV3XLayer.DUST_BIN), 0);
  }

  function newListings() public pure override returns (IAaveV3ConfigEngine.Listing[] memory) {
    IAaveV3ConfigEngine.Listing[] memory listings = new IAaveV3ConfigEngine.Listing[](1);

    listings[0] = IAaveV3ConfigEngine.Listing({
      asset: syrupUSDC,
      assetSymbol: 'syrupUSDC',
      priceFeed: syrupUSDC_PRICE_FEED,
      enabledToBorrow: EngineFlags.DISABLED,
      flashloanable: EngineFlags.ENABLED,
      ltv: syrupUSDC_LTV,
      liqThreshold: syrupUSDC_LIQ_THRESHOLD,
      liqBonus: syrupUSDC_LIQ_BONUS,
      reserveFactor: syrupUSDC_RESERVE_FACTOR,
      supplyCap: syrupUSDC_SUPPLY_CAP,
      borrowCap: syrupUSDC_BORROW_CAP,
      liqProtocolFee: syrupUSDC_LIQ_PROTOCOL_FEE,
      rateStrategyParams: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: syrupUSDC_OPTIMAL_USAGE_RATIO,
        baseVariableBorrowRate: syrupUSDC_BASE_VARIABLE_BORROW_RATE,
        variableRateSlope1: syrupUSDC_VARIABLE_RATE_SLOPE_1,
        variableRateSlope2: syrupUSDC_VARIABLE_RATE_SLOPE_2
      })
    });

    return listings;
  }

  function eModeCategoryCreations()
    public
    pure
    override
    returns (IAaveV3ConfigEngine.EModeCategoryCreation[] memory)
  {
    IAaveV3ConfigEngine.EModeCategoryCreation[]
      memory eModeCreations = new IAaveV3ConfigEngine.EModeCategoryCreation[](1);

    address[] memory collateralAssets_SyrupUSDC__Stablecoins = new address[](1);
    address[] memory borrowableAssets_SyrupUSDC__Stablecoins = new address[](4);

    collateralAssets_SyrupUSDC__Stablecoins[0] = syrupUSDC;
    borrowableAssets_SyrupUSDC__Stablecoins[0] = AaveV3XLayerAssets.USDT_UNDERLYING;
    borrowableAssets_SyrupUSDC__Stablecoins[1] = AaveV3XLayerAssets.USDG_UNDERLYING;
    borrowableAssets_SyrupUSDC__Stablecoins[2] = AaveV3XLayerAssets.USDC_UNDERLYING;
    borrowableAssets_SyrupUSDC__Stablecoins[3] = AaveV3XLayerAssets.GHO_UNDERLYING;

    eModeCreations[0] = IAaveV3ConfigEngine.EModeCategoryCreation({
      ltv: EMODE_LTV,
      liqThreshold: EMODE_LIQ_THRESHOLD,
      liqBonus: EMODE_LIQ_BONUS,
      label: EMODE_LABEL,
      isolated: EMODE_ISOLATED,
      collaterals: collateralAssets_SyrupUSDC__Stablecoins,
      borrowables: borrowableAssets_SyrupUSDC__Stablecoins
    });

    return eModeCreations;
  }
}
