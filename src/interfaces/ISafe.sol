// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title ISafe
 * @notice minimal interface for a Safe (Gnosis Safe) multisig, exposing the
 *         owner set and signature threshold used to assert the multisig setup
 */
interface ISafe {
  /**
   * @notice returns the number of required confirmations for a Safe transaction
   */
  function getThreshold() external view returns (uint256);

  /**
   * @notice returns the list of Safe owners
   */
  function getOwners() external view returns (address[] memory);

  /**
   * @notice returns the nonce of the next Safe transaction
   */
  function nonce() external view returns (uint256);

  /**
   * @notice executes a Safe transaction confirmed by the required owners and pays the submitter
   * @param to destination address of the Safe transaction
   * @param value ether value of the Safe transaction
   * @param data data payload of the Safe transaction
   * @param operation operation type of the Safe transaction (0 for call, 1 for delegatecall)
   * @param safeTxGas gas the Safe uses for the Safe transaction
   * @param baseGas gas costs independent of the transaction execution
   * @param gasPrice gas price used for the refund calculation
   * @param gasToken token address (or 0 for ether) used for the payment
   * @param refundReceiver address of the receiver of the gas payment (or 0 for tx.origin)
   * @param signatures packed signature data
   * @return success true if the Safe transaction succeeded
   */
  function execTransaction(
    address to,
    uint256 value,
    bytes calldata data,
    uint8 operation,
    uint256 safeTxGas,
    uint256 baseGas,
    uint256 gasPrice,
    address gasToken,
    address payable refundReceiver,
    bytes memory signatures
  ) external payable returns (bool success);
}
