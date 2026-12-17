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
          {asset: 'WETH', priceFeed: '0x329EbA295307905c8C71a5850828904a83a9ED3A'},
          {asset: 'USDC', priceFeed: '0x28b9a5D482928cf1b64D5516E0F1759132a5bdc1'},
          {asset: 'wstETH', priceFeed: '0x2c6D24c31dD256094099727EC87B0A1151749aC0'},
          {asset: 'weETH', priceFeed: '0x42B9B5b38709463911C70030681cCc7e8D4C2Aee'},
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
          {asset: 'mDAI', priceFeed: '0x674D14b87f2302F12f98D02673136285E46733d0'},
          {asset: 'Metis', priceFeed: '0x163480C4354f68C639C0be1B768d161E45862F5d'},
          {asset: 'mUSDC', priceFeed: '0x27F8208F8391deD2c1a1CB55315b374Ad42F07cd'},
          {asset: 'mUSDT', priceFeed: '0x85D63728eb217065Fb4E64b1A8eEbb866A59f915'},
          {asset: 'WETH', priceFeed: '0x53fEd8a8BAce9d7BE20B907f0483834c8BEFC1A6'},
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
          {asset: 'USDC', priceFeed: '0xf152c14E2bd2eB5Af8E9a416A79da6A2DBBe82Aa'},
          {asset: 'USDT', priceFeed: '0xC786AB1b80efDf8cB8942Fa778516C0C741D6398'},
          {asset: 'WETH', priceFeed: '0x0c202D533af16D47c9B46aae21F445f235453084'},
          {asset: 'wstETH', priceFeed: '0xa6c13Ee0104F6682372DC7F2Af4a3C391f2dB69A'},
          {asset: 'ZK', priceFeed: '0xEaad8ef59a6A64A930460eF83a928D0649a271a3'},
          {asset: 'weETH', priceFeed: '0x962f2886039a1126467230Ee6A0268b644C8F2b8'},
          {asset: 'sUSDe', priceFeed: '0x1EE43a90e775dB76Be8748dE91Be61E73C1F40c4'},
          {asset: 'wrsETH', priceFeed: '0xC3eF2EBEe0529499e7351721776fD1eAaA5E0911'},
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
          {asset: 'WETH', priceFeed: '0x9385493066Dc3E2185cFf07F87ebBa56Bcc537bA'},
          {asset: 'USDCe', priceFeed: '0x736d9F2CCc7aD967446788368CB5E37D7c9675F8'},
          {asset: 'USDT', priceFeed: '0x90c114205dE2341CdBeafCC88F093f75E6C6231D'},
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
