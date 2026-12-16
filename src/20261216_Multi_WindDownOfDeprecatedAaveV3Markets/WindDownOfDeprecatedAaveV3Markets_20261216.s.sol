// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovV3Helpers, IPayloadsControllerCore, PayloadsControllerUtils} from 'aave-helpers/src/GovV3Helpers.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';

import {EthereumScript, ScrollScript, MetisScript, SoneiumScript, SonicScript} from 'solidity-utils/contracts/utils/ScriptUtils.sol';
import {AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216} from './AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216.sol';
import {AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216} from './AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216.sol';
import {AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216} from './AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216.sol';
import {AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216} from './AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216.sol';
import {AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216} from './AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216.sol';

/**
 * @dev Deploy Scroll
 * deploy-command: make deploy-ledger contract=src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/WindDownOfDeprecatedAaveV3Markets_20261216.s.sol:DeployScroll chain=scroll
 * verify-command: FOUNDRY_PROFILE=deploy npx catapulta-verify -b broadcast/WindDownOfDeprecatedAaveV3Markets_20261216.s.sol/534352/run-latest.json
 */
contract DeployScroll is ScrollScript {
  function run() external broadcast {
    // deploy payloads
    address payload0 = GovV3Helpers.deployDeterministic(
      type(AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216).creationCode
    );

    // compose action
    IPayloadsControllerCore.ExecutionAction[]
      memory actions = new IPayloadsControllerCore.ExecutionAction[](1);
    actions[0] = GovV3Helpers.buildAction(payload0);

    // register action at payloadsController
    GovV3Helpers.createPayload(actions);
  }
}

/**
 * @dev Deploy Metis
 * deploy-command: make deploy-ledger contract=src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/WindDownOfDeprecatedAaveV3Markets_20261216.s.sol:DeployMetis chain=metis
 * verify-command: FOUNDRY_PROFILE=deploy npx catapulta-verify -b broadcast/WindDownOfDeprecatedAaveV3Markets_20261216.s.sol/1088/run-latest.json
 */
contract DeployMetis is MetisScript {
  function run() external broadcast {
    // deploy payloads
    address payload0 = GovV3Helpers.deployDeterministic(
      type(AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216).creationCode
    );

    // compose action
    IPayloadsControllerCore.ExecutionAction[]
      memory actions = new IPayloadsControllerCore.ExecutionAction[](1);
    actions[0] = GovV3Helpers.buildAction(payload0);

    // register action at payloadsController
    GovV3Helpers.createPayload(actions);
  }
}

/**
 * @dev Deploy Soneium
 * deploy-command: make deploy-ledger contract=src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/WindDownOfDeprecatedAaveV3Markets_20261216.s.sol:DeploySoneium chain=soneium
 * verify-command: FOUNDRY_PROFILE=deploy npx catapulta-verify -b broadcast/WindDownOfDeprecatedAaveV3Markets_20261216.s.sol/1868/run-latest.json
 */
contract DeploySoneium is SoneiumScript {
  function run() external broadcast {
    // deploy payloads
    address payload0 = GovV3Helpers.deployDeterministic(
      type(AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216).creationCode
    );

    // compose action
    IPayloadsControllerCore.ExecutionAction[]
      memory actions = new IPayloadsControllerCore.ExecutionAction[](1);
    actions[0] = GovV3Helpers.buildAction(payload0);

    // register action at payloadsController
    GovV3Helpers.createPayload(actions);
  }
}

/**
 * @dev Deploy Sonic
 * deploy-command: make deploy-ledger contract=src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/WindDownOfDeprecatedAaveV3Markets_20261216.s.sol:DeploySonic chain=sonic
 * verify-command: FOUNDRY_PROFILE=deploy npx catapulta-verify -b broadcast/WindDownOfDeprecatedAaveV3Markets_20261216.s.sol/146/run-latest.json
 */
contract DeploySonic is SonicScript {
  function run() external broadcast {
    // deploy payloads
    address payload0 = GovV3Helpers.deployDeterministic(
      type(AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216).creationCode
    );

    // compose action
    IPayloadsControllerCore.ExecutionAction[]
      memory actions = new IPayloadsControllerCore.ExecutionAction[](1);
    actions[0] = GovV3Helpers.buildAction(payload0);

    // register action at payloadsController
    GovV3Helpers.createPayload(actions);
  }
}

