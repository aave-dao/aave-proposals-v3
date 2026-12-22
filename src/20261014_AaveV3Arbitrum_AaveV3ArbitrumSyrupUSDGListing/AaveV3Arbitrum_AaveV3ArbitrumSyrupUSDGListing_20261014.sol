// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Arbitrum, AaveV3ArbitrumAssets} from 'aave-address-book/AaveV3Arbitrum.sol';
import {MiscArbitrum} from 'aave-address-book/MiscArbitrum.sol';
import {AaveV3PayloadArbitrum} from 'aave-helpers/src/v3-config-engine/AaveV3PayloadArbitrum.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';
import {ICapsRangeValidationModule as IRvm} from '../interfaces/ICapsRangeValidationModule.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {SafeERC20} from 'openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol';

/**
 * @title Onboard syrupUSDG to Aave V3 Arbitrum
 * @author @TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-asset-listing-syrupusdg-arbitrum/25851
 */
contract AaveV3Arbitrum_AaveV3ArbitrumSyrupUSDGListing_20261014 is AaveV3PayloadArbitrum {
  using SafeERC20 for IERC20;

  // https://arbiscan.io/address/0x004B506865409877C9fA29bfb1ebA929984B9bbC
  address public constant USDG = 0x004B506865409877C9fA29bfb1ebA929984B9bbC;
  // https://arbiscan.io/address/0xE1B0dC5A21b10f1634fBfbE9976fBA2Ee2e1c762
  address public constant syrupUSDG = 0xE1B0dC5A21b10f1634fBfbE9976fBA2Ee2e1c762;
  uint256 public constant syrupUSDG_SEED_AMOUNT = 150e6;
  uint256 public constant syrupUSDG_LTV = 0;
  uint256 public constant syrupUSDG_LIQ_THRESHOLD = 0;
  uint256 public constant syrupUSDG_LIQ_BONUS = 0;
  uint256 public constant syrupUSDG_RESERVE_FACTOR = 50_00;
  uint256 public constant syrupUSDG_SUPPLY_CAP = 20_000_000;
  uint256 public constant syrupUSDG_BORROW_CAP = 1;
  uint256 public constant syrupUSDG_LIQ_PROTOCOL_FEE = 10_00;
  uint256 public constant syrupUSDG_OPTIMAL_USAGE_RATIO = 45_00;
  uint256 public constant syrupUSDG_BASE_VARIABLE_BORROW_RATE = 0;
  uint256 public constant syrupUSDG_VARIABLE_RATE_SLOPE_1 = 10_00;
  uint256 public constant syrupUSDG_VARIABLE_RATE_SLOPE_2 = 300_00;
  string public constant EMODE_LABEL = 'syrupUSDG__Stablecoins';
  uint256 public constant EMODE_LTV = 90_00;
  uint256 public constant EMODE_LIQ_THRESHOLD = 92_00;
  uint256 public constant EMODE_LIQ_BONUS = 4_00;
  // floor($15M / $1.02148760), the syrupUSDG oracle answer on 4 Dec 2026, as in the LlamaGuard Caps activation
  uint64 public constant syrupUSDG_CAPS_MAX_HEADROOM = 14_684_466;
  // match the LlamaGuard Caps activation payload
  uint16 public constant CAPS_ALPHA_BPS = 10_00;
  uint16 public constant CAPS_CUT_BAND_BPS = 10_00;
  // https://arbiscan.io/address/0x1cCb178FDC1e2D4016BD423a5d48226835D2AfB6
  address public constant syrupUSDG_PRICE_FEED = 0x1cCb178FDC1e2D4016BD423a5d48226835D2AfB6;

  function _preExecute() internal view override {
    // the module accepts the entry only within the Bounds that the caps payload sets
    IRvm.Bounds memory bounds = IRvm(MiscArbitrum.LLAMARISK_CAPS_RANGE_VALIDATION_MODULE).getBounds(
      IRvm.CapKind.BORROW
    );
    require(
      bounds.alphaBpsLimit >= CAPS_ALPHA_BPS && bounds.cutBandBpsLimit >= CAPS_CUT_BAND_BPS,
      'CAPS_ACTIVATION_NOT_EXECUTED'
    );
  }

  function _postExecute() internal override {
    IERC20(syrupUSDG).forceApprove(address(AaveV3Arbitrum.POOL), syrupUSDG_SEED_AMOUNT);
    AaveV3Arbitrum.POOL.supply(syrupUSDG, syrupUSDG_SEED_AMOUNT, AaveV3Arbitrum.DUST_BIN, 0);

    IRvm(MiscArbitrum.LLAMARISK_CAPS_RANGE_VALIDATION_MODULE).setRateLimitConfig(
      syrupUSDG,
      IRvm.CapKind.BORROW,
      IRvm.RateLimitConfig({
        maxCap: uint64(syrupUSDG_BORROW_CAP),
        maxHeadroom: syrupUSDG_CAPS_MAX_HEADROOM,
        alphaBps: CAPS_ALPHA_BPS,
        cutBandBps: CAPS_CUT_BAND_BPS
      })
    );
  }

  function newListings() public pure override returns (IAaveV3ConfigEngine.Listing[] memory) {
    IAaveV3ConfigEngine.Listing[] memory listings = new IAaveV3ConfigEngine.Listing[](1);

    listings[0] = IAaveV3ConfigEngine.Listing({
      asset: syrupUSDG,
      assetSymbol: 'syrupUSDG',
      priceFeed: syrupUSDG_PRICE_FEED,
      enabledToBorrow: EngineFlags.DISABLED,
      flashloanable: EngineFlags.ENABLED,
      ltv: syrupUSDG_LTV,
      liqThreshold: syrupUSDG_LIQ_THRESHOLD,
      liqBonus: syrupUSDG_LIQ_BONUS,
      reserveFactor: syrupUSDG_RESERVE_FACTOR,
      supplyCap: syrupUSDG_SUPPLY_CAP,
      borrowCap: syrupUSDG_BORROW_CAP,
      liqProtocolFee: syrupUSDG_LIQ_PROTOCOL_FEE,
      rateStrategyParams: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: syrupUSDG_OPTIMAL_USAGE_RATIO,
        baseVariableBorrowRate: syrupUSDG_BASE_VARIABLE_BORROW_RATE,
        variableRateSlope1: syrupUSDG_VARIABLE_RATE_SLOPE_1,
        variableRateSlope2: syrupUSDG_VARIABLE_RATE_SLOPE_2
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

    address[] memory collateralAssets_SyrupUSDG__USDCn_USDT_GHO_USDG = new address[](1);
    address[] memory borrowableAssets_SyrupUSDG__USDCn_USDT_GHO_USDG = new address[](4);

    collateralAssets_SyrupUSDG__USDCn_USDT_GHO_USDG[0] = syrupUSDG;
    borrowableAssets_SyrupUSDG__USDCn_USDT_GHO_USDG[0] = AaveV3ArbitrumAssets.USDCn_UNDERLYING;
    borrowableAssets_SyrupUSDG__USDCn_USDT_GHO_USDG[1] = AaveV3ArbitrumAssets.USDT_UNDERLYING;
    borrowableAssets_SyrupUSDG__USDCn_USDT_GHO_USDG[2] = AaveV3ArbitrumAssets.GHO_UNDERLYING;
    borrowableAssets_SyrupUSDG__USDCn_USDT_GHO_USDG[3] = USDG;

    eModeCreations[0] = IAaveV3ConfigEngine.EModeCategoryCreation({
      ltv: EMODE_LTV,
      liqThreshold: EMODE_LIQ_THRESHOLD,
      liqBonus: EMODE_LIQ_BONUS,
      label: EMODE_LABEL,
      isolated: false,
      collaterals: collateralAssets_SyrupUSDG__USDCn_USDT_GHO_USDG,
      borrowables: borrowableAssets_SyrupUSDG__USDCn_USDT_GHO_USDG
    });

    return eModeCreations;
  }
}
