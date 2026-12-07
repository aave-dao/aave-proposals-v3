// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {AaveV3EthereumLidoAssets} from 'aave-address-book/AaveV3EthereumLido.sol';
import {GhoEthereum} from 'aave-address-book/GhoEthereum.sol';
import {MiscEthereum} from 'aave-address-book/MiscEthereum.sol';
import {IWrappedTokenGatewayV3} from 'aave-v3-origin/contracts/helpers/interfaces/IWrappedTokenGatewayV3.sol';
import {IAaveGhoCcipBridge} from 'aave-helpers/src/bridges/ccip/interfaces/IAaveGhoCcipBridge.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';

import {CCIPChainSelectors} from 'src/helpers/gho-launch/constants/CCIPChainSelectors.sol';
import {IMainnetSwapSteward} from 'src/interfaces/IMainnetSwapSteward.sol';

/**
 * @title November 2026 Funding Update
 * @author TokenLogic
 * - Snapshot: Direct-to-AIP
 * - Discussion: https://governance.aave.com/t/direct-to-aip-november-2026-funding-update/26312
 */
contract AaveV3Ethereum_November2026FundingUpdate_20261118 is IProposalGenericExecutor {
  // https://etherscan.io/address/0xf648b13390BBfC37924CdAFCa4DED0893587BF39
  address public constant OCTOBER_BUGBOUNTY_RECEIVER = 0xf648b13390BBfC37924CdAFCa4DED0893587BF39;
  uint256 public constant OCTOBER_BUGBOUNTY_AMOUNT = 5_000e6;

  // https://etherscan.io/address/0x0DDE46b923eB74F1860727914f179e82b9eE47B9
  address public constant BUGBOUNTY_RECEIVER_1 = 0x0DDE46b923eB74F1860727914f179e82b9eE47B9;

  // https://etherscan.io/address/0x4992C8A2D62E72fc1aB81435dE39097491E6FD8F
  address public constant BUGBOUNTY_RECEIVER_2 = 0x4992C8A2D62E72fc1aB81435dE39097491E6FD8F;

  // https://etherscan.io/address/0xD766faAde3914974B49a5D971Bb5871881d7Afa7
  address public constant BUGBOUNTY_RECEIVER_3 = 0xD766faAde3914974B49a5D971Bb5871881d7Afa7;

  // https://etherscan.io/address/0x7119f398b6C06095c6E8964C1f58e7C1BAa79E18
  address public constant IMMUNEFI = 0x7119f398b6C06095c6E8964C1f58e7C1BAa79E18;
  uint256 public constant BUGBOUNTY_AMOUNT = 1_000e6;
  uint256 public constant BUGBOUNTY_FEE = 800e6;

  // https://etherscan.io/address/0x4aD8bF8e4FBaf415d51Eb394a2e097fF150353c2
  address public constant AAVE_LABS = 0x4aD8bF8e4FBaf415d51Eb394a2e097fF150353c2;
  uint256 public constant AAVE_LABS_USDC_ALLOWANCE = 2_104_435e6;
  uint256 public constant AAVE_LABS_USDT_ALLOWANCE = 2_104_435e6;

  uint256 public constant AHAB_WSTETH_ALLOWANCE = 300 ether;
  uint256 public constant AHAB_CBETH_ALLOWANCE = 15 ether;
  uint256 public constant AHAB_OSETH_ALLOWANCE = 10 ether;
  uint256 public constant AHAB_ETHX_ALLOWANCE = 10 ether;
  uint256 public constant AHAB_WBTC_ALLOWANCE = 35e8;
  uint256 public constant AHAB_CBBTC_ALLOWANCE = 10e8;
  uint256 public constant AHAB_TBTC_ALLOWANCE = 3 ether;
  uint256 public constant AHAB_LBTC_ALLOWANCE = 0.5e8;
  uint256 public constant AHAB_EBTC_ALLOWANCE = 0.1e8;
  uint256 public constant AHAB_WEETH_ALLOWANCE = 100 ether;
  uint256 public constant AHAB_RETH_ALLOWANCE = 40 ether;
  uint256 public constant AHAB_WETH_ALLOWANCE = 30_000 ether;

  uint256 public constant AHAB_USDC_ALLOWANCE = 300_000e6;
  uint256 public constant INCENTIVE_BUDGET_USDT_ALLOWANCE = 100_000e6;

  uint256 public constant V4_AUDIT_GHO_ALLOWANCE = 250_000 ether;

  uint256 public constant USDTB_SWAP_BUDGET = 660_000 ether;
  uint256 public constant USDG_SWAP_BUDGET = 400_000e6;
  uint256 public constant EURC_SWAP_BUDGET = 230_000e6;
  uint256 public constant SUSDE_SWAP_BUDGET = 130_000 ether;

  // https://basescan.org/address/0x8B220a1bDd6A0f0f275DB7a10f4a37afE81bF8C2
  address public constant BASE_BRIDGE_DESTINATION = 0x8B220a1bDd6A0f0f275DB7a10f4a37afE81bF8C2;
  uint32 public constant BASE_BRIDGE_GAS_LIMIT = 450_000;

  function execute() external {
    _aaveLabsPayment();
    _bugBounty();
    _depositEth();
    _expandSwapSteward();
    _ethConsolidation();
    _allowances();
    _setBaseBridgeDestination();
  }

  function _aaveLabsPayment() internal {
    AaveV3Ethereum.COLLECTOR.approve(
      IERC20(AaveV3EthereumAssets.USDC_A_TOKEN),
      AAVE_LABS,
      AAVE_LABS_USDC_ALLOWANCE
    );
    AaveV3Ethereum.COLLECTOR.approve(
      IERC20(AaveV3EthereumAssets.USDT_A_TOKEN),
      AAVE_LABS,
      AAVE_LABS_USDT_ALLOWANCE
    );
  }

  function _bugBounty() internal {
    uint256 totalAmount = OCTOBER_BUGBOUNTY_AMOUNT + 3 * BUGBOUNTY_AMOUNT + BUGBOUNTY_FEE;
    AaveV3Ethereum.COLLECTOR.transfer(
      IERC20(AaveV3EthereumAssets.USDC_A_TOKEN),
      address(this),
      totalAmount
    );
    AaveV3Ethereum.POOL.withdraw(AaveV3EthereumAssets.USDC_UNDERLYING, totalAmount, address(this));

    IERC20 usdc = IERC20(AaveV3EthereumAssets.USDC_UNDERLYING);
    usdc.transfer(OCTOBER_BUGBOUNTY_RECEIVER, OCTOBER_BUGBOUNTY_AMOUNT);
    usdc.transfer(BUGBOUNTY_RECEIVER_1, BUGBOUNTY_AMOUNT);
    usdc.transfer(BUGBOUNTY_RECEIVER_2, BUGBOUNTY_AMOUNT);
    usdc.transfer(BUGBOUNTY_RECEIVER_3, BUGBOUNTY_AMOUNT);
    usdc.transfer(IMMUNEFI, BUGBOUNTY_FEE);
  }

  function _depositEth() internal {
    uint256 collectorEthBalance = address(AaveV3Ethereum.COLLECTOR).balance;
    AaveV3Ethereum.COLLECTOR.transfer(
      IERC20(AaveV3Ethereum.COLLECTOR.ETH_MOCK_ADDRESS()),
      address(this),
      collectorEthBalance
    );
    IWrappedTokenGatewayV3(AaveV3Ethereum.WETH_GATEWAY).depositETH{value: collectorEthBalance}(
      address(AaveV3Ethereum.POOL),
      address(AaveV3Ethereum.COLLECTOR),
      0
    );
  }

  function _expandSwapSteward() internal {
    _setSwappablePairs(
      AaveV3EthereumAssets.USDtb_UNDERLYING,
      AaveV3EthereumAssets.USDtb_ORACLE,
      USDTB_SWAP_BUDGET
    );
    _setSwappablePairs(
      AaveV3EthereumAssets.USDG_UNDERLYING,
      AaveV3EthereumAssets.USDG_ORACLE,
      USDG_SWAP_BUDGET
    );
    _setSwappablePairs(
      AaveV3EthereumAssets.EURC_UNDERLYING,
      AaveV3EthereumAssets.EURC_ORACLE,
      EURC_SWAP_BUDGET
    );
    _setSwappablePairs(
      AaveV3EthereumAssets.sUSDe_UNDERLYING,
      AaveV3EthereumAssets.sUSDe_ORACLE,
      SUSDE_SWAP_BUDGET
    );
  }

  function _setSwappablePairs(address token, address oracle, uint256 budget) internal {
    IMainnetSwapSteward steward = IMainnetSwapSteward(AaveV3Ethereum.COLLECTOR_SWAP_STEWARD);
    steward.setTokenOracle(token, oracle);
    steward.setSwappablePair(token, AaveV3EthereumAssets.GHO_UNDERLYING, true);
    steward.increaseTokenBudget(token, budget);
  }

  function _ethConsolidation() internal {
    _approveAhab(AaveV3EthereumAssets.wstETH_UNDERLYING, AHAB_WSTETH_ALLOWANCE);
    _approveAhab(AaveV3EthereumAssets.cbETH_UNDERLYING, AHAB_CBETH_ALLOWANCE);
    _approveAhab(AaveV3EthereumAssets.osETH_UNDERLYING, AHAB_OSETH_ALLOWANCE);
    _approveAhab(AaveV3EthereumAssets.ETHx_UNDERLYING, AHAB_ETHX_ALLOWANCE);
    _approveAhab(AaveV3EthereumAssets.WBTC_UNDERLYING, AHAB_WBTC_ALLOWANCE);
    _approveAhab(AaveV3EthereumAssets.cbBTC_UNDERLYING, AHAB_CBBTC_ALLOWANCE);
    _approveAhab(AaveV3EthereumAssets.tBTC_UNDERLYING, AHAB_TBTC_ALLOWANCE);
    _approveAhab(AaveV3EthereumAssets.LBTC_UNDERLYING, AHAB_LBTC_ALLOWANCE);
    _approveAhab(AaveV3EthereumAssets.eBTC_UNDERLYING, AHAB_EBTC_ALLOWANCE);
    _approveAhab(AaveV3EthereumAssets.weETH_UNDERLYING, AHAB_WEETH_ALLOWANCE);
    _approveAhab(AaveV3EthereumAssets.rETH_UNDERLYING, AHAB_RETH_ALLOWANCE);
    _approveAhab(AaveV3EthereumAssets.WETH_UNDERLYING, AHAB_WETH_ALLOWANCE);

    _approveAhab(AaveV3EthereumAssets.WBTC_A_TOKEN, 0);
  }

  function _allowances() internal {
    AaveV3Ethereum.COLLECTOR.approve(
      IERC20(AaveV3EthereumAssets.USDC_UNDERLYING),
      MiscEthereum.AHAB_SAFE,
      AHAB_USDC_ALLOWANCE
    );
    AaveV3Ethereum.COLLECTOR.approve(
      IERC20(AaveV3EthereumAssets.USDT_UNDERLYING),
      MiscEthereum.BUDGET_INCENTIVE_SAFE,
      INCENTIVE_BUDGET_USDT_ALLOWANCE
    );

    AaveV3Ethereum.COLLECTOR.approve(
      IERC20(AaveV3EthereumLidoAssets.GHO_A_TOKEN),
      MiscEthereum.V4_AUDIT_DAO_WALLET_SECURITY,
      V4_AUDIT_GHO_ALLOWANCE
    );

    AaveV3Ethereum.COLLECTOR.approve(
      IERC20(AaveV3EthereumAssets.GHO_A_TOKEN),
      MiscEthereum.AHAB_SAFE,
      0
    );
  }

  function _setBaseBridgeDestination() internal {
    IAaveGhoCcipBridge(GhoEthereum.GHO_CCIP_BRIDGE).setDestinationChain(
      CCIPChainSelectors.BASE,
      abi.encode(BASE_BRIDGE_DESTINATION),
      bytes(''),
      BASE_BRIDGE_GAS_LIMIT
    );
  }

  function _approveAhab(address token, uint256 amount) internal {
    AaveV3Ethereum.COLLECTOR.approve(IERC20(token), MiscEthereum.AHAB_SAFE, amount);
  }
}
