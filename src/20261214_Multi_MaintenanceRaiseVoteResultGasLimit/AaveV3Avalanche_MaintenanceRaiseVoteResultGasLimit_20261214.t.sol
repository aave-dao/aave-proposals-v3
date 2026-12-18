// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Avalanche} from 'aave-address-book/AaveV3Avalanche.sol';
import {GovernanceV3Avalanche} from 'aave-address-book/GovernanceV3Avalanche.sol';
import {IPool} from 'aave-address-book/AaveV3.sol';
import {IVotingMachine} from 'src/interfaces/IVotingMachine.sol';
import {AaveV3Avalanche_MaintenanceRaiseVoteResultGasLimit_20261214} from './AaveV3Avalanche_MaintenanceRaiseVoteResultGasLimit_20261214.sol';
import {MaintenanceRaiseVoteResultGasLimitTestBase, IGasLimitProposal} from './MaintenanceRaiseVoteResultGasLimitTestBase.sol';

/**
 * @dev Test for AaveV3Avalanche_MaintenanceRaiseVoteResultGasLimit_20261214
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261214_Multi_MaintenanceRaiseVoteResultGasLimit/AaveV3Avalanche_MaintenanceRaiseVoteResultGasLimit_20261214.t.sol -vv
 */
/// forge-config: default.isolate = true
contract AaveV3Avalanche_MaintenanceRaiseVoteResultGasLimit_20261214_Test is
  MaintenanceRaiseVoteResultGasLimitTestBase
{
  function _createFork() internal override {
    vm.createSelectFork(vm.rpcUrl('avalanche'), 103088593);
  }

  function _deployProposal() internal override returns (IGasLimitProposal) {
    return
      IGasLimitProposal(address(new AaveV3Avalanche_MaintenanceRaiseVoteResultGasLimit_20261214()));
  }

  function _POOL() internal pure override returns (IPool) {
    return AaveV3Avalanche.POOL;
  }

  function _VOTING_MACHINE() internal pure override returns (IVotingMachine) {
    return IVotingMachine(GovernanceV3Avalanche.VOTING_MACHINE);
  }

  function _EXECUTOR_LVL_1() internal pure override returns (address) {
    return GovernanceV3Avalanche.EXECUTOR_LVL_1;
  }

  function _reportName() internal pure override returns (string memory) {
    return 'AaveV3Avalanche_MaintenanceRaiseVoteResultGasLimit_20261214';
  }
}
