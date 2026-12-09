// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Avalanche, AaveV3AvalancheAssets} from 'aave-address-book/AaveV3Avalanche.sol';
import {AaveV2AvalancheAssets} from 'aave-address-book/AaveV2Avalanche.sol';
import {MiscAvalanche} from 'aave-address-book/MiscAvalanche.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Avalanche_November2026FundingUpdate_20261118} from './AaveV3Avalanche_November2026FundingUpdate_20261118.sol';

/**
 * @dev Test for AaveV3Avalanche_November2026FundingUpdate_20261118
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261118_Multi_November2026FundingUpdate/AaveV3Avalanche_November2026FundingUpdate_20261118.t.sol -vv
 */
contract AaveV3Avalanche_November2026FundingUpdate_20261118_Test is ProtocolV3TestBase {
  AaveV3Avalanche_November2026FundingUpdate_20261118 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('avalanche'), 102321960);
    proposal = new AaveV3Avalanche_November2026FundingUpdate_20261118();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Avalanche_November2026FundingUpdate_20261118',
      AaveV3Avalanche.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Avalanche.POOL, address(proposal), updatedAssets);
  }

  function test_aaveLabsAllowances() public {
    address[9] memory tokens = [
      AaveV2AvalancheAssets.DAIe_UNDERLYING,
      AaveV2AvalancheAssets.USDCe_UNDERLYING,
      AaveV3AvalancheAssets.USDC_UNDERLYING,
      AaveV2AvalancheAssets.USDTe_UNDERLYING,
      AaveV3AvalancheAssets.USDt_UNDERLYING,
      AaveV3AvalancheAssets.WETHe_UNDERLYING,
      AaveV3AvalancheAssets.WBTCe_UNDERLYING,
      AaveV3AvalancheAssets.BTCb_UNDERLYING,
      AaveV3AvalancheAssets.GHO_UNDERLYING
    ];
    uint256[9] memory allowances = [
      proposal.AAVE_LABS_DAIE_ALLOWANCE(),
      proposal.AAVE_LABS_USDCE_ALLOWANCE(),
      proposal.AAVE_LABS_USDC_ALLOWANCE(),
      proposal.AAVE_LABS_USDTE_ALLOWANCE(),
      proposal.AAVE_LABS_USDT_ALLOWANCE(),
      proposal.AAVE_LABS_WETHE_ALLOWANCE(),
      proposal.AAVE_LABS_WBTCE_ALLOWANCE(),
      proposal.AAVE_LABS_BTCB_ALLOWANCE(),
      proposal.AAVE_LABS_GHO_ALLOWANCE()
    ];

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(
          address(AaveV3Avalanche.COLLECTOR),
          MiscAvalanche.AAVE_LABS_FUNDING_RECEIVER
        ),
        0,
        'Aave Labs should have no allowance before execution'
      );
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(
          address(AaveV3Avalanche.COLLECTOR),
          MiscAvalanche.AAVE_LABS_FUNDING_RECEIVER
        ),
        allowances[i],
        'unexpected Aave Labs allowance'
      );
    }
  }
}
