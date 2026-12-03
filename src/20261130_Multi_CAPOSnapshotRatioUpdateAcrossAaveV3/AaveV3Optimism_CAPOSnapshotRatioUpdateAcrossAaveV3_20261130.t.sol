// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Optimism, AaveV3OptimismAssets} from 'aave-address-book/AaveV3Optimism.sol';
import {IPool} from 'aave-address-book/AaveV3.sol';

import 'forge-std/Test.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {CAPOUpdateBaseTest} from 'src/helpers/capo/CAPOUpdateBaseTest.sol';
import {AaveV3Optimism_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130} from './AaveV3Optimism_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol';

/**
 * @dev Test for AaveV3Optimism_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Optimism_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol -vv
 */
contract AaveV3Optimism_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130_Test is
  ProtocolV3TestBase,
  CAPOUpdateBaseTest
{
  AaveV3Optimism_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('optimism'), 160218496);
    proposal = new AaveV3Optimism_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130();
  }

  function _executePayload() internal override {
    GovV3Helpers.executePayload(vm, address(proposal));
  }

  function _network() internal pure override returns (string memory) {
    return 'optimism';
  }

  function _reportPrefix() internal pure override returns (string memory) {
    return 'AaveV3Optimism_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130';
  }

  function _pool() internal pure override returns (IPool) {
    return AaveV3Optimism.POOL;
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Optimism_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130',
      AaveV3Optimism.POOL,
      address(proposal)
    );
  }

  function test_addressBookOraclesMatchLive() public view {
    _assertAddressBookOracleMatchesLive(
      AaveV3OptimismAssets.wstETH_UNDERLYING,
      AaveV3OptimismAssets.wstETH_ORACLE
    );
  }

  function test_postExecution_wstETH() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'wstETH',
        adapter: AaveV3OptimismAssets.wstETH_ORACLE,
        expectedSnapshotRatio: proposal.wstETH_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.wstETH_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3OptimismAssets.wstETH_ORACLE)
      })
    );
  }

  function test_snapshotAnchored_wstETH() public {
    _runSnapshotAnchoredTest(
      AaveV3OptimismAssets.wstETH_ORACLE,
      proposal.wstETH_SNAPSHOT_RATIO(),
      proposal.wstETH_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_retrospective_wstETH() public {
    _runRetrospective(AaveV3OptimismAssets.wstETH_ORACLE, 'wstETH');
  }

  function test_priceApproxEq_wstETH() public view {
    _assertOraclePriceApproxEq(
      AaveV3OptimismAssets.wstETH_UNDERLYING,
      2079e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_supplyBorrowNearLtv_wstETH_USDCn() public {
    _runSupplyBorrowNearLtv({
      collateralAsset: AaveV3OptimismAssets.wstETH_UNDERLYING,
      collateralAmount: 10 ether,
      debtAsset: AaveV3OptimismAssets.USDCn_UNDERLYING
    });
  }
}
