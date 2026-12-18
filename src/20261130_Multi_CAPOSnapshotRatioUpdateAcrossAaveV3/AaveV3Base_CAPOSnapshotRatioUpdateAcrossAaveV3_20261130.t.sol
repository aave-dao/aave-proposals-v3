// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Base, AaveV3BaseAssets} from 'aave-address-book/AaveV3Base.sol';
import {IPool} from 'aave-address-book/AaveV3.sol';

import 'forge-std/Test.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {CAPOUpdateBaseTest} from 'src/helpers/capo/CAPOUpdateBaseTest.sol';
import {AaveV3Base_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130} from './AaveV3Base_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol';

/**
 * @dev Test for AaveV3Base_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Base_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol -vv
 */
contract AaveV3Base_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130_Test is
  ProtocolV3TestBase,
  CAPOUpdateBaseTest
{
  AaveV3Base_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('base'), 64226916);
    proposal = new AaveV3Base_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130();
  }

  function _executePayload() internal override {
    GovV3Helpers.executePayload(vm, address(proposal));
  }

  function _network() internal pure override returns (string memory) {
    return 'base';
  }

  function _reportPrefix() internal pure override returns (string memory) {
    return 'AaveV3Base_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130';
  }

  function _pool() internal pure override returns (IPool) {
    return AaveV3Base.POOL;
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Base_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130',
      AaveV3Base.POOL,
      address(proposal)
    );
  }

  function test_addressBookOraclesMatchLive() public view {
    _assertAddressBookOracleMatchesLive(
      AaveV3BaseAssets.cbETH_UNDERLYING,
      AaveV3BaseAssets.cbETH_ORACLE
    );
    _assertAddressBookOracleMatchesLive(
      AaveV3BaseAssets.weETH_UNDERLYING,
      AaveV3BaseAssets.weETH_ORACLE
    );
    _assertAddressBookOracleMatchesLive(
      AaveV3BaseAssets.wstETH_UNDERLYING,
      AaveV3BaseAssets.wstETH_ORACLE
    );
  }

  function test_postExecution_cbETH() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'cbETH',
        adapter: AaveV3BaseAssets.cbETH_ORACLE,
        expectedSnapshotRatio: proposal.cbETH_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.cbETH_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3BaseAssets.cbETH_ORACLE)
      })
    );
  }

  function test_postExecution_weETH() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'weETH',
        adapter: AaveV3BaseAssets.weETH_ORACLE,
        expectedSnapshotRatio: proposal.weETH_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.weETH_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3BaseAssets.weETH_ORACLE)
      })
    );
  }

  function test_postExecution_wstETH() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'wstETH',
        adapter: AaveV3BaseAssets.wstETH_ORACLE,
        expectedSnapshotRatio: proposal.wstETH_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.wstETH_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3BaseAssets.wstETH_ORACLE)
      })
    );
  }

  function test_snapshotAnchored_cbETH() public {
    _runSnapshotAnchoredTest(
      AaveV3BaseAssets.cbETH_ORACLE,
      proposal.cbETH_SNAPSHOT_RATIO(),
      proposal.cbETH_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_snapshotAnchored_weETH() public {
    _runSnapshotAnchoredTest(
      AaveV3BaseAssets.weETH_ORACLE,
      proposal.weETH_SNAPSHOT_RATIO(),
      proposal.weETH_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_snapshotAnchored_wstETH() public {
    _runSnapshotAnchoredTest(
      AaveV3BaseAssets.wstETH_ORACLE,
      proposal.wstETH_SNAPSHOT_RATIO(),
      proposal.wstETH_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_retrospective_cbETH() public {
    _runRetrospective(AaveV3BaseAssets.cbETH_ORACLE, 'cbETH');
  }

  function test_retrospective_weETH() public {
    _runRetrospective(AaveV3BaseAssets.weETH_ORACLE, 'weETH');
  }

  function test_retrospective_wstETH() public {
    _runRetrospective(AaveV3BaseAssets.wstETH_ORACLE, 'wstETH');
  }

  function test_priceApproxEq_cbETH() public view {
    _assertOraclePriceApproxEq(
      AaveV3BaseAssets.cbETH_UNDERLYING,
      1904e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_priceApproxEq_weETH() public view {
    _assertOraclePriceApproxEq(
      AaveV3BaseAssets.weETH_UNDERLYING,
      1845e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_priceApproxEq_wstETH() public view {
    _assertOraclePriceApproxEq(
      AaveV3BaseAssets.wstETH_UNDERLYING,
      2079e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_supplyBorrowNearLtv_wstETH_USDC() public {
    _runSupplyBorrowNearLtv({
      collateralAsset: AaveV3BaseAssets.wstETH_UNDERLYING,
      collateralAmount: 10 ether,
      debtAsset: AaveV3BaseAssets.USDC_UNDERLYING
    });
  }
}
