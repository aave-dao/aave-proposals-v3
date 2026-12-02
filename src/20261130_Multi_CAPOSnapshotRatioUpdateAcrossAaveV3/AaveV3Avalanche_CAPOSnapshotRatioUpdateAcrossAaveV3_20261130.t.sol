// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Avalanche, AaveV3AvalancheAssets} from 'aave-address-book/AaveV3Avalanche.sol';
import {IPool} from 'aave-address-book/AaveV3.sol';
import {AaveV4AvalancheGetters} from 'aave-address-book/AaveV4Avalanche.sol';

import 'forge-std/Test.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {CAPOUpdateBaseTest} from 'src/helpers/capo/CAPOUpdateBaseTest.sol';
import {AaveV3Avalanche_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130} from './AaveV3Avalanche_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.sol';

/**
 * @dev Test for AaveV3Avalanche_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261130_Multi_CAPOSnapshotRatioUpdateAcrossAaveV3/AaveV3Avalanche_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130.t.sol -vv
 */
contract AaveV3Avalanche_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130_Test is
  ProtocolV3TestBase,
  CAPOUpdateBaseTest
{
  AaveV3Avalanche_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('avalanche'), 101797472);
    proposal = new AaveV3Avalanche_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130();
  }

  function _executePayload() internal override {
    GovV3Helpers.executePayload(vm, address(proposal));
  }

  function _network() internal pure override returns (string memory) {
    return 'avalanche';
  }

  function _reportPrefix() internal pure override returns (string memory) {
    return 'AaveV3Avalanche_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130';
  }

  function _pool() internal pure override returns (IPool) {
    return AaveV3Avalanche.POOL;
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Avalanche_CAPOSnapshotRatioUpdateAcrossAaveV3_20261130',
      AaveV3Avalanche.POOL,
      address(proposal)
    );
  }

  function test_addressBookOraclesMatchLive() public view {
    _assertAddressBookOracleMatchesLive(
      AaveV3AvalancheAssets.sAVAX_UNDERLYING,
      AaveV3AvalancheAssets.sAVAX_ORACLE
    );
    _assertAddressBookOracleMatchesLive(
      AaveV3AvalancheAssets.sUSDe_UNDERLYING,
      AaveV3AvalancheAssets.sUSDe_ORACLE
    );
  }

  function test_postExecution_sAVAX() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'sAVAX',
        adapter: AaveV3AvalancheAssets.sAVAX_ORACLE,
        expectedSnapshotRatio: proposal.sAVAX_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.sAVAX_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3AvalancheAssets.sAVAX_ORACLE)
      })
    );
  }

  function test_postExecution_sUSDe() public {
    _runPostExecutionAssertions(
      OracleExpectation({
        label: 'sUSDe',
        adapter: AaveV3AvalancheAssets.sUSDe_ORACLE,
        expectedSnapshotRatio: proposal.sUSDe_SNAPSHOT_RATIO(),
        expectedSnapshotTimestamp: proposal.sUSDe_SNAPSHOT_TIMESTAMP(),
        expectedMaxYearlyGrowthPercent: _preservedGrowth(AaveV3AvalancheAssets.sUSDe_ORACLE)
      })
    );
  }

  function test_snapshotAnchored_sAVAX() public {
    _runSnapshotAnchoredTest(
      AaveV3AvalancheAssets.sAVAX_ORACLE,
      proposal.sAVAX_SNAPSHOT_RATIO(),
      proposal.sAVAX_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_snapshotAnchored_sUSDe() public {
    _runSnapshotAnchoredTest(
      AaveV3AvalancheAssets.sUSDe_ORACLE,
      proposal.sUSDe_SNAPSHOT_RATIO(),
      proposal.sUSDe_SNAPSHOT_TIMESTAMP()
    );
  }

  function test_retrospective_sAVAX() public {
    _runRetrospective(AaveV3AvalancheAssets.sAVAX_ORACLE, 'sAVAX');
  }

  function test_retrospective_sUSDe() public {
    _runRetrospective(AaveV3AvalancheAssets.sUSDe_ORACLE, 'sUSDe');
  }

  function test_priceApproxEq_sAVAX() public view {
    _assertOraclePriceApproxEq(
      AaveV3AvalancheAssets.sAVAX_UNDERLYING,
      8.343e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_priceApproxEq_sUSDe() public view {
    _assertOraclePriceApproxEq(
      AaveV3AvalancheAssets.sUSDe_UNDERLYING,
      1.26e8,
      PRICE_APPROX_EQ_TOLERANCE
    );
  }

  function test_supplyBorrowNearLtv_sAVAX_USDC() public {
    _runSupplyBorrowNearLtv({
      collateralAsset: AaveV3AvalancheAssets.sAVAX_UNDERLYING,
      collateralAmount: 500 ether,
      debtAsset: AaveV3AvalancheAssets.USDC_UNDERLYING
    });
  }

  function test_v4SpokePricesUnchanged() public {
    address[] memory adapters = new address[](1);
    adapters[0] = AaveV3AvalancheAssets.sAVAX_ORACLE;

    _assertV4SpokePricesUnchanged(AaveV4AvalancheGetters.getAllSpokes(), adapters);
  }
}
