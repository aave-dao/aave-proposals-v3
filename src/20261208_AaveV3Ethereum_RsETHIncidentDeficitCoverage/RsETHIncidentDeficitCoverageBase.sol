// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {UmbrellaEthereum} from 'aave-address-book/UmbrellaEthereum.sol';

/**
 * @title rsETH Incident: WETH Deficit Coverage Base
 * @author Aave Labs
 * @notice Coverage logic shared by the trial and the full WETH deficit coverage payloads.
 * @dev The payloads run in the Recovery Guardian Safe context, so they must stay stateless: they only
 * read constants and never write to storage.
 */
abstract contract RsETHIncidentDeficitCoverageBase is IProposalGenericExecutor {
  /// @notice Thrown when `execute` is not delegatecalled by the Recovery Guardian Safe.
  error OnlyRecoveryGuardian();

  /// @notice Thrown when the WETH deficit did not decrease by exactly the amount to cover.
  error UnexpectedDeficitCovered();

  /// @notice The Recovery Guardian Safe, granted Umbrella `DEFAULT_ADMIN_ROLE` by the rsETH liquidation AIP.
  address public constant RECOVERY_GUARDIAN = 0x53cb4BB8F61fa45405dC75F476FaDAd801e653D9;

  /// @notice The WETH deficit covered by the trial payload.
  uint256 public constant TRIAL_COVERAGE_AMOUNT = 0.1 ether;

  /// @dev Covers `amount` of the WETH deficit with the aWETH held by the Recovery Guardian through
  /// `Umbrella.coverDeficitOffset`, which pulls the aWETH, calls `Pool.eliminateReserveDeficit` and lowers
  /// the deficit offset by the same amount. Umbrella caps the amount to the deficit it can cover instead of
  /// reverting, hence the check on the deficit covered.
  function _coverDeficit(uint256 amount) internal {
    require(address(this) == RECOVERY_GUARDIAN, OnlyRecoveryGuardian());

    address weth = AaveV3EthereumAssets.WETH_UNDERLYING;
    uint256 deficit = AaveV3Ethereum.POOL.getReserveDeficit(weth);

    bytes32 coverageManagerRole = UmbrellaEthereum.UMBRELLA.COVERAGE_MANAGER_ROLE();
    UmbrellaEthereum.UMBRELLA.grantRole(coverageManagerRole, address(this));

    IERC20(AaveV3EthereumAssets.WETH_A_TOKEN).approve(address(UmbrellaEthereum.UMBRELLA), amount);
    UmbrellaEthereum.UMBRELLA.coverDeficitOffset(weth, amount);
    IERC20(AaveV3EthereumAssets.WETH_A_TOKEN).approve(address(UmbrellaEthereum.UMBRELLA), 0);
    require(
      AaveV3Ethereum.POOL.getReserveDeficit(weth) + amount == deficit,
      UnexpectedDeficitCovered()
    );

    UmbrellaEthereum.UMBRELLA.renounceRole(coverageManagerRole, address(this));
  }
}
