import {ConfigFile} from '../../generator/types';
export const config: ConfigFile = {
  rootOptions: {
    configFile: 'src/20261214_Multi_MaintenanceRaiseVoteResultGasLimit/config.ts',
    force: true,
    markets: ['AaveV3Polygon', 'AaveV3Avalanche'],
    title: 'Maintenance: Raise Vote Result Gas Limit on Avalanche and Polygon Voting Machines',
    shortName: 'MaintenanceRaiseVoteResultGasLimit',
    date: '20261214',
    author: 'Aave Labs',
    discussion: 'https://governance.aave.com/t/TODO',
    snapshot: 'direct-to-aip',
    votingNetwork: 'AVALANCHE',
  },
  marketOptions: {
    AaveV3Polygon: {configs: {OTHERS: {}}, cache: {blockNumber: 99031753}},
    AaveV3Avalanche: {configs: {OTHERS: {}}, cache: {blockNumber: 103088593}},
  },
};
