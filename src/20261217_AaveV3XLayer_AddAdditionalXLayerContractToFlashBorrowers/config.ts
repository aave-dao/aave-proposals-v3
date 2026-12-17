import {ConfigFile} from '../../generator/types';
export const config: ConfigFile = {
  rootOptions: {
    configFile: 'src/20261217_AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers/config.ts',
    markets: ['AaveV3XLayer'],
    title: 'Add Additional X Layer Contract to FlashBorrowers',
    shortName: 'AddAdditionalXLayerContractToFlashBorrowers',
    date: '20261217',
    author: '@TokenLogic',
    discussion:
      'https://governance.aave.com/t/direct-to-aip-add-additional-x-layer-contract-to-flashborrowers/26801',
    snapshot: 'direct-to-aip',
    votingNetwork: 'AVALANCHE',
  },
  marketOptions: {
    AaveV3XLayer: {
      configs: {FLASH_BORROWER: {address: '0xacEdfD0EBF69ee0cC1885C0C56E92b073008A0f9'}},
      cache: {blockNumber: 78766142},
    },
  },
};
