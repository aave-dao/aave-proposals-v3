import {ConfigFile} from '../../generator/types';
export const config: ConfigFile = {
  rootOptions: {
    configFile: 'src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/config.ts',
    force: false,
    markets: [
      'AaveV3Scroll',
      'AaveV3Metis',
      'AaveV3ZkSync',
      'AaveV3Soneium',
      'AaveV3Sonic',
      'AaveV3EthereumEtherFi',
    ],
    title: 'Wind-Down of Deprecated Aave V3 Markets',
    shortName: 'WindDownOfDeprecatedAaveV3Markets',
    date: '20261216',
    author: 'LlamaRisk',
    discussion:
      'https://governance.aave.com/t/direct-to-aip-wind-down-of-deprecated-aave-v3-markets/26742',
    snapshot: 'Direct-to-AIP',
    votingNetwork: 'AVALANCHE',
  },
  marketOptions: {
    AaveV3Scroll: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'WETH',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'USDC',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'wstETH',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'weETH',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
        ],
        BORROWS_UPDATE: [
          {
            asset: 'WETH',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'USDC',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'wstETH',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'weETH',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'SCR',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
        ],
        PRICE_FEEDS_UPDATE: [
          {asset: 'WETH', priceFeed: '0x0000000000000000000000000000000000000001'},
          {asset: 'USDC', priceFeed: '0x0000000000000000000000000000000000000002'},
          {asset: 'wstETH', priceFeed: '0x0000000000000000000000000000000000000003'},
          {asset: 'weETH', priceFeed: '0x0000000000000000000000000000000000000004'},
        ],
      },
      cache: {blockNumber: 36796334},
    },
    AaveV3Metis: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'mDAI',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'Metis',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'mUSDC',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'mUSDT',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'WETH',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
        ],
        BORROWS_UPDATE: [
          {
            asset: 'mDAI',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'Metis',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'mUSDC',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'mUSDT',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'WETH',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
        ],
        PRICE_FEEDS_UPDATE: [
          {asset: 'mDAI', priceFeed: '0x0000000000000000000000000000000000000005'},
          {asset: 'Metis', priceFeed: '0x0000000000000000000000000000000000000006'},
          {asset: 'mUSDC', priceFeed: '0x0000000000000000000000000000000000000007'},
          {asset: 'mUSDT', priceFeed: '0x0000000000000000000000000000000000000008'},
          {asset: 'WETH', priceFeed: '0x0000000000000000000000000000000000000009'},
        ],
        OTHERS: {},
      },
      cache: {blockNumber: 23531093},
    },
    AaveV3ZkSync: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'USDC',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'USDT',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'WETH',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'wstETH',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'ZK',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'weETH',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'sUSDe',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'wrsETH',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
        ],
        BORROWS_UPDATE: [
          {
            asset: 'USDC',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'USDT',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'WETH',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'wstETH',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'ZK',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'weETH',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'sUSDe',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'wrsETH',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
        ],
        PRICE_FEEDS_UPDATE: [
          {asset: 'USDC', priceFeed: '0x000000000000000000000000000000000000000a'},
          {asset: 'USDT', priceFeed: '0x000000000000000000000000000000000000000b'},
          {asset: 'WETH', priceFeed: '0x000000000000000000000000000000000000000c'},
          {asset: 'wstETH', priceFeed: '0x000000000000000000000000000000000000000d'},
          {asset: 'ZK', priceFeed: '0x000000000000000000000000000000000000000e'},
          {asset: 'weETH', priceFeed: '0x000000000000000000000000000000000000000f'},
          {asset: 'sUSDe', priceFeed: '0x0000000000000000000000000000000000000010'},
          {asset: 'wrsETH', priceFeed: '0x0000000000000000000000000000000000000011'},
        ],
      },
      cache: {blockNumber: 73381664},
    },
    AaveV3Soneium: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'WETH',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'USDCe',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'USDT',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
        ],
        BORROWS_UPDATE: [
          {
            asset: 'WETH',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'USDCe',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'USDT',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
        ],
        PRICE_FEEDS_UPDATE: [
          {asset: 'WETH', priceFeed: '0x0000000000000000000000000000000000000012'},
          {asset: 'USDCe', priceFeed: '0x0000000000000000000000000000000000000013'},
          {asset: 'USDT', priceFeed: '0x0000000000000000000000000000000000000014'},
        ],
        OTHERS: {},
      },
      cache: {blockNumber: 32142093},
    },
    AaveV3Sonic: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'WETH',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'USDC',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
          {
            asset: 'wS',
            params: {
              optimalUtilizationRate: '',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '',
              variableRateSlope2: '40',
            },
          },
        ],
        BORROWS_UPDATE: [
          {
            asset: 'WETH',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'USDC',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'wS',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'stS',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
        ],
      },
      cache: {blockNumber: 84178350},
    },
    AaveV3EthereumEtherFi: {
      configs: {
        BORROWS_UPDATE: [
          {
            asset: 'FRAX',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'PYUSD',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'USDC',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
          {
            asset: 'weETH',
            enabledToBorrow: 'KEEP_CURRENT',
            flashloanable: 'KEEP_CURRENT',
            reserveFactor: '100',
          },
        ],
        FREEZE: [
          {asset: 'PYUSD', shouldBeFrozen: true},
          {asset: 'USDC', shouldBeFrozen: true},
          {asset: 'weETH', shouldBeFrozen: true},
        ],
      },
      cache: {blockNumber: 26641961},
    },
  },
};
