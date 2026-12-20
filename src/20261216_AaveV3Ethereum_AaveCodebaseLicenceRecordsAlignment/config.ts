import {ConfigFile} from '../../generator/types';
export const config: ConfigFile = {
  rootOptions: {
    configFile: 'src/20261216_AaveV3Ethereum_AaveCodebaseLicenceRecordsAlignment/config.ts',
    force: true,
    markets: ['AaveV3Ethereum'],
    title: 'Aave Codebase Licence Records Alignment',
    shortName: 'AaveCodebaseLicenceRecordsAlignment',
    date: '20261216',
    author: 'Aave Labs',
    discussion: 'https://governance.aave.com/t/arfc-aave-codebase-licence-records-alignment/26571',
    snapshot:
      'https://snapshot.org/#/s:aavedao.eth/proposal/0x6e0ca188b97294860f27ab9cc39b803d7d9d08287a4933380a8f7793d8fe716f',
    votingNetwork: 'AVALANCHE',
  },
  marketOptions: {AaveV3Ethereum: {configs: {OTHERS: {}}, cache: {blockNumber: 26643382}}},
};
