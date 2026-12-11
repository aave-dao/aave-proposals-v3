// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {UmbrellaEthereum} from 'aave-address-book/UmbrellaEthereum.sol';

/**
 * @title rsETH Incident: WETH Deficit Coverage Trial on Aave V3 Ethereum Core
 * @author Aave Labs
 * @notice Covers a small part of the WETH deficit created by the rsETH attacker liquidations on
 * Aave V3 Ethereum Core through Umbrella, to test the coverage flow before the full coverage.
 * - Discussion: https://governance.aave.com/t/rseth-incident-report-april-20-2026/24580
 * - To be executed by the Recovery Guardian Safe through a delegatecall, before
 * AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208
 * @dev The payload runs in the Recovery Guardian Safe context, so it must stay stateless: it only
 * reads constants and never writes to storage. The Recovery Guardian keeps Umbrella
 * `DEFAULT_ADMIN_ROLE` for the full coverage.
 */
contract AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208 is IProposalGenericExecutor {
  /// @notice Thrown when `execute` is not delegatecalled by the Recovery Guardian Safe.
  error OnlyRecoveryGuardian();

  /// @notice Thrown when the WETH deficit did not decrease by exactly `TRIAL_COVERAGE_AMOUNT`.
  error UnexpectedDeficitCovered();

  /// @notice The Recovery Guardian Safe, granted Umbrella `DEFAULT_ADMIN_ROLE` by the rsETH liquidation AIP.
  address public constant RECOVERY_GUARDIAN = 0x53cb4BB8F61fa45405dC75F476FaDAd801e653D9;

  /// @notice The WETH deficit covered by this payload.
  uint256 public constant TRIAL_COVERAGE_AMOUNT = 1 ether;

  /// @inheritdoc IProposalGenericExecutor
  /// @dev Covers `TRIAL_COVERAGE_AMOUNT` of the deficit with the aWETH held by the Recovery Guardian
  /// through `Umbrella.coverDeficitOffset`, which pulls the aWETH and calls
  /// `Pool.eliminateReserveDeficit`. The deficit offset decreases by the same amount.
  function execute() external override {
    require(address(this) == RECOVERY_GUARDIAN, OnlyRecoveryGuardian());

    address weth = AaveV3EthereumAssets.WETH_UNDERLYING;
    uint256 deficit = AaveV3Ethereum.POOL.getReserveDeficit(weth);

    bytes32 coverageManagerRole = UmbrellaEthereum.UMBRELLA.COVERAGE_MANAGER_ROLE();
    UmbrellaEthereum.UMBRELLA.grantRole(coverageManagerRole, address(this));

    IERC20(AaveV3EthereumAssets.WETH_A_TOKEN).approve(
      address(UmbrellaEthereum.UMBRELLA),
      TRIAL_COVERAGE_AMOUNT
    );
    UmbrellaEthereum.UMBRELLA.coverDeficitOffset(weth, TRIAL_COVERAGE_AMOUNT);
    require(
      AaveV3Ethereum.POOL.getReserveDeficit(weth) == deficit - TRIAL_COVERAGE_AMOUNT,
      UnexpectedDeficitCovered()
    );

    UmbrellaEthereum.UMBRELLA.renounceRole(coverageManagerRole, address(this));
  }
}
