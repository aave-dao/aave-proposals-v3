import {ConfigFile} from '../../generator/types';
export const config: ConfigFile = {
  rootOptions: {
    markets: ['AaveV4Ethereum'],
    title: 'Enable Circle Liquidity Buffer Controller',
    shortName: 'EnableCircleLiquidityBufferController',
    date: '20261230',
    author: '@TokenLogic',
    discussion:
      'https://governance.aave.com/t/arfc-enable-liquiditybuffercontroller-sweeps-via-circle-gateway-on-aave-v4-ethereum-core-hub/26469',
    snapshot: 'TODO',
    votingNetwork: 'AVALANCHE',
  },
  marketOptions: {AaveV4Ethereum: {configs: {OTHERS: {}}, cache: {blockNumber: 26744229}}},
};
