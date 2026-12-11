// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {AaveV3Arbitrum} from 'aave-address-book/AaveV3Arbitrum.sol';
import {GovernanceV3Arbitrum} from 'aave-address-book/GovernanceV3Arbitrum.sol';
import {ChainlinkArbitrum} from 'aave-address-book/ChainlinkArbitrum.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {Math} from 'openzeppelin-contracts/contracts/utils/math/Math.sol';
import {IDefaultInterestRateStrategyV2} from 'aave-v3-origin/contracts/interfaces/IDefaultInterestRateStrategyV2.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ExpectedListing} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008} from './AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008.sol';
import {ICapsRangeValidationModule} from '../interfaces/ICapsRangeValidationModule.sol';
import {IAgentHub} from '../interfaces/chaos-agents/IAgentHub.sol';
import {ReserveConfiguration} from 'aave-v3-origin/contracts/protocol/libraries/configuration/ReserveConfiguration.sol';
import {DataTypes} from 'aave-v3-origin/contracts/protocol/libraries/types/DataTypes.sol';
import {MiscArbitrum} from 'aave-address-book/MiscArbitrum.sol';
import {IPriceCapAdapterStable} from '../interfaces/IPriceCapAdapterStable.sol';

/**
 * @dev Test for AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261008_AaveV3Arbitrum_AaveV3ArbitrumUSDGListing/AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008.t.sol -vv
 */
