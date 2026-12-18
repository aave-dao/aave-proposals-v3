// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GhoAvalanche} from 'aave-address-book/GhoAvalanche.sol';

import {RemoteGSMLaunchXLayerFacilitatorProposalBase} from './setup/RemoteGSMLaunchXLayerFacilitatorProposalBase.sol';

/**
 * @title Remote GSM Launch: XLayer
 * @author TokenLogic
 * - Snapshot: https://snapshot.org/#/s:aavedao.eth/proposal/0x97fbbf6a43492e890cdd1ae0d40c9397bb46c5bf00a2a7f12613681410e7cd04
 * - Discussion: https://governance.aave.com/t/arfc-deploy-remotegsm-for-gho-on-x-layer/23178
 */
contract AaveV3Avalanche_RemoteGSMLaunchXLayer_20260729 is
  RemoteGSMLaunchXLayerFacilitatorProposalBase
{
  function GHO_TOKEN() public pure override returns (address) {
    return GhoAvalanche.GHO_TOKEN;
  }

  function GHO_CCIP_TOKEN_POOL() public pure override returns (address) {
    return GhoAvalanche.GHO_CCIP_TOKEN_POOL;
  }
}
