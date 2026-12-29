// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {UmbrellaEthereum} from 'aave-address-book/UmbrellaEthereum.sol';
import {RsETHIncidentDeficitCoverageBase} from './RsETHIncidentDeficitCoverageBase.sol';

/**
 * @title Closing the WETH Deficit on Aave V3 Ethereum Core
 * @author Aave Labs
 * @notice Covers the remaining WETH deficit created by the rsETH attacker liquidations on Aave V3
 * Ethereum Core through Umbrella, sets the WETH deficit offset back to its pre-incident value, and gives
 * up the Umbrella roles held by the Recovery Guardian. The WETH deficit created by other liquidations
 * since the incident is left in place, under the pre-incident deficit offset.
 * - Discussion: https://governance.aave.com/t/direct-to-aip-closing-the-weth-deficit-on-aave-v3-ethereum-core/26798
 * - To be executed by the Recovery Guardian Safe through a delegatecall, after
 * AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208
 */
contract AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208 is RsETHIncidentDeficitCoverageBase {
  /// @notice Thrown when the WETH deficit offset is not `WETH_DEFICIT_OFFSET_AFTER_COVERAGE` after the coverage.
  error DeficitNotFullyCovered();

  /// @notice The WETH deficit created by the rsETH liquidation AIP.
  uint256 public constant INCIDENT_WETH_DEFICIT = 52_964.439525686295996779 ether;

  /// @notice The WETH deficit covered by the trial payload.
  uint256 public constant TRIAL_COVERAGE_AMOUNT = 0.1 ether;

  /// @notice The WETH deficit covered by this payload.
  uint256 public constant COVERAGE_AMOUNT = INCIDENT_WETH_DEFICIT - TRIAL_COVERAGE_AMOUNT;

  /// @notice The Umbrella WETH deficit offset expected after the coverage, before it is set to
  /// `NON_INCIDENT_WETH_DEFICIT_OFFSET`. It is higher because the rsETH liquidation AIP raised the deficit offset
  /// by 0.000000224429845465 WETH more than the deficit it created.
  uint256 public constant WETH_DEFICIT_OFFSET_AFTER_COVERAGE = 77.000000224429845465 ether;

  /// @notice The part of the Umbrella WETH deficit offset not tied to the rsETH bad debt: the offset before the
  /// rsETH liquidation AIP raised it, which also absorbs the WETH deficit created since by other liquidations.
  uint256 public constant NON_INCIDENT_WETH_DEFICIT_OFFSET = 77 ether;

  /// @inheritdoc IProposalGenericExecutor
  /// @dev Reverts if the trial payload was not executed before, as part of the incident deficit would be left.
  /// The Recovery Guardian must hold at least `COVERAGE_AMOUNT` in aWETH; any excess stays with it.
  function execute() external override {
    _coverDeficit(COVERAGE_AMOUNT);
    require(
      UmbrellaEthereum.UMBRELLA.getDeficitOffset(AaveV3EthereumAssets.WETH_UNDERLYING) ==
        WETH_DEFICIT_OFFSET_AFTER_COVERAGE,
      DeficitNotFullyCovered()
    );
    UmbrellaEthereum.UMBRELLA.setDeficitOffset(
      AaveV3EthereumAssets.WETH_UNDERLYING,
      NON_INCIDENT_WETH_DEFICIT_OFFSET
    );

    UmbrellaEthereum.UMBRELLA.renounceRole(
      UmbrellaEthereum.UMBRELLA.DEFAULT_ADMIN_ROLE(),
      address(this)
    );
  }
}