contract AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008_Test is ProtocolV3TestBase {
  using ReserveConfiguration for DataTypes.ReserveConfigurationMap;

  // the cut agent that the LlamaGuard Caps activation registered
  uint256 internal constant CUT_AGENT_ID = 4;
  // MIN_HEADROOM_DIVISOR of the caps module: the buffer is at least maxHeadroom / 25
  uint256 internal constant MIN_HEADROOM_DIVISOR = 25;

  AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('arbitrum'), 531387059);
    proposal = new AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Arbitrum_AaveV3ArbitrumUSDGListing_20261008',
      AaveV3Arbitrum.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Arbitrum.POOL, address(proposal), updatedAssets);
  }

  function test_dustBinHasUSDGFunds() public {
    assertGe(
      IERC20(proposal.USDG()).balanceOf(GovernanceV3Arbitrum.EXECUTOR_LVL_1),
      proposal.USDG_SEED_AMOUNT(),
      'executor should hold the seed amount before execution'
    );
    GovV3Helpers.executePayload(vm, address(proposal));
    address aTokenAddress = AaveV3Arbitrum.POOL.getReserveAToken(proposal.USDG());
    assertEq(
      IERC20(aTokenAddress).balanceOf(address(AaveV3Arbitrum.DUST_BIN)),
      proposal.USDG_SEED_AMOUNT(),
      'dust bin should hold the seeded aUSDG amount'
    );
  }

  function test_capsOnboarding() public {
    ICapsRangeValidationModule.KeyState memory state = _usdgKeyState();
    assertEq(state.maxCap, 27_000_000, 'the caps activation should hold the USDG entry');
    assertEq(state.onboardingUntil, 0, 'no onboarding before the listing');
    GovV3Helpers.executePayload(vm, address(proposal));

    state = _usdgKeyState();
    assertEq(state.onboardingUntil, block.timestamp + 21 days, 'onboarding should run 21 days');
    assertEq(state.listingCap, 27_000_000, 'listing cap should be the listed borrow cap');
    assertEq(state.maxCap, 27_000_000, 'the listing should not change the max cap');
  }

  /// @dev The Risk Council can remove the USDG entry before the listing. setOnboarding then reverts, so the listing must not call it.
  function test_noOnboardingWithoutCapsEntry() public {
    ICapsRangeValidationModule rvm = ICapsRangeValidationModule(
      MiscArbitrum.LLAMARISK_CAPS_RANGE_VALIDATION_MODULE
    );
    ICapsRangeValidationModule.RateLimitConfig memory noEntry;
    address usdg = proposal.USDG();
    vm.prank(rvm.riskCouncil());
    rvm.setRateLimitConfig(usdg, ICapsRangeValidationModule.CapKind.BORROW, noEntry);
    assertEq(_usdgKeyState().maxCap, 0, 'USDG entry should be removed');

    GovV3Helpers.executePayload(vm, address(proposal));

    assertEq(_usdgBorrowCap(), 27_000_000, 'listing should execute without a caps entry');
    assertEq(_usdgKeyState().onboardingUntil, 0, 'no onboarding without a caps entry');
  }

  /// @dev Cuts skip USDG while it onboards. After that, the cut lowers the borrow cap to the debt (0 on the fork) plus one buffer.
  function test_cutWaitsForOnboardingEnd() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    _executeCutIfDue();
    assertEq(_usdgBorrowCap(), 27_000_000, 'cut lowered the USDG listing borrow cap');

    vm.warp(_usdgKeyState().onboardingUntil - 1);
    _executeCutIfDue();
    assertEq(_usdgBorrowCap(), 27_000_000, 'cap changed before the onboarding ends');

    vm.warp(block.timestamp + 1);
    assertTrue(_executeCutIfDue(), 'no cut due after the onboarding ends');
    assertEq(
      IERC20(AaveV3Arbitrum.POOL.getReserveVariableDebtToken(proposal.USDG())).totalSupply(),
      0,
      'USDG has no debt on the fork'
    );
    // with no debt the cut sets the cap to the minimum buffer: ceil(14_999_692 / 25) = 599_988
    assertEq(
      _usdgBorrowCap(),
      Math.ceilDiv(_usdgKeyState().maxHeadroom, MIN_HEADROOM_DIVISOR),
      'cap should be the minimum buffer'
    );
  }

  function _executeCutIfDue() internal returns (bool) {
    uint256[] memory ids = new uint256[](1);
    ids[0] = CUT_AGENT_ID;
    IAgentHub hub = IAgentHub(MiscArbitrum.AGENT_HUB);
    (bool shouldExecute, IAgentHub.ActionData[] memory actions) = hub.check(ids);
    if (shouldExecute) {
      vm.prank(MiscArbitrum.LLAMARISK_CAPS_RISK_ORACLE_ROUTER);
      hub.execute(actions);
      return true;
    }
    return false;
  }

  function _usdgBorrowCap() internal view returns (uint256) {
    return AaveV3Arbitrum.POOL.getConfiguration(proposal.USDG()).getBorrowCap();
  }

  function _usdgKeyState() internal view returns (ICapsRangeValidationModule.KeyState memory) {
    return
      ICapsRangeValidationModule(MiscArbitrum.LLAMARISK_CAPS_RANGE_VALIDATION_MODULE).getKeyState(
        proposal.USDG(),
        ICapsRangeValidationModule.CapKind.BORROW
      );
  }

  function test_priceFeed() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    address adapter = 0xf6bDD632625425cE368Bb19Af5A01C3C0344EB1D;
    _validateAssetSourceOnOracle(AaveV3Arbitrum.POOL_ADDRESSES_PROVIDER, proposal.USDG(), adapter);

    uint256 price = AaveV3Arbitrum.ORACLE.getAssetPrice(proposal.USDG());
    assertGt(price, 0.95e8, 'USDG price should trade near 1 USD');
    assertLt(price, 1.05e8, 'USDG price should trade near 1 USD');

    assertEq(IPriceCapAdapterStable(adapter).getPriceCap(), 1.04e8, 'price cap should be 1.04 USD');
    assertEq(
      IPriceCapAdapterStable(adapter).ASSET_TO_USD_AGGREGATOR(),
      ChainlinkArbitrum.USDG__USD,
      'underlying aggregator should be the USDG / USD feed'
    );
  }

  function test_rates() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    _validateInterestRateStrategy(
      proposal.USDG(),
      AaveV3Arbitrum.POOL.getReserveData(proposal.USDG()).interestRateStrategyAddress,
      AaveV3Arbitrum.POOL.RESERVE_INTEREST_RATE_STRATEGY(),
      IDefaultInterestRateStrategyV2.InterestRateDataRay({
        optimalUsageRatio: 0.9e27,
        baseVariableBorrowRate: 0,
        variableRateSlope1: 0.045e27,
        variableRateSlope2: 0.3e27
      })
    );
  }

  function test_liquidationProtocolFee() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    assertEq(
      AaveV3Arbitrum.AAVE_PROTOCOL_DATA_PROVIDER.getLiquidationProtocolFee(proposal.USDG()),
      10_00,
      'liquidation protocol fee should be 10%'
    );
  }

  function _expectedListings() internal pure override returns (ExpectedListing[] memory listings) {
    listings = new ExpectedListing[](1);

    listings[0] = ExpectedListing({
      listing: IAaveV3ConfigEngine.Listing({
        asset: 0x004B506865409877C9fA29bfb1ebA929984B9bbC,
        assetSymbol: 'USDG',
        priceFeed: 0xf6bDD632625425cE368Bb19Af5A01C3C0344EB1D,
        enabledToBorrow: EngineFlags.ENABLED,
        flashloanable: EngineFlags.ENABLED,
        ltv: 0,
        liqThreshold: 0,
        liqBonus: 0,
        reserveFactor: 10_00,
        supplyCap: 30_000_000,
        borrowCap: 27_000_000,
        liqProtocolFee: 10_00,
        rateStrategyParams: IAaveV3ConfigEngine.InterestRateInputData({
          optimalUsageRatio: 90_00,
          baseVariableBorrowRate: 0,
          variableRateSlope1: 4_50,
          variableRateSlope2: 30_00
        })
      }),
      decimals: 6
    });
  }
}
