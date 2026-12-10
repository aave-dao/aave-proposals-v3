// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {UmbrellaEthereum} from 'aave-address-book/UmbrellaEthereum.sol';

/**
 * @title rsETH Incident: WETH Deficit Coverage on Aave V3 Ethereum Core
 * @author Aave Labs
 * @notice Covers the remaining WETH deficit created by the rsETH attacker liquidations on Aave V3
 * Ethereum Core through Umbrella, which brings the WETH deficit offset back to its pre-incident value,
 * and gives up the Umbrella roles held by the Recovery Guardian. The WETH deficit created by other
 * liquidations since the incident is left in place, under the pre-incident deficit offset.
 * - Discussion: https://governance.aave.com/t/rseth-incident-report-april-20-2026/24580
 * - To be executed by the Recovery Guardian Safe through a delegatecall, after
 * AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208
 * @dev The payload runs in the Recovery Guardian Safe context, so it must stay stateless: it only
 * reads constants and never writes to storage.
 */
contract AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208 is IProposalGenericExecutor {
  /// @notice Thrown when `execute` is not delegatecalled by the Recovery Guardian Safe.
  error OnlyRecoveryGuardian();

  /// @notice Thrown when the WETH deficit offset holds no rsETH incident deficit left to cover.
  error NoDeficitToCover();

  /// @notice Thrown when the WETH deficit offset is not back to `NON_INCIDENT_WETH_DEFICIT_OFFSET` after the coverage.
  error DeficitNotFullyCovered();

  /// @notice The Recovery Guardian Safe, granted Umbrella `DEFAULT_ADMIN_ROLE` by the rsETH liquidation AIP.
  address public constant RECOVERY_GUARDIAN = 0x53cb4BB8F61fa45405dC75F476FaDAd801e653D9;

  /// @notice The part of the Umbrella WETH deficit offset not tied to the rsETH bad debt: the offset before the
  /// rsETH liquidation AIP raised it, which also absorbs the WETH deficit created since by other liquidations.
  uint256 public constant NON_INCIDENT_WETH_DEFICIT_OFFSET = 77 ether;

  /// @inheritdoc IProposalGenericExecutor
  /// @dev Covers the rsETH incident deficit, the WETH deficit offset above `NON_INCIDENT_WETH_DEFICIT_OFFSET`,
  /// with the aWETH held by the Recovery Guardian through `Umbrella.coverDeficitOffset`, which pulls the aWETH,
  /// calls `Pool.eliminateReserveDeficit` and lowers the deficit offset by the amount covered.
  /// The Recovery Guardian must hold at least that amount in aWETH; any excess stays with it.
  function execute() external override {
    require(address(this) == RECOVERY_GUARDIAN, OnlyRecoveryGuardian());

    address weth = AaveV3EthereumAssets.WETH_UNDERLYING;

    uint256 incidentDeficit = UmbrellaEthereum.UMBRELLA.getDeficitOffset(weth) -
      NON_INCIDENT_WETH_DEFICIT_OFFSET;
    require(incidentDeficit != 0, NoDeficitToCover());

    bytes32 coverageManagerRole = UmbrellaEthereum.UMBRELLA.COVERAGE_MANAGER_ROLE();
    UmbrellaEthereum.UMBRELLA.grantRole(coverageManagerRole, address(this));

    IERC20(AaveV3EthereumAssets.WETH_A_TOKEN).approve(
      address(UmbrellaEthereum.UMBRELLA),
      incidentDeficit
    );
    UmbrellaEthereum.UMBRELLA.coverDeficitOffset(weth, incidentDeficit);
    require(
      UmbrellaEthereum.UMBRELLA.getDeficitOffset(weth) == NON_INCIDENT_WETH_DEFICIT_OFFSET,
      DeficitNotFullyCovered()
    );

    UmbrellaEthereum.UMBRELLA.renounceRole(coverageManagerRole, address(this));
    UmbrellaEthereum.UMBRELLA.renounceRole(
      UmbrellaEthereum.UMBRELLA.DEFAULT_ADMIN_ROLE(),
      address(this)
    );
  }
}
