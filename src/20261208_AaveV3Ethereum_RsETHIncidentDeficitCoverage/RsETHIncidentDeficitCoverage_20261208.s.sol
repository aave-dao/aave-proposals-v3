// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {console2} from 'forge-std/console2.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {EthereumScript} from 'solidity-utils/contracts/utils/ScriptUtils.sol';
import {AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208} from './AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208.sol';
import {AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208} from './AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.sol';

/**
 * @dev Deploy Ethereum
 * deploy-command: make deploy-ledger contract=src/20261208_AaveV3Ethereum_RsETHIncidentDeficitCoverage/RsETHIncidentDeficitCoverage_20261208.s.sol:DeployEthereum chain=mainnet
 * verify-command: FOUNDRY_PROFILE=deploy npx catapulta-verify -b broadcast/RsETHIncidentDeficitCoverage_20261208.s.sol/1/run-latest.json
 */
contract DeployEthereum is EthereumScript {
  function run() external broadcast {
    address trialPayload = GovV3Helpers.deployDeterministic(
      type(AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208).creationCode
    );
    address payload = GovV3Helpers.deployDeterministic(
      type(AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208).creationCode
    );

    console2.log('Recovery Guardian Safe transactions (value: 0, operation: 1, DELEGATECALL)');
    console2.log('1. trial coverage to:', trialPayload);
    console2.log('2. full coverage to:', payload);
    console2.log('data:');
    console2.logBytes(abi.encodeCall(IProposalGenericExecutor.execute, ()));
  }
}
