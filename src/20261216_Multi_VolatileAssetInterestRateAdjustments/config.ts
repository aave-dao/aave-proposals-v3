import {ConfigFile} from '../../generator/types';
export const config: ConfigFile = {
  rootOptions: {
    configFile: 'src/20261216_Multi_VolatileAssetInterestRateAdjustments/config.ts',
    update: true,
    force: true,
    markets: [
      'AaveV3Ethereum',
      'AaveV3BNB',
      'AaveV3Polygon',
      'AaveV3Arbitrum',
      'AaveV3Base',
      'AaveV4Ethereum',
      'AaveV3Avalanche',
      'AaveV3XLayer',
      'AaveV3Optimism',
      'AaveV3Linea',
      'AaveV3Gnosis',
      'AaveV3Sonic',
      'AaveV3Celo',
      'AaveV3Scroll',
      'AaveV3ZkSync',
      'AaveV3Metis',
    ],
    title: 'Volatile Asset Interest Rate Adjustments',
    shortName: 'VolatileAssetInterestRateAdjustments',
    date: '20261216',
    author: '@TokenLogic',
    discussion:
      'https://governance.aave.com/t/direct-to-aip-volatile-asset-interest-rate-adjustments/26698',
    snapshot: 'Direct-to-AIP',
    votingNetwork: 'AVALANCHE',
  },
  marketOptions: {
    AaveV3Ethereum: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'LINK',
            params: {
              optimalUtilizationRate: '45',
              baseVariableBorrowRate: '10',
              variableRateSlope1: '2.5',
              variableRateSlope2: '62.5',
            },
          },
          {
            asset: 'cbBTC',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '1',
              variableRateSlope1: '4',
              variableRateSlope2: '45',
            },
          },
          {
            asset: 'cirBTC',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '1',
              variableRateSlope1: '4',
              variableRateSlope2: '45',
            },
          },
          {
            asset: 'WBTC',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '1',
              variableRateSlope1: '4',
              variableRateSlope2: '45',
            },
          },
          {
            asset: 'FBTC',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '16',
              variableRateSlope1: '1.5',
              variableRateSlope2: '32.5',
            },
          },
          {
            asset: 'LBTC',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '16',
              variableRateSlope1: '1.5',
              variableRateSlope2: '32.5',
            },
          },
          {
            asset: 'tBTC',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '16',
              variableRateSlope1: '1.5',
              variableRateSlope2: '32.5',
            },
          },
          {
            asset: 'UNI',
            params: {
              optimalUtilizationRate: '45',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '2.5',
              variableRateSlope2: '52.5',
            },
          },
          {
            asset: 'ONE_INCH',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'BAL',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'CRV',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'ENS',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'FXS',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'KNC',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'LDO',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'MKR',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'RPL',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'SNX',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'STG',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
        ],
      },
      cache: {blockNumber: 26642588},
    },
    AaveV3BNB: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'WBNB',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '6',
              variableRateSlope1: '1.5',
              variableRateSlope2: '42.5',
            },
          },
          {
            asset: 'BTCB',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '1',
              variableRateSlope1: '4',
              variableRateSlope2: '45',
            },
          },
          {
            asset: 'Cake',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
        ],
      },
      cache: {blockNumber: 139673406},
    },
    AaveV3Polygon: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'WPOL',
            params: {
              optimalUtilizationRate: '45',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '2.5',
              variableRateSlope2: '52.5',
            },
          },
          {
            asset: 'WBTC',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '1',
              variableRateSlope1: '4',
              variableRateSlope2: '45',
            },
          },
          {
            asset: 'LINK',
            params: {
              optimalUtilizationRate: '45',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '2.5',
              variableRateSlope2: '52.5',
            },
          },
          {
            asset: 'BAL',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'CRV',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'DPI',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'GHST',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
          {
            asset: 'SUSHI',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
        ],
      },
      cache: {blockNumber: 99143346},
    },
    AaveV3Arbitrum: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'WBTC',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '1',
              variableRateSlope1: '4',
              variableRateSlope2: '45',
            },
          },
          {
            asset: 'LINK',
            params: {
              optimalUtilizationRate: '45',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '2.5',
              variableRateSlope2: '52.5',
            },
          },
          {
            asset: 'ARB',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
        ],
      },
      cache: {blockNumber: 533827132},
    },
    AaveV3Base: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'cbBTC',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '1',
              variableRateSlope1: '4',
              variableRateSlope2: '45',
            },
          },
          {
            asset: 'tBTC',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '16',
              variableRateSlope1: '1.5',
              variableRateSlope2: '32.5',
            },
          },
        ],
      },
      cache: {blockNumber: 71150826},
    },
    AaveV4Ethereum: {
      configs: {
        V4_HUB_ASSET_CONFIG_UPDATE: [
          {
            hubLib: 'AaveV4EthereumHubs.CORE_HUB',
            hub: 'CORE_HUB',
            underlying: 'AaveV4EthereumAssets.cirBTC_UNDERLYING',
            liquidityFee: {kind: 'keepCurrent', sentinel: 'KEEP_CURRENT'},
            feeReceiver: {kind: 'keepCurrent', sentinel: 'KEEP_CURRENT_ADDRESS'},
            irStrategy: {kind: 'keepCurrent', sentinel: 'KEEP_CURRENT_ADDRESS'},
            irData: {
              optimalUsageRatio: {kind: 'literal', value: '60'},
              baseDrawnRate: {kind: 'literal', value: '1'},
              rateGrowthBeforeOptimal: {kind: 'literal', value: '4'},
              rateGrowthAfterOptimal: {kind: 'literal', value: '45'},
            },
            reinvestmentController: {kind: 'keepCurrent', sentinel: 'KEEP_CURRENT_ADDRESS'},
          },
        ],
      },
      cache: {blockNumber: 26642588},
    },
    AaveV3Avalanche: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'BTCb',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '1',
              variableRateSlope1: '4',
              variableRateSlope2: '45',
            },
          },
          {
            asset: 'WBTCe',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '16',
              variableRateSlope1: '1.5',
              variableRateSlope2: '32.5',
            },
          },
          {
            asset: 'LINKe',
            params: {
              optimalUtilizationRate: '45',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '2.5',
              variableRateSlope2: '52.5',
            },
          },
        ],
      },
      cache: {blockNumber: 103267775},
    },
    AaveV3XLayer: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'xBTC',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '1',
              variableRateSlope1: '4',
              variableRateSlope2: '45',
            },
          },
        ],
      },
      cache: {blockNumber: 78651504},
    },
    AaveV3Optimism: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'WBTC',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '1',
              variableRateSlope1: '4',
              variableRateSlope2: '45',
            },
          },
          {
            asset: 'LINK',
            params: {
              optimalUtilizationRate: '45',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '2.5',
              variableRateSlope2: '52.5',
            },
          },
          {
            asset: 'OP',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
        ],
      },
      cache: {blockNumber: 160910882},
    },
    AaveV3Linea: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'WBTC',
            params: {
              optimalUtilizationRate: '60',
              baseVariableBorrowRate: '16',
              variableRateSlope1: '1.5',
              variableRateSlope2: '32.5',
            },
          },
        ],
      },
      cache: {blockNumber: 32908661},
    },
    AaveV3Gnosis: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'GNO',
            params: {
              optimalUtilizationRate: '45',
              baseVariableBorrowRate: '20',
              variableRateSlope1: '2.5',
              variableRateSlope2: '52.5',
            },
          },
        ],
      },
      cache: {blockNumber: 49817792},
    },
    AaveV3Sonic: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'wS',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
        ],
      },
      cache: {blockNumber: 84182405},
    },
    AaveV3Celo: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'CELO',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
        ],
      },
      cache: {blockNumber: 85519784},
    },
    AaveV3Scroll: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'SCR',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
        ],
      },
      cache: {blockNumber: 36797136},
    },
    AaveV3ZkSync: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'ZK',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
        ],
      },
      cache: {blockNumber: 73381878},
    },
    AaveV3Metis: {
      configs: {
        RATE_UPDATE_V3: [
          {
            asset: 'Metis',
            params: {
              optimalUtilizationRate: '35',
              baseVariableBorrowRate: '30',
              variableRateSlope1: '5',
              variableRateSlope2: '65',
            },
          },
        ],
      },
      cache: {blockNumber: 23531176},
    },
  },
};
