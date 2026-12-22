// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {RsETHIncidentDeficitCoverageBase} from './RsETHIncidentDeficitCoverageBase.sol';

/**
 * @title rsETH Incident: WETH Deficit Coverage Trial on Aave V3 Ethereum Core
 * @author Aave Labs
 * @notice Covers a small part of the WETH deficit created by the rsETH attacker liquidations on
 * Aave V3 Ethereum Core through Umbrella, to test the coverage flow before the full coverage.
 * - Discussion: https://governance.aave.com/t/direct-to-aip-closing-the-weth-deficit-on-aave-v3-ethereum-core/26798
 * - To be executed by the Recovery Guardian Safe through a delegatecall, before
 * AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208
 * @dev The Recovery Guardian keeps Umbrella `DEFAULT_ADMIN_ROLE` for the full coverage.
 */
contract AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208 is
  RsETHIncidentDeficitCoverageBase
{
  /// @notice The WETH deficit covered by this payload.
  uint256 public constant TRIAL_COVERAGE_AMOUNT = 0.1 ether;

  /// @inheritdoc IProposalGenericExecutor
  function execute() external override {
    _coverDeficit(TRIAL_COVERAGE_AMOUNT);
  }
}
