import {ConfigFile} from '../../generator/types';
export const config: ConfigFile = {
  rootOptions: {
    configFile: 'src/20261209_Multi_WhitelistDeFiSaverFlashBorrowers/config.ts',
    force: true,
    markets: [
      'AaveV3Ethereum',
      'AaveV3Avalanche',
      'AaveV3Optimism',
      'AaveV3Arbitrum',
      'AaveV3Base',
      'AaveV3Linea',
      'AaveV3Plasma',
    ],
    title: 'Whitelist DeFi Saver as Flash Borrowers on Aave V3',
    shortName: 'WhitelistDeFiSaverFlashBorrowers',
    date: '20261209',
    author: 'Aave Labs',
    discussion:
      'https://governance.aave.com/t/direct-to-aip-whitelist-defi-saver-as-flash-borrowers-on-aave-v3/26693',
    snapshot: 'direct-to-aip',
    votingNetwork: 'AVALANCHE',
  },
  marketOptions: {
    AaveV3Ethereum: {
      configs: {FLASH_BORROWER: {address: '0x9cA3983b3bD35609B78686BEDe00f70058f3aF0b'}},
      cache: {blockNumber: 26592352},
    },
    AaveV3Avalanche: {
      configs: {FLASH_BORROWER: {address: '0x04b080B4484d0c3bB1E6E568c717F0fC932a81cf'}},
      cache: {blockNumber: 102654983},
    },
    AaveV3Optimism: {
      configs: {FLASH_BORROWER: {address: '0x14762eEE465a0A4649D5744106De68b59047cB40'}},
      cache: {blockNumber: 160608601},
    },
    AaveV3Arbitrum: {
      configs: {FLASH_BORROWER: {address: '0xC3841d482C85910082295C51D425b674Ff2FFC7A'}},
      cache: {blockNumber: 531709652},
    },
    AaveV3Base: {
      configs: {FLASH_BORROWER: {address: '0x11f6eD2d31f531eeb82400b8215a13B6dF040D56'}},
      cache: {blockNumber: 68128023},
    },
    AaveV3Linea: {
      configs: {FLASH_BORROWER: {address: '0x8C6eC1A4869e2B307Ee1667e1c18D5776b61CCe3'}},
      cache: {blockNumber: 32852096},
    },
    AaveV3Plasma: {
      configs: {FLASH_BORROWER: {address: '0x9d1D7A0dD5e82cCe9CC131eC0C807B0F543be70e'}},
      cache: {blockNumber: 39840312},
    },
  },
};
