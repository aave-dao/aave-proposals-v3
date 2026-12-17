// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import 'forge-std/console.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {IExecutor} from 'aave-address-book/governance-v3/IExecutor.sol';
import {WithChainIdValidation, Create2Utils} from 'solidity-utils/contracts/utils/ScriptUtils.sol';

import {MiscTempo} from './MiscTempo.sol';
import {AaveV4Tempo_AaveV4TempoActivation_20261217} from './AaveV4Tempo_AaveV4TempoActivation_20261217.sol';

/// @dev Local until the solidity-utils this repository pins ships `TempoScript`.
abstract contract TempoScript is WithChainIdValidation(4217) {}

/**
 * @dev Deploy Tempo
 * deploy-command: FOUNDRY_PROFILE=deploy forge script src/20261217_AaveV4Tempo_AaveV4TempoActivation/AaveV4TempoActivation_20261217.s.sol:DeployTempo --rpc-url tempo --account ${ACCOUNT_NAME} --sender ${SENDER} --legacy --gas-estimate-multiplier 105 --slow --broadcast --verify --verifier sourcify --verifier-url https://contracts.tempo.xyz/ -vvvv
 * verify-command: FOUNDRY_PROFILE=deploy forge verify-contract ${PAYLOAD} src/20261217_AaveV4Tempo_AaveV4TempoActivation/AaveV4Tempo_AaveV4TempoActivation_20261217.sol:AaveV4Tempo_AaveV4TempoActivation_20261217 --chain 4217 --verifier sourcify --verifier-url https://contracts.tempo.xyz/
 *
 * The payload is executed by the Security Council Safe through its Executor, not by a
 * PayloadsController, so there is no CreateProposal step. The script prints that Safe transaction.
 */
contract DeployTempo is TempoScript {
  function run() external broadcast {
    bytes memory creationCode = type(AaveV4Tempo_AaveV4TempoActivation_20261217).creationCode;
    console.log('predicted payload', Create2Utils.computeCreate2Address('v1', creationCode));

    address payload = GovV3Helpers.deployDeterministic(creationCode);

    bytes memory safeTxData = abi.encodeCall(
      IExecutor.executeTransaction,
      (payload, 0, 'execute()', '', true)
    );

    console.log('payload', payload);
    console.log('Safe tx: to Executor', MiscTempo.V4_SECURITY_COUNCIL_EXECUTOR);
    console.log('Safe tx: value 0, Safe operation = Call (0), NOT DelegateCall');
    console.log(
      'Safe tx: data = executeTransaction(payload, 0, "execute()", "", withDelegatecall = true);'
    );
    console.log('the Executor delegatecalls the payload, the Safe itself only calls the Executor');
    console.logBytes(safeTxData);
  }
}
