// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3EthereumLido, AaveV3EthereumLidoAssets} from 'aave-address-book/AaveV3EthereumLido.sol';
import {AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {IPool} from 'aave-address-book/AaveV3.sol';

import 'forge-std/Test.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {CAPOUpdateBaseTest} from 'src/helpers/capo/CAPOUpdateBaseTest.sol';
import {IPriceCapAdapter} from 'src/interfaces/IPriceCapAdapter.sol';
import {AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130} from './AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol';
import {AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130} from './AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol';

/**
 * @dev Test for AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130
 * The Lido (Prime) market shares the wstETH and sUSDe CAPO adapters with Ethereum Core,
 * so the AaveV3Ethereum payload updates them for both markets.
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol -vv
 */
contract AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130_Test is
  ProtocolV3TestBase,
  CAPOUpdateBaseTest
{
  AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26527597);
    proposal = new AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130();
  }

  function _executePayload() internal override {
    GovV3Helpers.executePayload(vm, address(proposal));
  }

  function _network() internal pure override returns (string memory) {
    return 'mainnet';
  }

  function _reportPrefix() internal pure override returns (string memory) {
    return 'AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130';
  }

  function _pool() internal pure override returns (IPool) {
    return AaveV3EthereumLido.POOL;
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3EthereumLido_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130',
      AaveV3EthereumLido.POOL,
      address(proposal)
    );
  }

  function test_addressBookOraclesMatchLive() public view {
    _assertAddressBookOracleMatchesLive(
      AaveV3EthereumLidoAssets.tETH_UNDERLYING,
      AaveV3EthereumLidoAssets.tETH_ORACLE
    );
  }

  function test_postExecution_tETH() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'tETH',
        adapter: AaveV3EthereumLidoAssets.tETH_ORACLE,
        expectedSnapshotRatio: proposal.tETH_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.tETH_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3EthereumLidoAssets.tETH_ORACLE)
      })
    );
  }

  function test_snapshotAnchored_tETH() public {
    _runSnapshotAnchoredTest(
      AaveV3EthereumLidoAssets.tETH_ORACLE,
      proposal.tETH_SNAPSHOT_RATIO(),
      proposal.tETH_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_retrospective_tETH() public {
    _runRetrospective(AaveV3EthereumLidoAssets.tETH_ORACLE, 'tETH');
  }

  function test_priceApproxEq_tETH() public view {
    _assertOraclePriceApproxEq(
      AaveV3EthereumLidoAssets.tETH_UNDERLYING,
      2091e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_sharedAdaptersUpdatedByCorePayload() public {
    assertEq(
      AaveV3EthereumLido.ORACLE.getSourceOfAsset(AaveV3EthereumLidoAssets.wstETH_UNDERLYING),
      AaveV3EthereumAssets.wstETH_ORACLE,
      'prime wstETH does not use the core CAPO adapter'
    );
    assertEq(
      AaveV3EthereumLido.ORACLE.getSourceOfAsset(AaveV3EthereumLidoAssets.sUSDe_UNDERLYING),
      AaveV3EthereumAssets.sUSDe_ORACLE,
      'prime sUSDe does not use the core CAPO adapter'
    );

    AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 corePayload = new AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130();
    GovV3Helpers.executePayload(vm, address(corePayload));

    IPriceCapAdapter wstETHAdapter = IPriceCapAdapter(AaveV3EthereumAssets.wstETH_ORACLE);
    assertEq(wstETHAdapter.getSnapshotRatio(), corePayload.wstETH_SNAPSHOT_RATIO());
    assertEq(wstETHAdapter.getSnapshotTimestamp(), corePayload.wstETH_SNAPSHOT_TIMESTAMP());

    IPriceCapAdapter sUSDeAdapter = IPriceCapAdapter(AaveV3EthereumAssets.sUSDe_ORACLE);
    assertEq(sUSDeAdapter.getSnapshotRatio(), corePayload.sUSDe_SNAPSHOT_RATIO());
    assertEq(sUSDeAdapter.getSnapshotTimestamp(), corePayload.sUSDe_SNAPSHOT_TIMESTAMP());
  }

  /**
   * @dev The tETH adapter uses the wstETH adapter as its base feed, and the Core payload updates wstETH.
   */
  function test_tETHPriceUnchangedAfterCoreAndPrimePayloads() public {
    IPriceCapAdapter tETHAdapter = IPriceCapAdapter(AaveV3EthereumLidoAssets.tETH_ORACLE);
    IPriceCapAdapter wstETHAdapter = IPriceCapAdapter(AaveV3EthereumAssets.wstETH_ORACLE);
    assertEq(
      address(tETHAdapter.BASE_TO_USD_AGGREGATOR()),
      address(wstETHAdapter),
      'tETH base feed is not the wstETH CAPO adapter'
    );
    int256 priceBefore = tETHAdapter.latestAnswer();

    AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 corePayload = new AaveV3Ethereum_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130();
    GovV3Helpers.executePayload(vm, address(corePayload));
    _executePayload();

    assertFalse(wstETHAdapter.isCapped(), 'wstETH capped after both payloads');
    assertFalse(tETHAdapter.isCapped(), 'tETH capped after both payloads');
    assertEq(tETHAdapter.latestAnswer(), priceBefore, 'tETH price changed after both payloads');
  }
}
