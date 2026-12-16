import {ConfigFile} from '../../generator/types';
export const config: ConfigFile = {
  rootOptions: {
    configFile: 'src/20261216_AaveV3EthereumLido_CertoraAaveSecurityPartnership/config.ts',
    force: true,
    markets: ['AaveV3EthereumLido'],
    title: 'Certora <> Aave Security Partnership 2026-2027',
    shortName: 'CertoraAaveSecurityPartnership',
    date: '20261216',
    author: 'Certora (implemented by Aave Labs)',
    discussion:
      'https://governance.aave.com/t/arfc-certora-aave-security-partnership-2026-2027/26691',
    snapshot:
      'https://snapshot.org/#/s:aavedao.eth/proposal/0x52744b5b9d1f4a9cc9a95830244251e7f0f373928d38844d9ed03035eb5bcd02',
    votingNetwork: 'AVALANCHE',
  },
  marketOptions: {AaveV3EthereumLido: {configs: {OTHERS: {}}, cache: {blockNumber: 26642844}}},
};
