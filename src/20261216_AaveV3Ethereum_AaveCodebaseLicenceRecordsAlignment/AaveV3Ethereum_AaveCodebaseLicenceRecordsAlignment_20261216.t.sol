// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Ethereum} from 'aave-address-book/AaveV3Ethereum.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment_20261216} from './AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment_20261216.sol';

/**
 * @dev Test for AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment/AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment_20261216.t.sol -vv
 */
contract AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment_20261216_Test is ProtocolV3TestBase {
  event Decision(string agreed);

  AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26643382);
    proposal = new AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment_20261216();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment_20261216',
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

  function test_decisionEmitted() public {
    uint40 payloadId = GovV3Helpers.readyPayload(vm, address(proposal));

    vm.expectEmit(true, true, true, true, GovernanceV3Ethereum.EXECUTOR_LVL_1);
    emit Decision(
      'The Aave DAO approves and ratifies the Specification of the [ARFC] Aave Codebase Licence Records Alignment (https://snapshot.org/#/s:aavedao.eth/proposal/0x6e0ca188b97294860f27ab9cc39b803d7d9d08287a4933380a8f7793d8fe716f), including the following Change Dates: V3.1: 26 July 2029; V3.2: 7 October 2029; V3.3: 23 February 2030; V3.4: 2 July 2030; V3.5: 6 August 2030; V3.6: 8 January 2031; V3.7: 19 April 2031.'
    );
    GovernanceV3Ethereum.PAYLOADS_CONTROLLER.executePayload(payloadId);
  }
}
