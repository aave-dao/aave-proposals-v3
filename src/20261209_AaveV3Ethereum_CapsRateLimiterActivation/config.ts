import {ConfigFile} from '../../generator/types';
export const config: ConfigFile = {
  rootOptions: {
    markets: ['AaveV3Ethereum'],
    title: 'Caps Rate Limiter Activation on Aave V3 Ethereum Core',
    shortName: 'CapsRateLimiterActivation',
    date: '20261209',
    author: 'LlamaRisk',
    discussion: 'https://governance.aave.com/t/arfc-dynamic-caps-oracle-rate-limiter/26219',
    snapshot:
      'https://snapshot.box/#/s:aavedao.eth/proposal/0xd80bf15385e4f525108133bee1460b1907aabd1013b67821936fd52f3140793d',
    votingNetwork: 'AVALANCHE',
  },
  marketOptions: {AaveV3Ethereum: {configs: {OTHERS: {}}, cache: {blockNumber: 26594313}}},
};
