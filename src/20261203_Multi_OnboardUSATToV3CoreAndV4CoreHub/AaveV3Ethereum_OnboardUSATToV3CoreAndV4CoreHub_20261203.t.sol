// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IERC20Metadata} from 'openzeppelin-contracts/contracts/token/ERC20/extensions/IERC20Metadata.sol';
import {IDefaultInterestRateStrategyV2} from 'aave-v3-origin/contracts/interfaces/IDefaultInterestRateStrategyV2.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig, ExpectedListing} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203} from './AaveV3Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203.sol';

/**
 * @dev Test for AaveV3Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261203_Multi_OnboardUSATToV3CoreAndV4CoreHub/AaveV3Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203.t.sol -vv
 */
contract AaveV3Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203_Test is ProtocolV3TestBase {
  AaveV3Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26550328);
    proposal = new AaveV3Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203',
      AaveV3Ethereum.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Ethereum.POOL, address(proposal), updatedAssets);
  }

  function test_preState() public view {
    address[] memory reserves = AaveV3Ethereum.POOL.getReservesList();
    for (uint256 i; i < reserves.length; ++i) {
      assertNotEq(reserves[i], proposal.USAT(), 'reserve already listed');
    }
  }

  function test_dustBinHasUSATFunds() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    address aTokenAddress = AaveV3Ethereum.POOL.getReserveAToken(proposal.USAT());
    assertApproxEqAbs(
      IERC20(aTokenAddress).balanceOf(address(AaveV3Ethereum.DUST_BIN)),
      100e6,
      1,
      'dust bin balance mismatch'
    );
    assertEq(proposal.USAT_SEED_AMOUNT(), 100e6, 'seed amount mismatch');
  }

  function test_USATPriceFeed() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    assertEq(
      AaveV3Ethereum.ORACLE.getSourceOfAsset(proposal.USAT()),
      proposal.USAT_PRICE_FEED(),
      'price source mismatch'
    );
    assertEq(proposal.USAT_PRICE_FEED(), AaveV3EthereumAssets.USDtb_ORACLE, 'price feed mismatch');
    assertEq(AaveV3Ethereum.ORACLE.getAssetPrice(proposal.USAT()), 1e8, 'price mismatch');
  }

  function test_rates() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    _validateInterestRateStrategy(
      proposal.USAT(),
      AaveV3Ethereum.POOL.getReserveData(proposal.USAT()).interestRateStrategyAddress,
      AaveV3Ethereum.POOL.RESERVE_INTEREST_RATE_STRATEGY(),
      IDefaultInterestRateStrategyV2.InterestRateDataRay({
        optimalUsageRatio: 0.9e27,
        baseVariableBorrowRate: 0,
        variableRateSlope1: 0.044e27,
        variableRateSlope2: 0.2e27
      })
    );
  }

  function test_liquidationProtocolFee() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    assertEq(
      AaveV3Ethereum.AAVE_PROTOCOL_DATA_PROVIDER.getLiquidationProtocolFee(proposal.USAT()),
      0,
      'liquidation protocol fee mismatch'
    );
  }

  function test_liquidationBonus() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    (, , , uint256 liquidationBonus, , , , , , ) = AaveV3Ethereum
      .AAVE_PROTOCOL_DATA_PROVIDER
      .getReserveConfigurationData(proposal.USAT());
    assertEq(liquidationBonus, 0, 'liquidation bonus mismatch');
  }

  function test_tokenNames() public {
    GovV3Helpers.executePayload(vm, address(proposal));
    IERC20Metadata aToken = IERC20Metadata(AaveV3Ethereum.POOL.getReserveAToken(proposal.USAT()));
    IERC20Metadata vToken = IERC20Metadata(
      AaveV3Ethereum.POOL.getReserveVariableDebtToken(proposal.USAT())
    );
    assertEq(aToken.name(), 'Aave Ethereum USAT', 'aToken name mismatch');
    assertEq(aToken.symbol(), 'aEthUSAT', 'aToken symbol mismatch');
    assertEq(
      vToken.name(),
      'Aave Ethereum Variable Debt USAT',
      'variable debt token name mismatch'
    );
    assertEq(vToken.symbol(), 'variableDebtEthUSAT', 'variable debt token symbol mismatch');
  }

  function _expectedListings() internal pure override returns (ExpectedListing[] memory listings) {
    listings = new ExpectedListing[](1);

    listings[0] = ExpectedListing({
      listing: IAaveV3ConfigEngine.Listing({
        asset: 0x07041776f5007ACa2A54844F50503a18A72A8b68,
        assetSymbol: 'USAT',
        priceFeed: AaveV3EthereumAssets.USDtb_ORACLE,
        enabledToBorrow: EngineFlags.ENABLED,
        flashloanable: EngineFlags.DISABLED,
        ltv: 0,
        liqThreshold: 0,
        liqBonus: 0,
        reserveFactor: 10_00,
        supplyCap: 20_000_000,
        borrowCap: 18_000_000,
        liqProtocolFee: 0,
        rateStrategyParams: IAaveV3ConfigEngine.InterestRateInputData({
          optimalUsageRatio: 90_00,
          baseVariableBorrowRate: 0,
          variableRateSlope1: 4_40,
          variableRateSlope2: 20_00
        })
      }),
      decimals: 6
    });
  }
}
