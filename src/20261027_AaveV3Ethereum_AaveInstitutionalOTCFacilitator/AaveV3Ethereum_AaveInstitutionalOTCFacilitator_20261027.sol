// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GhoEthereum} from 'aave-address-book/GhoEthereum.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {IGhoBucketSteward} from 'src/interfaces/IGhoBucketSteward.sol';
import {IGhoDirectFacilitator} from 'src/interfaces/IGhoDirectFacilitator.sol';
import {IGhoToken} from 'src/interfaces/IGhoToken.sol';

/**
 * @title Aave Institutional - GHO Direct Facilitator
 * @author TokenLogic
 * - Snapshot: https://snapshot.org/#/s:aavedao.eth/proposal/0x194bd11500117aa7e0940bd0886a421a7658888af2cd04d82e07848afb8e3b79
 * - Discussion: https://governance.aave.com/t/arfc-aave-institutional/25692
 */
contract AaveV3Ethereum_AaveInstitutionalOTCFacilitator_20261027 is IProposalGenericExecutor {
  string public constant AAVE_INSTITUTIONAL_FACILITATOR_NAME =
    'GhoDirectFacilitator Aave Institutional';

  uint128 public constant AAVE_INSTITUTIONAL_FACILITATOR_CAPACITY = 25_000_000e18;

  function execute() external {
    IGhoToken(GhoEthereum.GHO_TOKEN).addFacilitator(
      GhoEthereum.GHO_DIRECT_FACILITATOR_AAVE_INSTITUTIONAL,
      AAVE_INSTITUTIONAL_FACILITATOR_NAME,
      AAVE_INSTITUTIONAL_FACILITATOR_CAPACITY
    );

    address[] memory facilitators = new address[](1);
    facilitators[0] = GhoEthereum.GHO_DIRECT_FACILITATOR_AAVE_INSTITUTIONAL;
    IGhoBucketSteward(GhoEthereum.GHO_BUCKET_STEWARD).setControlledFacilitator(facilitators, true);

    IGhoDirectFacilitator facilitator = IGhoDirectFacilitator(
      GhoEthereum.GHO_DIRECT_FACILITATOR_AAVE_INSTITUTIONAL
    );
    facilitator.grantRole(facilitator.MINTER_ROLE(), GhoEthereum.RISK_COUNCIL);
    facilitator.grantRole(facilitator.BURNER_ROLE(), GhoEthereum.RISK_COUNCIL);
  }
}
