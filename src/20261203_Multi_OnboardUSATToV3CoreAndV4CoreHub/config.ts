import {ConfigFile} from '../../generator/types';
export const config: ConfigFile = {
  rootOptions: {
    author: 'Aave Labs',
    configFile: 'src/20261203_Multi_OnboardUSATToV3CoreAndV4CoreHub/config.ts',
    force: true,
    markets: ['AaveV3Ethereum', 'AaveV4Ethereum'],
    title: 'Onboard USAT to Aave V3 Core Instance and Aave V4 Core Hub on Ethereum',
    shortName: 'OnboardUSATToV3CoreAndV4CoreHub',
    date: '20261203',
    discussion:
      'https://governance.aave.com/t/arfc-onboard-usat-to-aave-v3-core-instance-and-aave-v4-core-hub-on-ethereum/25817',
    snapshot:
      'https://snapshot.org/#/s:aavedao.eth/proposal/0x025fab1017e6da146fd56affe33737bd6b8476c9ace78466090156c8ea09f7ab',
    votingNetwork: 'AVALANCHE',
  },
  marketOptions: {
    AaveV3Ethereum: {
      configs: {
        ASSET_LISTING: [
          {
            assetSymbol: 'USAT',
            onchainSymbol: 'USAT',
            decimals: 6,
            priceFeed: '0xD9428a9151946F7CCbDBb2Cb7809955373aDDa90',
            ltv: '0',
            liqThreshold: '0',
            liqBonus: '0',
            liqProtocolFee: '0',
            enabledToBorrow: 'ENABLED',
            flashloanable: 'DISABLED',
            reserveFactor: '10',
            supplyCap: '20000000',
            borrowCap: '18000000',
            rateStrategyParams: {
              optimalUtilizationRate: '90',
              baseVariableBorrowRate: '0',
              variableRateSlope1: '4.4',
              variableRateSlope2: '20',
            },
            asset: '0x07041776f5007ACa2A54844F50503a18A72A8b68',
          },
        ],
      },
      cache: {blockNumber: 26558189},
    },
    AaveV4Ethereum: {
      configs: {
        V4_USECASE_ONBOARD_RESERVE_TO_SPOKE: {
          freshHubs: [],
          freshSpokes: [],
          hubAssetListings: [
            {
              hubLib: 'AaveV4EthereumHubs.CORE_HUB',
              hub: 'CORE_HUB',
              underlying: 'USAT',
              feeReceiver: 'AaveV4Ethereum.TREASURY_SPOKE',
              liquidityFee: '10',
              irStrategy: 'AaveV4EthereumIRStrategies.CORE_USDT_IR_STRATEGY',
              irData: {
                optimalUsageRatio: {kind: 'literal', value: '90'},
                baseDrawnRate: {kind: 'literal', value: '0'},
                rateGrowthBeforeOptimal: {kind: 'literal', value: '4.7'},
                rateGrowthAfterOptimal: {kind: 'literal', value: '20'},
              },
              tokenization: {
                addCap: '1000000',
                proxyAdminOwner: 'MiscEthereum.V4_SECURITY_COUNCIL',
                name: 'Wrapped Aave Core USAT',
                symbol: 'waCoreUSAT',
              },
            },
          ],
          listings: [
            {
              spokeLib: 'AaveV4EthereumSpokes.MAIN_SPOKE',
              spoke: 'AaveV4EthereumSpokes.MAIN_SPOKE',
              hub: 'AaveV4EthereumHubs.CORE_HUB',
              underlying: 'USAT',
              priceSource: '0xD9428a9151946F7CCbDBb2Cb7809955373aDDa90',
              config: {
                collateralRisk: '0',
                paused: false,
                frozen: false,
                borrowable: true,
                receiveSharesEnabled: true,
              },
              dynamicConfig: {
                collateralFactor: '0',
                maxLiquidationBonus: '100',
                liquidationFee: '0',
              },
            },
          ],
          updates: [],
          liquidationUpdates: [],
          hubSpokeAdditions: [
            {
              hubLib: 'AaveV4EthereumHubs.CORE_HUB',
              hub: 'CORE_HUB',
              spoke: 'AaveV4EthereumSpokes.MAIN_SPOKE',
              assets: [
                {
                  underlying: 'USAT',
                  addCap: '5000000',
                  drawCap: '4000000',
                  riskPremiumThreshold: '0',
                  active: true,
                  halted: false,
                },
              ],
            },
          ],
          pmUpdates: [],
        },
      },
      cache: {blockNumber: 26558189},
      labels: {
        '0x07041776f5007aca2a54844f50503a18a72a8b68': {
          label: 'USAT',
          address: '0x07041776f5007ACa2A54844F50503a18A72A8b68',
          kind: 'asset',
        },
      },
    },
  },
};
