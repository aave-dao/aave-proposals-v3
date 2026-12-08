// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {UmbrellaEthereum} from 'aave-address-book/UmbrellaEthereum.sol';

/**
 * @title rsETH Incident: WETH Deficit Coverage on Aave V3 Ethereum Core
 * @author Aave Labs
 * @notice Covers the remaining WETH deficit created by the rsETH attacker liquidations on Aave V3
 * Ethereum Core through Umbrella, restores the pre-incident WETH deficit offset and gives up the
 * Umbrella roles held by the Recovery Guardian.
 * - Discussion: https://governance.aave.com/t/rseth-incident-report-april-20-2026/24580
 * - To be executed by the Recovery Guardian Safe through a delegatecall, after
 * AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208
 * @dev The payload runs in the Recovery Guardian Safe context, so it must stay stateless: it only
 * reads constants and never writes to storage.
 */
contract AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208 is IProposalGenericExecutor {
  /// @notice Thrown when `execute` is not delegatecalled by the Recovery Guardian Safe.
  error OnlyRecoveryGuardian();

  /// @notice Thrown when the WETH reserve has no deficit left to cover.
  error NoDeficitToCover();

  /// @notice Thrown when a WETH deficit remains after the coverage.
  error DeficitNotFullyCovered();

  /// @notice The Recovery Guardian Safe, granted Umbrella `DEFAULT_ADMIN_ROLE` by the rsETH liquidation AIP.
  address public constant RECOVERY_GUARDIAN = 0x53cb4BB8F61fa45405dC75F476FaDAd801e653D9;

  /// @notice The Umbrella WETH deficit offset before the rsETH liquidation AIP raised it.
  uint256 public constant PRE_INCIDENT_WETH_DEFICIT_OFFSET = 77 ether;

  /// @inheritdoc IProposalGenericExecutor
  /// @dev Covers the deficit with the aWETH held by the Recovery Guardian through
  /// `Umbrella.coverDeficitOffset`, which pulls the aWETH and calls `Pool.eliminateReserveDeficit`.
  /// The Recovery Guardian must hold at least the WETH deficit in aWETH; any excess stays with it.
  function execute() external override {
    require(address(this) == RECOVERY_GUARDIAN, OnlyRecoveryGuardian());

    address weth = AaveV3EthereumAssets.WETH_UNDERLYING;

    uint256 deficit = AaveV3Ethereum.POOL.getReserveDeficit(weth);
    require(deficit != 0, NoDeficitToCover());

    bytes32 coverageManagerRole = UmbrellaEthereum.UMBRELLA.COVERAGE_MANAGER_ROLE();
    UmbrellaEthereum.UMBRELLA.grantRole(coverageManagerRole, address(this));

    IERC20(AaveV3EthereumAssets.WETH_A_TOKEN).approve(address(UmbrellaEthereum.UMBRELLA), deficit);
    UmbrellaEthereum.UMBRELLA.coverDeficitOffset(weth, deficit);
    require(AaveV3Ethereum.POOL.getReserveDeficit(weth) == 0, DeficitNotFullyCovered());

    UmbrellaEthereum.UMBRELLA.setDeficitOffset(weth, PRE_INCIDENT_WETH_DEFICIT_OFFSET);

    UmbrellaEthereum.UMBRELLA.renounceRole(coverageManagerRole, address(this));
    UmbrellaEthereum.UMBRELLA.renounceRole(
      UmbrellaEthereum.UMBRELLA.DEFAULT_ADMIN_ROLE(),
      address(this)
    );
  }
}
