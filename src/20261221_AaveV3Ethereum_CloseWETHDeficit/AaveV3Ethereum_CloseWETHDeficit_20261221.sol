// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {MiscEthereum} from 'aave-address-book/MiscEthereum.sol';
import {IWETH} from 'aave-v3-origin/contracts/helpers/interfaces/IWETH.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

/**
 * @title Closing the WETH Deficit on Aave V3 Ethereum Core
 * @author @TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-closing-the-weth-deficit-on-aave-v3-ethereum-core/26798
 */
contract AaveV3Ethereum_CloseWETHDeficit_20261221 is IProposalGenericExecutor {
  uint256 public constant AHAB_WBTC_ALLOWANCE = 30e8;

  function execute() external {
    _wrapEth();
    _approveAhab();
  }

  function _wrapEth() internal {
    uint256 ethBalance = address(AaveV3Ethereum.COLLECTOR).balance;
    AaveV3Ethereum.COLLECTOR.transfer(
      IERC20(AaveV3Ethereum.COLLECTOR.ETH_MOCK_ADDRESS()),
      address(this),
      ethBalance
    );
    IWETH(AaveV3EthereumAssets.WETH_UNDERLYING).deposit{value: ethBalance}();
    IERC20(AaveV3EthereumAssets.WETH_UNDERLYING).transfer(
      address(AaveV3Ethereum.COLLECTOR),
      ethBalance
    );
  }

  function _approveAhab() internal {
    AaveV3Ethereum.COLLECTOR.approve(
      IERC20(AaveV3EthereumAssets.WBTC_UNDERLYING),
      MiscEthereum.AHAB_SAFE,
      AHAB_WBTC_ALLOWANCE
    );
  }
}
