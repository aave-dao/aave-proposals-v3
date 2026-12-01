// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {AaveV3EthereumLidoAssets} from 'aave-address-book/AaveV3EthereumLido.sol';
import {AaveV4EthereumGetters} from 'aave-address-book/AaveV4Ethereum.sol';
import {IPool} from 'aave-address-book/AaveV3.sol';

import 'forge-std/Test.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {CAPOUpdateBaseTest} from 'src/helpers/capo/CAPOUpdateBaseTest.sol';
import {IPriceCapAdapter} from 'src/interfaces/IPriceCapAdapter.sol';
import {AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130} from './AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol';
import {AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130} from './AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol';

/**
 * @dev Test for AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130
 * Ethereum Core shares the tETH CAPO adapter with the Lido (Prime) market,
 * so the AaveV3EthereumLido payload updates it for both markets.
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol -vv
 */
contract AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130_Test is
  ProtocolV3TestBase,
  CAPOUpdateBaseTest
{
  AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26527597);
    proposal = new AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130();
  }

  function _executePayload() internal override {
    GovV3Helpers.executePayload(vm, address(proposal));
  }

  function _network() internal pure override returns (string memory) {
    return 'mainnet';
  }

  function _reportPrefix() internal pure override returns (string memory) {
    return 'AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130';
  }

  function _pool() internal pure override returns (IPool) {
    return AaveV3Ethereum.POOL;
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130',
      AaveV3Ethereum.POOL,
      address(proposal)
    );
  }

  function test_addressBookOraclesMatchLive() public view {
    _assertAddressBookOracleMatchesLive(
      AaveV3EthereumAssets.cbETH_UNDERLYING,
      AaveV3EthereumAssets.cbETH_ORACLE
    );
    _assertAddressBookOracleMatchesLive(
      AaveV3EthereumAssets.osETH_UNDERLYING,
      AaveV3EthereumAssets.osETH_ORACLE
    );
    _assertAddressBookOracleMatchesLive(
      AaveV3EthereumAssets.rETH_UNDERLYING,
      AaveV3EthereumAssets.rETH_ORACLE
    );
    _assertAddressBookOracleMatchesLive(
      AaveV3EthereumAssets.sUSDe_UNDERLYING,
      AaveV3EthereumAssets.sUSDe_ORACLE
    );
    _assertAddressBookOracleMatchesLive(
      AaveV3EthereumAssets.syrupUSDT_UNDERLYING,
      AaveV3EthereumAssets.syrupUSDT_ORACLE
    );
    _assertAddressBookOracleMatchesLive(
      AaveV3EthereumAssets.weETH_UNDERLYING,
      AaveV3EthereumAssets.weETH_ORACLE
    );
    _assertAddressBookOracleMatchesLive(
      AaveV3EthereumAssets.wstETH_UNDERLYING,
      AaveV3EthereumAssets.wstETH_ORACLE
    );
  }

  function test_postExecution_cbETH() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'cbETH',
        adapter: AaveV3EthereumAssets.cbETH_ORACLE,
        expectedSnapshotRatio: proposal.cbETH_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.cbETH_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3EthereumAssets.cbETH_ORACLE)
      })
    );
  }

  function test_postExecution_osETH() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'osETH',
        adapter: AaveV3EthereumAssets.osETH_ORACLE,
        expectedSnapshotRatio: proposal.osETH_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.osETH_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3EthereumAssets.osETH_ORACLE)
      })
    );
  }

  function test_postExecution_rETH() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'rETH',
        adapter: AaveV3EthereumAssets.rETH_ORACLE,
        expectedSnapshotRatio: proposal.rETH_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.rETH_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3EthereumAssets.rETH_ORACLE)
      })
    );
  }

  function test_postExecution_sUSDe() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'sUSDe',
        adapter: AaveV3EthereumAssets.sUSDe_ORACLE,
        expectedSnapshotRatio: proposal.sUSDe_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.sUSDe_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3EthereumAssets.sUSDe_ORACLE)
      })
    );
  }

  function test_postExecution_syrupUSDT() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'syrupUSDT',
        adapter: AaveV3EthereumAssets.syrupUSDT_ORACLE,
        expectedSnapshotRatio: proposal.syrupUSDT_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.syrupUSDT_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3EthereumAssets.syrupUSDT_ORACLE)
      })
    );
  }

  function test_postExecution_weETH() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'weETH',
        adapter: AaveV3EthereumAssets.weETH_ORACLE,
        expectedSnapshotRatio: proposal.weETH_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.weETH_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3EthereumAssets.weETH_ORACLE)
      })
    );
  }

  function test_postExecution_wstETH() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'wstETH',
        adapter: AaveV3EthereumAssets.wstETH_ORACLE,
        expectedSnapshotRatio: proposal.wstETH_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.wstETH_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3EthereumAssets.wstETH_ORACLE)
      })
    );
  }

  function test_snapshotAnchored_cbETH() public {
    _runSnapshotAnchoredTest(
      AaveV3EthereumAssets.cbETH_ORACLE,
      proposal.cbETH_SNAPSHOT_RATIO(),
      proposal.cbETH_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_snapshotAnchored_osETH() public {
    _runSnapshotAnchoredTest(
      AaveV3EthereumAssets.osETH_ORACLE,
      proposal.osETH_SNAPSHOT_RATIO(),
      proposal.osETH_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_snapshotAnchored_rETH() public {
    _runSnapshotAnchoredTest(
      AaveV3EthereumAssets.rETH_ORACLE,
      proposal.rETH_SNAPSHOT_RATIO(),
      proposal.rETH_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_snapshotAnchored_sUSDe() public {
    _runSnapshotAnchoredTest(
      AaveV3EthereumAssets.sUSDe_ORACLE,
      proposal.sUSDe_SNAPSHOT_RATIO(),
      proposal.sUSDe_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_snapshotAnchored_syrupUSDT() public {
    _runSnapshotAnchoredTest(
      AaveV3EthereumAssets.syrupUSDT_ORACLE,
      proposal.syrupUSDT_SNAPSHOT_RATIO(),
      proposal.syrupUSDT_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_snapshotAnchored_weETH() public {
    _runSnapshotAnchoredTest(
      AaveV3EthereumAssets.weETH_ORACLE,
      proposal.weETH_SNAPSHOT_RATIO(),
      proposal.weETH_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_snapshotAnchored_wstETH() public {
    _runSnapshotAnchoredTest(
      AaveV3EthereumAssets.wstETH_ORACLE,
      proposal.wstETH_SNAPSHOT_RATIO(),
      proposal.wstETH_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_retrospective_cbETH() public {
    _runRetrospective(AaveV3EthereumAssets.cbETH_ORACLE, 'cbETH');
  }

  function test_retrospective_osETH() public {
    _runRetrospective(AaveV3EthereumAssets.osETH_ORACLE, 'osETH');
  }

  function test_retrospective_rETH() public {
    _runRetrospective(AaveV3EthereumAssets.rETH_ORACLE, 'rETH');
  }

  function test_retrospective_sUSDe() public {
    _runRetrospective(AaveV3EthereumAssets.sUSDe_ORACLE, 'sUSDe');
  }

  function test_retrospective_syrupUSDT() public {
    _runRetrospective(AaveV3EthereumAssets.syrupUSDT_ORACLE, 'syrupUSDT');
  }

  function test_retrospective_weETH() public {
    _runRetrospective(AaveV3EthereumAssets.weETH_ORACLE, 'weETH');
  }

  function test_retrospective_wstETH() public {
    _runRetrospective(AaveV3EthereumAssets.wstETH_ORACLE, 'wstETH');
  }

  function test_priceApproxEq_cbETH() public view {
    _assertOraclePriceApproxEq(
      AaveV3EthereumAssets.cbETH_UNDERLYING,
      1900e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_priceApproxEq_osETH() public view {
    _assertOraclePriceApproxEq(
      AaveV3EthereumAssets.osETH_UNDERLYING,
      1798e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_priceApproxEq_rETH() public view {
    _assertOraclePriceApproxEq(
      AaveV3EthereumAssets.rETH_UNDERLYING,
      1952e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_priceApproxEq_sUSDe() public view {
    _assertOraclePriceApproxEq(
      AaveV3EthereumAssets.sUSDe_UNDERLYING,
      1.26e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_priceApproxEq_syrupUSDT() public view {
    _assertOraclePriceApproxEq(
      AaveV3EthereumAssets.syrupUSDT_UNDERLYING,
      1.154e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_priceApproxEq_weETH() public view {
    _assertOraclePriceApproxEq(
      AaveV3EthereumAssets.weETH_UNDERLYING,
      1840e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_priceApproxEq_wstETH() public view {
    _assertOraclePriceApproxEq(
      AaveV3EthereumAssets.wstETH_UNDERLYING,
      2074e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_supplyBorrowNearLtv_wstETH_USDC() public {
    _runSupplyBorrowNearLtv({
      collateralAsset: AaveV3EthereumAssets.wstETH_UNDERLYING,
      collateralAmount: 100 ether,
      debtAsset: AaveV3EthereumAssets.USDC_UNDERLYING
    });
  }

  function test_supplyBorrowNearLtv_weETH_USDC() public {
    _runSupplyBorrowNearLtv({
      collateralAsset: AaveV3EthereumAssets.weETH_UNDERLYING,
      collateralAmount: 100 ether,
      debtAsset: AaveV3EthereumAssets.USDC_UNDERLYING
    });
  }

  function test_sharedAdapterUpdatedByPrimePayload() public {
    assertEq(
      AaveV3Ethereum.ORACLE.getSourceOfAsset(AaveV3EthereumAssets.tETH_UNDERLYING),
      AaveV3EthereumLidoAssets.tETH_ORACLE,
      'core tETH does not use the prime CAPO adapter'
    );

    AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 primePayload = new AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130();
    GovV3Helpers.executePayload(vm, address(primePayload));

    IPriceCapAdapter tETHAdapter = IPriceCapAdapter(AaveV3EthereumLidoAssets.tETH_ORACLE);
    assertEq(tETHAdapter.getSnapshotRatio(), primePayload.tETH_SNAPSHOT_RATIO());
    assertEq(tETHAdapter.getSnapshotTimestamp(), primePayload.tETH_SNAPSHOT_TIMESTAMP());
  }

  function test_v4SpokePricesUnchanged() public {
    address[] memory adapters = new address[](3);
    adapters[0] = AaveV3EthereumAssets.wstETH_ORACLE;
    adapters[1] = AaveV3EthereumAssets.weETH_ORACLE;
    adapters[2] = AaveV3EthereumAssets.sUSDe_ORACLE;

    _assertV4SpokePricesUnchanged(AaveV4EthereumGetters.getAllSpokes(), adapters);
  }
}
