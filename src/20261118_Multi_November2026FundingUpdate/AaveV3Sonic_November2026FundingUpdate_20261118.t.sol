// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {AaveV3Sonic, AaveV3SonicAssets} from 'aave-address-book/AaveV3Sonic.sol';
import {MiscSonic} from 'aave-address-book/MiscSonic.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase, ReserveConfig} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Sonic_November2026FundingUpdate_20261118} from './AaveV3Sonic_November2026FundingUpdate_20261118.sol';

/**
 * @dev Test for AaveV3Sonic_November2026FundingUpdate_20261118
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261118_Multi_November2026FundingUpdate/AaveV3Sonic_November2026FundingUpdate_20261118.t.sol -vv
 */
contract AaveV3Sonic_November2026FundingUpdate_20261118_Test is ProtocolV3TestBase {
  AaveV3Sonic_November2026FundingUpdate_20261118 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('sonic'), 83664005);
    proposal = new AaveV3Sonic_November2026FundingUpdate_20261118();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Sonic_November2026FundingUpdate_20261118',
      AaveV3Sonic.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3Sonic.POOL, address(proposal), updatedAssets);
  }

  function test_afcAllowances() public {
    address[4] memory tokens = [
      AaveV3SonicAssets.USDC_UNDERLYING,
      AaveV3SonicAssets.wS_UNDERLYING,
      AaveV3SonicAssets.stS_UNDERLYING,
      AaveV3SonicAssets.WETH_UNDERLYING
    ];
    uint256[4] memory allowances = [
      proposal.AFC_USDC_ALLOWANCE(),
      proposal.AFC_WS_ALLOWANCE(),
      proposal.AFC_STS_ALLOWANCE(),
      proposal.AFC_WETH_ALLOWANCE()
    ];

    for (uint256 i = 0; i < tokens.length; i++) {
      assertNotEq(
        IERC20(tokens[i]).allowance(address(AaveV3Sonic.COLLECTOR), MiscSonic.AFC_SAFE),
        allowances[i],
        'AFC allowance should change with this payload'
      );
    }

    executePayload(vm, address(proposal));

    for (uint256 i = 0; i < tokens.length; i++) {
      assertEq(
        IERC20(tokens[i]).allowance(address(AaveV3Sonic.COLLECTOR), MiscSonic.AFC_SAFE),
        allowances[i],
        'unexpected AFC allowance'
      );
    }
  }
}
