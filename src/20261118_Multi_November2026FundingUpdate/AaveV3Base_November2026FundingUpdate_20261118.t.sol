// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Base, AaveV3BaseAssets} from 'aave-address-book/AaveV3Base.sol';
import {GhoBase} from 'aave-address-book/GhoBase.sol';
import {GovernanceV3Base} from 'aave-address-book/GovernanceV3Base.sol';
import {MiscBase} from 'aave-address-book/MiscBase.sol';
import {IAaveGhoCcipBridge} from 'aave-helpers/src/bridges/ccip/interfaces/IAaveGhoCcipBridge.sol';
import {CCIPChainSelectors} from 'src/helpers/gho-launch/constants/CCIPChainSelectors.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Base_November2026FundingUpdate_20261118} from './AaveV3Base_November2026FundingUpdate_20261118.sol';

/**
 * @dev Test for AaveV3Base_November2026FundingUpdate_20261118
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261118_Multi_November2026FundingUpdate/AaveV3Base_November2026FundingUpdate_20261118.t.sol -vv
 */
contract AaveV3Base_November2026FundingUpdate_20261118_Test is ProtocolV3TestBase {
  AaveV3Base_November2026FundingUpdate_20261118 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('base'), 67419136);
    proposal = new AaveV3Base_November2026FundingUpdate_20261118();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Base_November2026FundingUpdate_20261118',
      AaveV3Base.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Base.POOL, address(proposal), updatedAssets);
  }

  function test_afcAllowances() public {
    address[7] memory tokens = [
      AaveV3BaseAssets.WETH_UNDERLYING,
      AaveV3BaseAssets.weETH_UNDERLYING,
      AaveV3BaseAssets.cbETH_UNDERLYING,
      AaveV3BaseAssets.wstETH_UNDERLYING,
      AaveV3BaseAssets.cbBTC_UNDERLYING,
      AaveV3BaseAssets.USDbC_UNDERLYING,
      AaveV3BaseAssets.USDC_UNDERLYING
    ];
    uint256[7] memory allowances = [
      proposal.AFC_WETH_ALLOWANCE(),
      proposal.AFC_WEETH_ALLOWANCE(),
      proposal.AFC_CBETH_ALLOWANCE(),
      proposal.AFC_WSTETH_ALLOWANCE(),
      proposal.AFC_CBBTC_ALLOWANCE(),
      proposal.AFC_USDBC_ALLOWANCE(),
      proposal.AFC_USDC_ALLOWANCE()
    ];
    uint256[7] memory allowancesBefore = [uint256(18.965631 ether), 0, 0, 0, 0, 0, 0];

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Base.COLLECTOR), MiscBase.AFC_SAFE),
        allowancesBefore[i],
        'unexpected AFC allowance before execution'
      );
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Base.COLLECTOR), MiscBase.AFC_SAFE),
        allowances[i],
        'unexpected AFC allowance'
      );
    }
  }

  function test_cancelAfcUsdcAllowance() public {
    assertGt(
      IERC20(AaveV3BaseAssets.USDC_A_TOKEN).allowance(
        address(AaveV3Base.COLLECTOR),
        MiscBase.AFC_SAFE
      ),
      0,
      'AFC should have an aBasUSDC allowance before execution'
    );

    executePayload(vm, address(proposal));

    assertEq(
      IERC20(AaveV3BaseAssets.USDC_A_TOKEN).allowance(
        address(AaveV3Base.COLLECTOR),
        MiscBase.AFC_SAFE
      ),
      0,
      'AFC aBasUSDC allowance should be cancelled'
    );
  }

  function test_wrapEth() public {
    uint256 ethBalanceBefore = address(AaveV3Base.COLLECTOR).balance;
    uint256 wethBalanceBefore = IERC20(AaveV3BaseAssets.WETH_UNDERLYING).balanceOf(
      address(AaveV3Base.COLLECTOR)
    );
    assertGt(ethBalanceBefore, 0, 'collector should hold ETH to wrap');

    executePayload(vm, address(proposal));

    assertEq(address(AaveV3Base.COLLECTOR).balance, 0, 'collector should hold no ETH');
    assertEq(
      IERC20(AaveV3BaseAssets.WETH_UNDERLYING).balanceOf(address(AaveV3Base.COLLECTOR)),
      wethBalanceBefore + ethBalanceBefore,
      'collector should hold the wrapped ETH as WETH'
    );
    assertLe(
      IERC20(AaveV3BaseAssets.WETH_UNDERLYING).balanceOf(address(AaveV3Base.COLLECTOR)),
      proposal.AFC_WETH_ALLOWANCE(),
      'WETH allowance should cover the wrapped balance'
    );
  }

  function test_bridgeGho() public {
    IERC20 gho = IERC20(AaveV3BaseAssets.GHO_UNDERLYING);
    uint256 balance = gho.balanceOf(address(AaveV3Base.COLLECTOR));
    assertGt(balance, 0, 'collector should hold GHO to bridge');
    uint256 fee = IAaveGhoCcipBridge(GhoBase.GHO_CCIP_BRIDGE).quoteBridge(
      CCIPChainSelectors.ETHEREUM,
      balance,
      address(gho)
    );
    assertGt(fee, 0, 'bridge fee should be paid in GHO');
    assertGt(balance - fee, 0, 'should bridge GHO');

    vm.expectEmit(false, true, true, true, GhoBase.GHO_CCIP_BRIDGE);
    emit IAaveGhoCcipBridge.BridgeMessageInitiated(
      bytes32(0),
      CCIPChainSelectors.ETHEREUM,
      GovernanceV3Base.EXECUTOR_LVL_1,
      balance - fee
    );

    executePayload(vm, address(proposal));

    assertEq(gho.balanceOf(address(AaveV3Base.COLLECTOR)), 0, 'collector should hold no GHO');
  }
}
