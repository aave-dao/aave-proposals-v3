// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Mantle, AaveV3MantleAssets} from 'aave-address-book/AaveV3Mantle.sol';
import {IPool} from 'aave-address-book/AaveV3.sol';

import 'forge-std/Test.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {CAPOUpdateBaseTest} from 'src/helpers/capo/CAPOUpdateBaseTest.sol';
import {AaveV3Mantle_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130} from './AaveV3Mantle_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol';

/**
 * @dev Test for AaveV3Mantle_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Mantle_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol -vv
 */
contract AaveV3Mantle_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130_Test is
  ProtocolV3TestBase,
  CAPOUpdateBaseTest
{
  AaveV3Mantle_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mantle'), 103952727);
    proposal = new AaveV3Mantle_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130();
  }

  function _executePayload() internal override {
    GovV3Helpers.executePayload(vm, address(proposal));
  }

  function _network() internal pure override returns (string memory) {
    return 'mantle';
  }

  function _reportPrefix() internal pure override returns (string memory) {
    return 'AaveV3Mantle_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130';
  }

  function _pool() internal pure override returns (IPool) {
    return AaveV3Mantle.POOL;
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Mantle_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130',
      AaveV3Mantle.POOL,
      address(proposal)
    );
  }

  function test_addressBookOraclesMatchLive() public view {
    _assertAddressBookOracleMatchesLive(
      AaveV3MantleAssets.sUSDe_UNDERLYING,
      AaveV3MantleAssets.sUSDe_ORACLE
    );
    _assertAddressBookOracleMatchesLive(
      AaveV3MantleAssets.syrupUSDT_UNDERLYING,
      AaveV3MantleAssets.syrupUSDT_ORACLE
    );
  }

  function test_postExecution_sUSDe() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'sUSDe',
        adapter: AaveV3MantleAssets.sUSDe_ORACLE,
        expectedSnapshotRatio: proposal.sUSDe_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.sUSDe_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3MantleAssets.sUSDe_ORACLE)
      })
    );
  }

  function test_postExecution_syrupUSDT() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'syrupUSDT',
        adapter: AaveV3MantleAssets.syrupUSDT_ORACLE,
        expectedSnapshotRatio: proposal.syrupUSDT_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.syrupUSDT_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3MantleAssets.syrupUSDT_ORACLE)
      })
    );
  }

  function test_snapshotAnchored_sUSDe() public {
    _runSnapshotAnchoredTest(
      AaveV3MantleAssets.sUSDe_ORACLE,
      proposal.sUSDe_SNAPSHOT_RATIO(),
      proposal.sUSDe_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_snapshotAnchored_syrupUSDT() public {
    _runSnapshotAnchoredTest(
      AaveV3MantleAssets.syrupUSDT_ORACLE,
      proposal.syrupUSDT_SNAPSHOT_RATIO(),
      proposal.syrupUSDT_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_retrospective_sUSDe() public {
    _runRetrospective(AaveV3MantleAssets.sUSDe_ORACLE, 'sUSDe');
  }

  function test_retrospective_syrupUSDT() public {
    _runRetrospective(AaveV3MantleAssets.syrupUSDT_ORACLE, 'syrupUSDT');
  }

  function test_priceApproxEq_sUSDe() public view {
    _assertOraclePriceApproxEq(
      AaveV3MantleAssets.sUSDe_UNDERLYING,
      1.26e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_priceApproxEq_syrupUSDT() public view {
    _assertOraclePriceApproxEq(
      AaveV3MantleAssets.syrupUSDT_UNDERLYING,
      1.154e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }
}
