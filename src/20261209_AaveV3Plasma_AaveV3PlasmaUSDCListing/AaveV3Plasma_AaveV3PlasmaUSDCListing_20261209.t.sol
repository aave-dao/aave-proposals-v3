// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {AaveV3Plasma, AaveV3PlasmaAssets, AaveV3PlasmaEModes} from 'aave-address-book/AaveV3Plasma.sol';
import {GovernanceV3Plasma} from 'aave-address-book/GovernanceV3Plasma.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IDefaultInterestRateStrategyV2} from 'aave-v3-origin/contracts/interfaces/IDefaultInterestRateStrategyV2.sol';
import {DataTypes} from 'aave-v3-origin/contracts/protocol/libraries/types/DataTypes.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ExpectedListing} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Plasma_AaveV3PlasmaUSDCListing_20261209} from './AaveV3Plasma_AaveV3PlasmaUSDCListing_20261209.sol';
import {IPriceCapAdapterStable} from '../interfaces/IPriceCapAdapterStable.sol';

/**
 * @dev Test for AaveV3Plasma_AaveV3PlasmaUSDCListing_20261209
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261209_AaveV3Plasma_AaveV3PlasmaUSDCListing/AaveV3Plasma_AaveV3PlasmaUSDCListing_20261209.t.sol -vv
 */
