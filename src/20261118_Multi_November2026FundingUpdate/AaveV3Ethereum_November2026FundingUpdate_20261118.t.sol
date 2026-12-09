// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {AaveV3EthereumLidoAssets} from 'aave-address-book/AaveV3EthereumLido.sol';
import {GhoEthereum} from 'aave-address-book/GhoEthereum.sol';
import {GhoBase} from 'aave-address-book/GhoBase.sol';
import {MiscEthereum} from 'aave-address-book/MiscEthereum.sol';
import {IAaveGhoCcipBridge} from 'aave-helpers/src/bridges/ccip/interfaces/IAaveGhoCcipBridge.sol';
import {CCIPChainSelectors} from 'src/helpers/gho-launch/constants/CCIPChainSelectors.sol';
import {IMainnetSwapSteward} from 'src/interfaces/IMainnetSwapSteward.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Ethereum_November2026FundingUpdate_20261118} from './AaveV3Ethereum_November2026FundingUpdate_20261118.sol';

/**
 * @dev Test for AaveV3Ethereum_November2026FundingUpdate_20261118
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261118_Multi_November2026FundingUpdate/AaveV3Ethereum_November2026FundingUpdate_20261118.t.sol -vv
 */
contract AaveV3Ethereum_November2026FundingUpdate_20261118_Test is ProtocolV3TestBase {
  AaveV3Ethereum_November2026FundingUpdate_20261118 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26566343);
    proposal = new AaveV3Ethereum_November2026FundingUpdate_20261118();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Ethereum_November2026FundingUpdate_20261118',
      AaveV3Ethereum.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Ethereum.POOL, address(proposal), updatedAssets);
  }

  function test_v4AuditGhoAllowance() public {
    uint256 allowanceBefore = IERC20(AaveV3EthereumLidoAssets.GHO_A_TOKEN).allowance(
      address(AaveV3Ethereum.COLLECTOR),
      MiscEthereum.V4_AUDIT_DAO_WALLET_SECURITY
    );
    assertEq(
      allowanceBefore,
      1_000_000 ether,
      'unexpected V4 audit Safe allowance before execution'
    );

    executePayload(vm, address(proposal));

    assertEq(
      IERC20(AaveV3EthereumLidoAssets.GHO_A_TOKEN).allowance(
        address(AaveV3Ethereum.COLLECTOR),
        MiscEthereum.V4_AUDIT_DAO_WALLET_SECURITY
      ),
      proposal.V4_AUDIT_GHO_ALLOWANCE(),
      'V4 audit Safe aEthLidoGHO allowance should be 250,000'
    );
  }

  function test_cancelAhabGhoAllowance() public {
    assertEq(
      IERC20(AaveV3EthereumAssets.GHO_A_TOKEN).allowance(
        address(AaveV3Ethereum.COLLECTOR),
        MiscEthereum.AHAB_SAFE
      ),
      10_000_000 ether,
      'unexpected Ahab aEthGHO allowance before execution'
    );

    executePayload(vm, address(proposal));

    assertEq(
      IERC20(AaveV3EthereumAssets.GHO_A_TOKEN).allowance(
        address(AaveV3Ethereum.COLLECTOR),
        MiscEthereum.AHAB_SAFE
      ),
      0,
      'Ahab aEthGHO allowance should be cancelled'
    );
  }

  function test_depositETH() public {
    uint256 collectorEthBalanceBefore = address(AaveV3Ethereum.COLLECTOR).balance;
    assertGt(collectorEthBalanceBefore, 0, 'collector should hold ETH to deposit');
    uint256 aWethBalanceBefore = IERC20(AaveV3EthereumAssets.WETH_A_TOKEN).balanceOf(
      address(AaveV3Ethereum.COLLECTOR)
    );

    executePayload(vm, address(proposal));

    assertEq(address(AaveV3Ethereum.COLLECTOR).balance, 0, 'collector should hold no ETH');
    assertApproxEqAbs(
      IERC20(AaveV3EthereumAssets.WETH_A_TOKEN).balanceOf(address(AaveV3Ethereum.COLLECTOR)),
      aWethBalanceBefore + collectorEthBalanceBefore,
      1,
      'aWETH not minted for the deposited ETH'
    );
  }

  function test_setSwappablePairs() public {
    address[4] memory tokens = [
      AaveV3EthereumAssets.USDtb_UNDERLYING,
      AaveV3EthereumAssets.USDG_UNDERLYING,
      AaveV3EthereumAssets.EURC_UNDERLYING,
      AaveV3EthereumAssets.sUSDe_UNDERLYING
    ];
    address[4] memory oracles = [
      AaveV3EthereumAssets.USDtb_ORACLE,
      AaveV3EthereumAssets.USDG_ORACLE,
      AaveV3EthereumAssets.EURC_ORACLE,
      AaveV3EthereumAssets.sUSDe_ORACLE
    ];
    uint256[4] memory budgets = [
      proposal.USDTB_SWAP_BUDGET(),
      proposal.USDG_SWAP_BUDGET(),
      proposal.EURC_SWAP_BUDGET(),
      proposal.SUSDE_SWAP_BUDGET()
    ];
    IMainnetSwapSteward steward = IMainnetSwapSteward(AaveV3Ethereum.COLLECTOR_SWAP_STEWARD);

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(steward.priceOracle(tokens[i]), address(0), 'oracle should not be set before');
      assertFalse(
        steward.swapApprovedToken(tokens[i], AaveV3EthereumAssets.GHO_UNDERLYING),
        'token should not be swappable to GHO before'
      );
      assertEq(steward.tokenBudget(tokens[i]), 0, 'budget should be zero before');
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(steward.priceOracle(tokens[i]), oracles[i], 'unexpected oracle');
      assertTrue(
        steward.swapApprovedToken(tokens[i], AaveV3EthereumAssets.GHO_UNDERLYING),
        'token should be swappable to GHO'
      );
      assertEq(steward.tokenBudget(tokens[i]), budgets[i], 'unexpected budget');
    }
  }

  function test_bugBounty() public {
    IERC20 usdc = IERC20(AaveV3EthereumAssets.USDC_UNDERLYING);
    IERC20 aUsdc = IERC20(AaveV3EthereumAssets.USDC_A_TOKEN);
    address[5] memory receivers = [
      proposal.OCTOBER_BUGBOUNTY_RECEIVER(),
      proposal.NOVEMBER_BUGBOUNTY_RECEIVER_1(),
      proposal.NOVEMBER_BUGBOUNTY_RECEIVER_2(),
      proposal.NOVEMBER_BUGBOUNTY_RECEIVER_3(),
      proposal.IMMUNEFI()
    ];
    uint256[5] memory amounts = [
      proposal.OCTOBER_BUGBOUNTY_AMOUNT(),
      proposal.NOVEMBER_BUGBOUNTY_AMOUNT(),
      proposal.NOVEMBER_BUGBOUNTY_AMOUNT(),
      proposal.NOVEMBER_BUGBOUNTY_AMOUNT(),
      proposal.BUGBOUNTY_FEE()
    ];
    uint256 totalPaid;
    uint256[5] memory balancesBefore;
    for (uint256 i = 0; i < receivers.length; i++) {
      totalPaid += amounts[i];
      balancesBefore[i] = usdc.balanceOf(receivers[i]);
    }
    uint256 aUsdcCollectorBefore = aUsdc.balanceOf(address(AaveV3Ethereum.COLLECTOR));
    assertEq(
      totalPaid,
      proposal.BUGBOUNTY_TOTAL_AMOUNT(),
      'total should match the sum of payments'
    );
    assertGe(aUsdcCollectorBefore, totalPaid, 'collector should hold enough aUSDC');

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < receivers.length; i++) {
      assertEq(
        usdc.balanceOf(receivers[i]),
        balancesBefore[i] + amounts[i],
        'unexpected bug bounty payment'
      );
    }
    assertApproxEqAbs(
      aUsdc.balanceOf(address(AaveV3Ethereum.COLLECTOR)),
      aUsdcCollectorBefore - totalPaid,
      2,
      'collector aUSDC should decrease by the paid amount'
    );
  }

  function test_aaveLabsPayment() public {
    IERC20 aUsdc = IERC20(AaveV3EthereumAssets.USDC_A_TOKEN);
    IERC20 aUsdt = IERC20(AaveV3EthereumAssets.USDT_A_TOKEN);
    assertEq(
      aUsdc.allowance(address(AaveV3Ethereum.COLLECTOR), MiscEthereum.AAVE_LABS_FUNDING_RECEIVER),
      0,
      'Aave Labs should have no aEthUSDC allowance before execution'
    );
    assertEq(
      aUsdt.allowance(address(AaveV3Ethereum.COLLECTOR), MiscEthereum.AAVE_LABS_FUNDING_RECEIVER),
      0,
      'Aave Labs should have no aEthUSDT allowance before execution'
    );

    executePayload(vm, address(proposal));

    assertEq(
      aUsdc.allowance(address(AaveV3Ethereum.COLLECTOR), MiscEthereum.AAVE_LABS_FUNDING_RECEIVER),
      proposal.AAVE_LABS_USDC_ALLOWANCE(),
      'unexpected Aave Labs aEthUSDC allowance'
    );
    assertEq(
      aUsdt.allowance(address(AaveV3Ethereum.COLLECTOR), MiscEthereum.AAVE_LABS_FUNDING_RECEIVER),
      proposal.AAVE_LABS_USDT_ALLOWANCE(),
      'unexpected Aave Labs aEthUSDT allowance'
    );
  }

  function test_ethAndBtcConsolidation() public {
    address[12] memory tokens = [
      AaveV3EthereumAssets.wstETH_UNDERLYING,
      AaveV3EthereumAssets.cbETH_UNDERLYING,
      AaveV3EthereumAssets.osETH_UNDERLYING,
      AaveV3EthereumAssets.ETHx_UNDERLYING,
      AaveV3EthereumAssets.WBTC_UNDERLYING,
      AaveV3EthereumAssets.cbBTC_UNDERLYING,
      AaveV3EthereumAssets.tBTC_UNDERLYING,
      AaveV3EthereumAssets.LBTC_UNDERLYING,
      AaveV3EthereumAssets.eBTC_UNDERLYING,
      AaveV3EthereumAssets.weETH_UNDERLYING,
      AaveV3EthereumAssets.rETH_UNDERLYING,
      AaveV3EthereumAssets.WETH_UNDERLYING
    ];
    uint256[12] memory allowances = [
      proposal.AHAB_WSTETH_ALLOWANCE(),
      proposal.AHAB_CBETH_ALLOWANCE(),
      proposal.AHAB_OSETH_ALLOWANCE(),
      proposal.AHAB_ETHX_ALLOWANCE(),
      proposal.AHAB_WBTC_ALLOWANCE(),
      proposal.AHAB_CBBTC_ALLOWANCE(),
      proposal.AHAB_TBTC_ALLOWANCE(),
      proposal.AHAB_LBTC_ALLOWANCE(),
      proposal.AHAB_EBTC_ALLOWANCE(),
      proposal.AHAB_WEETH_ALLOWANCE(),
      proposal.AHAB_RETH_ALLOWANCE(),
      proposal.AHAB_WETH_ALLOWANCE()
    ];
    uint256[12] memory allowancesBefore = [
      uint256(2),
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      81796484764840570125,
      8371782453682483331,
      18_070 ether
    ];

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Ethereum.COLLECTOR), MiscEthereum.AHAB_SAFE),
        allowancesBefore[i],
        'unexpected Ahab allowance before execution'
      );
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Ethereum.COLLECTOR), MiscEthereum.AHAB_SAFE),
        allowances[i],
        'unexpected Ahab allowance'
      );
    }
  }

  function test_cancelAhabWbtcAllowance() public {
    assertGt(
      IERC20(AaveV3EthereumAssets.WBTC_A_TOKEN).allowance(
        address(AaveV3Ethereum.COLLECTOR),
        MiscEthereum.AHAB_SAFE
      ),
      0,
      'Ahab should have an aEthWBTC allowance before execution'
    );

    executePayload(vm, address(proposal));

    assertEq(
      IERC20(AaveV3EthereumAssets.WBTC_A_TOKEN).allowance(
        address(AaveV3Ethereum.COLLECTOR),
        MiscEthereum.AHAB_SAFE
      ),
      0,
      'Ahab aEthWBTC allowance should be cancelled'
    );
  }

  function test_incentiveAllowances() public {
    IERC20 usdc = IERC20(AaveV3EthereumAssets.USDC_UNDERLYING);
    IERC20 usdt = IERC20(AaveV3EthereumAssets.USDT_UNDERLYING);
    assertEq(
      usdc.allowance(address(AaveV3Ethereum.COLLECTOR), MiscEthereum.AHAB_SAFE),
      0,
      'Ahab should have no USDC allowance before execution'
    );
    assertEq(
      usdt.allowance(address(AaveV3Ethereum.COLLECTOR), MiscEthereum.BUDGET_INCENTIVE_SAFE),
      0,
      'Incentive Budget Safe should have no USDT allowance before execution'
    );

    executePayload(vm, address(proposal));

    assertEq(
      usdc.allowance(address(AaveV3Ethereum.COLLECTOR), MiscEthereum.AHAB_SAFE),
      proposal.AHAB_USDC_ALLOWANCE(),
      'unexpected Ahab USDC allowance'
    );
    assertEq(
      usdt.allowance(address(AaveV3Ethereum.COLLECTOR), MiscEthereum.BUDGET_INCENTIVE_SAFE),
      proposal.INCENTIVE_BUDGET_USDT_ALLOWANCE(),
      'unexpected Incentive Budget Safe USDT allowance'
    );
  }

  function test_setBaseBridgeDestination() public {
    IAaveGhoCcipBridge bridge = IAaveGhoCcipBridge(GhoEthereum.GHO_CCIP_BRIDGE);
    IAaveGhoCcipBridge.RemoteChainConfig memory config = bridge.getDestinationRemoteConfig(
      CCIPChainSelectors.BASE
    );
    assertEq(config.destination, new bytes(0));

    executePayload(vm, address(proposal));

    config = bridge.getDestinationRemoteConfig(CCIPChainSelectors.BASE);
    assertEq(config.destination, abi.encode(GhoBase.GHO_CCIP_BRIDGE));
    assertEq(config.extraArgsOverride, new bytes(0));
    assertEq(config.gasLimit, proposal.BASE_BRIDGE_GAS_LIMIT());
  }
}