/**
 * @dev Deploy Ethereum
 * deploy-command: make deploy-ledger contract=src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/WindDownOfDeprecatedAaveV3Markets_20261216.s.sol:DeployEthereum chain=mainnet
 * verify-command: FOUNDRY_PROFILE=deploy npx catapulta-verify -b broadcast/WindDownOfDeprecatedAaveV3Markets_20261216.s.sol/1/run-latest.json
 */
contract DeployEthereum is EthereumScript {
  function run() external broadcast {
    // deploy payloads
    address payload0 = GovV3Helpers.deployDeterministic(
      type(AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216).creationCode
    );

    // compose action
    IPayloadsControllerCore.ExecutionAction[]
      memory actions = new IPayloadsControllerCore.ExecutionAction[](1);
    actions[0] = GovV3Helpers.buildAction(payload0);

    // register action at payloadsController
    GovV3Helpers.createPayload(actions);
  }
}

/**
 * @dev Create Proposal
 * command: make deploy-ledger contract=src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/WindDownOfDeprecatedAaveV3Markets_20261216.s.sol:CreateProposal chain=mainnet
 */
contract CreateProposal is EthereumScript {
  function run() external {
    // create payloads
    PayloadsControllerUtils.Payload[] memory payloads = new PayloadsControllerUtils.Payload[](6);

    // compose actions for validation
    {
      IPayloadsControllerCore.ExecutionAction[]
        memory actionsScroll = new IPayloadsControllerCore.ExecutionAction[](1);
      actionsScroll[0] = GovV3Helpers.buildAction(
        type(AaveV3Scroll_WindDownOfDeprecatedAaveV3Markets_20261216).creationCode
      );
      payloads[0] = GovV3Helpers.buildScrollPayload(vm, actionsScroll);
    }

    {
      IPayloadsControllerCore.ExecutionAction[]
        memory actionsMetis = new IPayloadsControllerCore.ExecutionAction[](1);
      actionsMetis[0] = GovV3Helpers.buildAction(
        type(AaveV3Metis_WindDownOfDeprecatedAaveV3Markets_20261216).creationCode
      );
      payloads[1] = GovV3Helpers.buildMetisPayload(vm, actionsMetis);
    }

    {
      IPayloadsControllerCore.ExecutionAction[]
        memory actionsZkSync = new IPayloadsControllerCore.ExecutionAction[](1);
      actionsZkSync[0] = GovV3Helpers.buildActionZkSync(
        vm,
        'AaveV3ZkSync_WindDownOfDeprecatedAaveV3Markets_20261216'
      );
      payloads[2] = GovV3Helpers.buildZkSyncPayload(vm, actionsZkSync);
    }

    {
      IPayloadsControllerCore.ExecutionAction[]
        memory actionsSoneium = new IPayloadsControllerCore.ExecutionAction[](1);
      actionsSoneium[0] = GovV3Helpers.buildAction(
        type(AaveV3Soneium_WindDownOfDeprecatedAaveV3Markets_20261216).creationCode
      );
      payloads[3] = GovV3Helpers.buildSoneiumPayload(vm, actionsSoneium);
    }

    {
      IPayloadsControllerCore.ExecutionAction[]
        memory actionsSonic = new IPayloadsControllerCore.ExecutionAction[](1);
      actionsSonic[0] = GovV3Helpers.buildAction(
        type(AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216).creationCode
      );
      payloads[4] = GovV3Helpers.buildSonicPayload(vm, actionsSonic);
    }

    {
      IPayloadsControllerCore.ExecutionAction[]
        memory actionsEthereum = new IPayloadsControllerCore.ExecutionAction[](1);
      actionsEthereum[0] = GovV3Helpers.buildAction(
        type(AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216).creationCode
      );
      payloads[5] = GovV3Helpers.buildMainnetPayload(vm, actionsEthereum);
    }

    // create proposal
    vm.startBroadcast();
    GovV3Helpers.createProposal(
      vm,
      payloads,
      GovernanceV3Ethereum.VOTING_PORTAL_ETH_AVAX,
      GovV3Helpers.ipfsHashFile(
        vm,
        'src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/WindDownOfDeprecatedAaveV3Markets.md'
      )
    );
  }
}
