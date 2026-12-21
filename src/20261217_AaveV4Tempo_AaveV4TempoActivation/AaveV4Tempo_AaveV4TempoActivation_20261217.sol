// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {IHub} from 'aave-v4/hub/interfaces/IHub.sol';
import {Roles} from 'aave-v4/deployments/utils/libraries/Roles.sol';
import {IOwnable2Step} from 'src/interfaces/IOwnable2Step.sol';

import {AaveV4Tempo, AaveV4TempoHubs, AaveV4TempoTokenizationSpokes} from 'aave-address-book/AaveV4Tempo.sol';
import {MiscTempo} from 'aave-address-book/MiscTempo.sol';

/**
 * @title Aave V4 Tempo Activation
 * @author Aave Labs
 * - Discussion: https://governance.aave.com/t/arfc-aave-v4-deployment-on-tempo/25857
 * @dev To be executed by the Security Council Executor, which must be the pending owner of the Risk
 * Steward and hold ACCESS_MANAGER_ADMIN_ROLE and HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE on the
 * AccessManager and DEFAULT_ADMIN_ROLE on the ACL manager. The OUSD TokenizationSpoke stays halted.
 */
contract AaveV4Tempo_AaveV4TempoActivation_20261217 is IProposalGenericExecutor {
  function execute() external override {
    IOwnable2Step(AaveV4Tempo.RISK_STEWARD).acceptOwnership();

    AaveV4Tempo.ACCESS_MANAGER.grantRole({
      roleId: Roles.HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE,
      account: AaveV4Tempo.RISK_STEWARD,
      executionDelay: 0
    });
    AaveV4Tempo.ACCESS_MANAGER.grantRole({
      roleId: Roles.SPOKE_CONFIGURATOR_DOMAIN_ADMIN_ROLE,
      account: AaveV4Tempo.RISK_STEWARD,
      executionDelay: 0
    });
    MiscTempo.ACL_MANAGER.addRiskAdmin(AaveV4Tempo.RISK_STEWARD);

    _unhaltHub(AaveV4TempoHubs.CORE_HUB);
  }

  function _unhaltHub(IHub hub) internal {
    uint256 assetCount = hub.getAssetCount();
    for (uint256 assetId; assetId < assetCount; ++assetId) {
      _unhaltAsset(hub, assetId);
    }
  }

  function _unhaltAsset(IHub hub, uint256 assetId) internal {
    uint256 spokeCount = hub.getSpokeCount(assetId);

    for (uint256 spokeId; spokeId < spokeCount; ++spokeId) {
      address spoke = hub.getSpokeAddress({assetId: assetId, index: spokeId});
      // left halted as a precaution, the Security Council enables it later
      if (spoke == address(AaveV4TempoTokenizationSpokes.CORE_OUSD_TOKENIZATION_SPOKE)) continue;
      AaveV4Tempo.HUB_CONFIGURATOR.updateSpokeHalted({
        hub: address(hub),
        assetId: assetId,
        spoke: spoke,
        halted: false
      });
    }
  }
}
