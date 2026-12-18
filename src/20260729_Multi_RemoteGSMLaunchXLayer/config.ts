import {ConfigFile} from '../../generator/types';
export const config: ConfigFile = {
  rootOptions: {
    pools: [
      'AaveV3Ethereum',
      'AaveV3Arbitrum',
      'AaveV3Avalanche',
      'AaveV3Base',
      'AaveV3Gnosis',
      'AaveV3Mantle',
      'AaveV3Plasma',
      'AaveV3Monad',
      'AaveV3XLayer',
      'AaveV3Ink',
    ],
    title: 'Remote GSM Launch: XLayer',
    shortName: 'RemoteGSMLaunchXLayer',
    date: '20260729',
    author: 'TokenLogic',
    discussion: 'https://governance.aave.com/t/arfc-deploy-remotegsm-for-gho-on-x-layer/23178',
    snapshot:
      'https://snapshot.org/#/s:aavedao.eth/proposal/0x97fbbf6a43492e890cdd1ae0d40c9397bb46c5bf00a2a7f12613681410e7cd04',
    votingNetwork: 'AVALANCHE',
  },
  poolOptions: {
    AaveV3Ethereum: {configs: {}, cache: {blockNumber: 26624986}},
    AaveV3Arbitrum: {configs: {OTHERS: {}}, cache: {blockNumber: 533089098}},
    AaveV3Avalanche: {configs: {OTHERS: {}}, cache: {blockNumber: 103045423}},
    AaveV3Base: {configs: {OTHERS: {}}, cache: {blockNumber: 70092188}},
    AaveV3Gnosis: {configs: {OTHERS: {}}, cache: {blockNumber: 49776191}},
    AaveV3Mantle: {configs: {OTHERS: {}}, cache: {blockNumber: 104539251}},
    AaveV3Plasma: {configs: {OTHERS: {}}, cache: {blockNumber: 40233133}},
    AaveV3Monad: {configs: {OTHERS: {}}, cache: {blockNumber: 130584738}},
    AaveV3XLayer: {configs: {OTHERS: {}}, cache: {blockNumber: 78439777}},
    AaveV3Ink: {configs: {OTHERS: {}}, cache: {blockNumber: 63710402}},
  },
};
