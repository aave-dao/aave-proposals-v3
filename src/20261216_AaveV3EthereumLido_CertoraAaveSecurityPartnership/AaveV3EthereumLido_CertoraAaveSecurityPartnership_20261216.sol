// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3EthereumLido, AaveV3EthereumLidoAssets} from 'aave-address-book/AaveV3EthereumLido.sol';
import {CollectorUtils} from 'aave-helpers/src/CollectorUtils.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';

/**
 * @title Certora <> Aave Security Partnership 2026-2027
 * @author Certora (implemented by Aave Labs)
 * - Snapshot: https://snapshot.org/#/s:aavedao.eth/proposal/0x52744b5b9d1f4a9cc9a95830244251e7f0f373928d38844d9ed03035eb5bcd02
 * - Discussion: https://governance.aave.com/t/arfc-certora-aave-security-partnership-2026-2027/26691
 */
contract AaveV3EthereumLido_CertoraAaveSecurityPartnership_20261216 is IProposalGenericExecutor {
  // https://etherscan.io/address/0x0F11640BF66e2D9352d9c41434A5C6E597c5e4c8
  address public constant CERTORA = 0x0F11640BF66e2D9352d9c41434A5C6E597c5e4c8;

  uint256 public constant TOTAL_AMOUNT = 2_100_000 ether;

  // 2026-11-09 00:00:00 UTC
  uint256 public constant TERM_START = 1794182400;
  // 2027-11-09 00:00:00 UTC, i.e. end of 8 November 2027
  uint256 public constant TERM_END = 1825718400;

  function execute() external {
    // service delivered since TERM_START is paid upfront, pro-rata to elapsed time
    uint256 accruedAmount = (TOTAL_AMOUNT * (block.timestamp - TERM_START)) /
      (TERM_END - TERM_START);

    uint256 currentAllowance = IERC20(AaveV3EthereumLidoAssets.GHO_A_TOKEN).allowance(
      address(AaveV3EthereumLido.COLLECTOR),
      CERTORA
    );
    AaveV3EthereumLido.COLLECTOR.approve(
      IERC20(AaveV3EthereumLidoAssets.GHO_A_TOKEN),
      CERTORA,
      currentAllowance + accruedAmount
    );

    CollectorUtils.stream(
      AaveV3EthereumLido.COLLECTOR,
      CollectorUtils.CreateStreamInput({
        underlying: AaveV3EthereumLidoAssets.GHO_A_TOKEN,
        receiver: CERTORA,
        amount: TOTAL_AMOUNT - accruedAmount,
        start: block.timestamp,
        duration: TERM_END - block.timestamp
      })
    );
  }
}