contract AaveV3Plasma_AaveV3PlasmaUSDCListing_20261209_Test is ProtocolV3TestBase {
  AaveV3Plasma_AaveV3PlasmaUSDCListing_20261209 internal proposal;

  // https://plasmascan.to/address/0xe3D6f313aeebC2d4ff780C2850f5cA95c85fAFA4
  address internal constant USDC_USD_FEED = 0xe3D6f313aeebC2d4ff780C2850f5cA95c85fAFA4;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('plasma'), 40049272);
    proposal = new AaveV3Plasma_AaveV3PlasmaUSDCListing_20261209();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Plasma_AaveV3PlasmaUSDCListing_20261209',
      AaveV3Plasma.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Plasma.POOL, address(proposal), updatedAssets);
  }

  function test_dustBinHasUSDCFunds() public {
    assertGe(
      IERC20(proposal.USDC()).balanceOf(GovernanceV3Plasma.EXECUTOR_LVL_1),
      proposal.USDC_SEED_AMOUNT(),
      'executor should hold the seed amount before execution'
    );
    GovV3Helpers.executePayload(vm, address(proposal));
    address aTokenAddress = AaveV3Plasma.POOL.getReserveAToken(proposal.USDC());
    assertEq(
      IERC20(aTokenAddress).balanceOf(address(AaveV3Plasma.DUST_BIN)),
      proposal.USDC_SEED_AMOUNT(),
      'dust bin should hold the seeded aUSDC amount'
    );
  }

  function test_priceFeed() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    address adapter = proposal.USDC_PRICE_FEED();
    _validateAssetSourceOnOracle(AaveV3Plasma.POOL_ADDRESSES_PROVIDER, proposal.USDC(), adapter);

    uint256 price = AaveV3Plasma.ORACLE.getAssetPrice(proposal.USDC());
    assertGt(price, 0.95e8, 'USDC price should trade near 1 USD');
    assertLt(price, 1.05e8, 'USDC price should trade near 1 USD');

    assertEq(IPriceCapAdapterStable(adapter).getPriceCap(), 1.04e8, 'price cap should be 1.04 USD');
    assertEq(
      IPriceCapAdapterStable(adapter).ASSET_TO_USD_AGGREGATOR(),
      USDC_USD_FEED,
      'underlying aggregator should be the Chainlink USDC / USD feed'
    );
  }

  function test_rates() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    _validateInterestRateStrategy(
      proposal.USDC(),
      AaveV3Plasma.POOL.getReserveData(proposal.USDC()).interestRateStrategyAddress,
      AaveV3Plasma.POOL.RESERVE_INTEREST_RATE_STRATEGY(),
      IDefaultInterestRateStrategyV2.InterestRateDataRay({
        optimalUsageRatio: 0.9e27,
        baseVariableBorrowRate: 0,
        variableRateSlope1: 0.047e27,
        variableRateSlope2: 0.1e27
      })
    );
  }

  function test_liquidationProtocolFee() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    assertEq(
      AaveV3Plasma.AAVE_PROTOCOL_DATA_PROVIDER.getLiquidationProtocolFee(proposal.USDC()),
      10_00,
      'liquidation protocol fee should be 10%'
    );
  }

  function test_usdcBorrowableInStablecoinEModes() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    uint256 usdcReserveId = AaveV3Plasma.POOL.getReserveData(proposal.USDC()).id;

    uint8[8] memory eModeIds = _eModeIds();

    for (uint256 i = 0; i < eModeIds.length; i++) {
      uint128 borrowableBitmap = AaveV3Plasma.POOL.getEModeCategoryBorrowableBitmap(eModeIds[i]);
      uint128 collateralBitmap = AaveV3Plasma.POOL.getEModeCategoryCollateralBitmap(eModeIds[i]);
      assertEq(
        (borrowableBitmap >> usdcReserveId) & 1,
        1,
        'USDC should be borrowable in the stablecoin eMode'
      );
      assertEq(
        (collateralBitmap >> usdcReserveId) & 1,
        0,
        'USDC should not be collateral in the stablecoin eMode'
      );
    }
  }

  function test_eModeCollateralConfigUnchanged() public {
    uint8[8] memory eModeIds = _eModeIds();
    DataTypes.CollateralConfig[8] memory configsBefore;
    for (uint256 i = 0; i < eModeIds.length; i++) {
      configsBefore[i] = AaveV3Plasma.POOL.getEModeCategoryCollateralConfig(eModeIds[i]);
    }

    GovV3Helpers.executePayload(vm, address(proposal));

    for (uint256 i = 0; i < eModeIds.length; i++) {
      DataTypes.CollateralConfig memory configAfter = AaveV3Plasma
        .POOL
        .getEModeCategoryCollateralConfig(eModeIds[i]);
      assertEq(configAfter.ltv, configsBefore[i].ltv, 'eMode LTV should be unchanged');
      assertEq(
        configAfter.liquidationThreshold,
        configsBefore[i].liquidationThreshold,
        'eMode LT should be unchanged'
      );
      assertEq(
        configAfter.liquidationBonus,
        configsBefore[i].liquidationBonus,
        'eMode LB should be unchanged'
      );
    }
  }

  function test_eModeBorrowUsdc() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address user = makeAddr('eModeBorrower');
    address collateral = AaveV3PlasmaAssets.USDe_UNDERLYING;
    uint256 supplyAmount = 1_000e18;
    deal(collateral, user, supplyAmount);

    vm.startPrank(user);
    AaveV3Plasma.POOL.setUserEMode(AaveV3PlasmaEModes.USDe__USDT0);
    IERC20(collateral).approve(address(AaveV3Plasma.POOL), supplyAmount);
    AaveV3Plasma.POOL.supply(collateral, supplyAmount, user, 0);

    uint256 borrowAmount = 50e6;
    AaveV3Plasma.POOL.borrow(proposal.USDC(), borrowAmount, 2, 0, user);

    address vToken = AaveV3Plasma.POOL.getReserveVariableDebtToken(proposal.USDC());
    assertApproxEqAbs(
      IERC20(vToken).balanceOf(user),
      borrowAmount,
      1,
      'borrowed USDC amount mismatch'
    );

    IERC20(proposal.USDC()).approve(address(AaveV3Plasma.POOL), borrowAmount);
    AaveV3Plasma.POOL.repay(proposal.USDC(), borrowAmount, 2, user);
    AaveV3Plasma.POOL.withdraw(collateral, supplyAmount / 2, user);
    vm.stopPrank();
  }

  function test_usdcGivesNoBorrowingPowerInEMode() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address user = makeAddr('usdcSupplier');
    uint256 supplyAmount = 1_000e6;
    deal(proposal.USDC(), user, supplyAmount);

    vm.startPrank(user);
    AaveV3Plasma.POOL.setUserEMode(AaveV3PlasmaEModes.USDe__USDT0);
    IERC20(proposal.USDC()).approve(address(AaveV3Plasma.POOL), supplyAmount);
    AaveV3Plasma.POOL.supply(proposal.USDC(), supplyAmount, user, 0);
    vm.stopPrank();

    (, , uint256 availableBorrowsBase, , uint256 ltv, ) = AaveV3Plasma.POOL.getUserAccountData(
      user
    );
    assertEq(ltv, 0, 'USDC should not count towards the user LTV');
    assertEq(availableBorrowsBase, 0, 'USDC should give no borrowing power');
  }

  function _eModeIds() internal pure returns (uint8[8] memory) {
    return [
      AaveV3PlasmaEModes.USDe__USDT0,
      AaveV3PlasmaEModes.USDe_sUSDe__USDT0_GHO,
      AaveV3PlasmaEModes.weETH__USDT0,
      AaveV3PlasmaEModes.syrupUSDT__USDT0,
      AaveV3PlasmaEModes.WXPL__USDT0,
      AaveV3PlasmaEModes.GHO__USDT0,
      AaveV3PlasmaEModes.syrupUSDT_GHO__USDT0,
      AaveV3PlasmaEModes.sUSDe_PT_sUSDE_22OCT2026__USDT0_USDe_GHO
    ];
  }

  function _expectedListings() internal pure override returns (ExpectedListing[] memory listings) {
    listings = new ExpectedListing[](1);

    listings[0] = ExpectedListing({
      listing: IAaveV3ConfigEngine.Listing({
        asset: 0x2d661C89D812261039AF9764eceaAee884f5F67F,
        assetSymbol: 'USDC',
        priceFeed: 0x4723A2273808d8bA0c9844309ff6deFDb904fE96,
        enabledToBorrow: EngineFlags.ENABLED,
        flashloanable: EngineFlags.ENABLED,
        ltv: 0,
        liqThreshold: 78_00,
        liqBonus: 4_50,
        reserveFactor: 10_00,
        supplyCap: 50_000_000,
        borrowCap: 45_000_000,
        liqProtocolFee: 10_00,
        rateStrategyParams: IAaveV3ConfigEngine.InterestRateInputData({
          optimalUsageRatio: 90_00,
          baseVariableBorrowRate: 0,
          variableRateSlope1: 4_70,
          variableRateSlope2: 10_00
        })
      }),
      decimals: 6
    });
  }
}
