import {ConfigFile} from '../../generator/types';
export const config: ConfigFile = {
  rootOptions: {
    markets: ['AaveV3Ethereum'],
    title: 'Launch sGHO Cross-Chain: Ethereum sGHO Upgrade',
    shortName: 'SGhoUpgrade',
    date: '20261216',
    author: 'Aave Labs',
    discussion: 'https://governance.aave.com/t/arfc-launch-sgho-cross-chain/25217/7',
    snapshot:
      'https://snapshot.org/#/aavedao.eth/proposal/0xb1d38e7e1ba56f867badf45154f949d3366c86f7043931482af944d2779168a6',
    votingNetwork: 'AVALANCHE',
  },
  marketOptions: {AaveV3Ethereum: {configs: {OTHERS: {}}, cache: {blockNumber: 26649219}}},
};
