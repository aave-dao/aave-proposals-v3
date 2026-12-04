// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {Math} from 'openzeppelin-contracts/contracts/utils/math/Math.sol';
import {AaveV3Optimism, AaveV3OptimismAssets} from 'aave-address-book/AaveV3Optimism.sol';
import {MiscOptimism} from 'aave-address-book/MiscOptimism.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Optimism_November2026FundingUpdate_20261118} from './AaveV3Optimism_November2026FundingUpdate_20261118.sol';

/**
 * @dev Test for AaveV3Optimism_November2026FundingUpdate_20261118
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261118_Multi_November2026FundingUpdate/AaveV3Optimism_November2026FundingUpdate_20261118.t.sol -vv
 */
contract AaveV3Optimism_November2026FundingUpdate_20261118_Test is ProtocolV3TestBase {
  AaveV3Optimism_November2026FundingUpdate_20261118 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('optimism'), 160410688);
    proposal = new AaveV3Optimism_November2026FundingUpdate_20261118();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Optimism_November2026FundingUpdate_20261118',
      AaveV3Optimism.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Optimism.POOL, address(proposal), updatedAssets);
  }

  function test_afcAllowances() public {
    address[4] memory tokens = [
      AaveV3OptimismAssets.WETH_UNDERLYING,
      AaveV3OptimismAssets.wstETH_UNDERLYING,
      AaveV3OptimismAssets.USDCn_UNDERLYING,
      AaveV3OptimismAssets.DAI_UNDERLYING
    ];
    uint256[4] memory allowances = [
      proposal.AFC_WETH_ALLOWANCE(),
      proposal.AFC_WSTETH_ALLOWANCE(),
      proposal.AFC_USDC_ALLOWANCE(),
      proposal.AFC_DAI_ALLOWANCE()
    ];

    for (uint256 i = 0; i < tokens.length; i++) {
      assertNotEq(
        IERC20(tokens[i]).allowance(address(AaveV3Optimism.COLLECTOR), MiscOptimism.AFC_SAFE),
        allowances[i],
        'AFC allowance should change with this payload'
      );
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Optimism.COLLECTOR), MiscOptimism.AFC_SAFE),
        allowances[i],
        'unexpected AFC allowance'
      );
    }
  }

  function test_bridges() public {
    address[3] memory tokens = [
      AaveV3OptimismAssets.WBTC_UNDERLYING,
      AaveV3OptimismAssets.USDCe_UNDERLYING,
      AaveV3OptimismAssets.USDT_UNDERLYING
    ];
    address[3] memory aTokens = [
      AaveV3OptimismAssets.WBTC_A_TOKEN,
      AaveV3OptimismAssets.USDCe_A_TOKEN,
      AaveV3OptimismAssets.USDT_A_TOKEN
    ];
    uint256[3] memory expectedAmounts;
    uint256[3] memory aTokenBalancesAfter;
    uint256[3] memory adapterBalancesBefore;

    for (uint256 i = 0; i < tokens.length; i++) {
      uint256 aTokenBalance = IERC20(aTokens[i]).balanceOf(address(AaveV3Optimism.COLLECTOR));
      uint256 withdrawable = Math.min(
        aTokenBalance,
        AaveV3Optimism.POOL.getVirtualUnderlyingBalance(tokens[i])
      );
      expectedAmounts[i] =
        IERC20(tokens[i]).balanceOf(address(AaveV3Optimism.COLLECTOR)) +
        withdrawable;
      aTokenBalancesAfter[i] = aTokenBalance - withdrawable;
      adapterBalancesBefore[i] = IERC20(tokens[i]).balanceOf(MiscOptimism.AAVE_OPT_ETH_BRIDGE);
    }

    vm.recordLogs();
    executePayload(vm, address(proposal));
    Vm.Log[] memory logs = vm.getRecordedLogs();

    for (uint256 i = 0; i < tokens.length; i++) {
      assertGt(expectedAmounts[i], 0, 'collector should hold assets to bridge');
      assertApproxEqAbs(
        _bridgedAmount(logs, tokens[i]),
        expectedAmounts[i],
        1,
        'unexpected bridged amount'
      );
      assertEq(
        IERC20(tokens[i]).balanceOf(address(AaveV3Optimism.COLLECTOR)),
        0,
        'collector should hold no underlying'
      );
      assertApproxEqAbs(
        IERC20(aTokens[i]).balanceOf(address(AaveV3Optimism.COLLECTOR)),
        aTokenBalancesAfter[i],
        1,
        'collector should only keep the aTokens the pool cannot withdraw'
      );
      assertEq(
        IERC20(tokens[i]).balanceOf(MiscOptimism.AAVE_OPT_ETH_BRIDGE),
        adapterBalancesBefore[i],
        'bridge adapter should not keep any tokens'
      );
    }
  }

  function _bridgedAmount(Vm.Log[] memory logs, address token) internal pure returns (uint256) {
    for (uint256 i = 0; i < logs.length; i++) {
      if (
        logs[i].emitter == MiscOptimism.AAVE_OPT_ETH_BRIDGE &&
        logs[i].topics[0] == keccak256('Bridge(address,uint256)') &&
        address(uint160(uint256(logs[i].topics[1]))) == token
      ) {
        return abi.decode(logs[i].data, (uint256));
      }
    }
    return 0;
  }
}
