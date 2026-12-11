import {ConfigFile} from '../../generator/types';
export const config: ConfigFile = {
  rootOptions: {
    configFile: 'src/20261204_AaveV4Base_CollateralFactorUpdateCoinbaseEquities/config.ts',
    author: 'LlamaRisk',
    force: true,
    markets: ['AaveV4Base'],
    title: 'Collateral Factor Update for Coinbase Tokenized Equities on Base',
    shortName: 'CollateralFactorUpdateCoinbaseEquities',
    date: '20261204',
    discussion:
      'https://governance.aave.com/t/arfc-collateral-factor-update-for-coinbase-tokenized-equities-on-base/26482',
    snapshot:
      'https://snapshot.box/#/s:aavedao.eth/proposal/0xc477e52b43154d7cd9fa799e2af87d3fce389172a3da1a21126e8dd926587b66',
    votingNetwork: 'AVALANCHE',
  },
  marketOptions: {
    AaveV4Base: {
      configs: {
        V4_SPOKE_DYNAMIC_RESERVE_CONFIG_ADDITION: [
          {
            spokeLib: 'AaveV4BaseSpokes.MAG7_SPOKE',
            spoke: 'AaveV4BaseSpokes.MAG7_SPOKE',
            hub: 'AaveV4BaseHubs.EQUITIES_HUB',
            underlying: 'AaveV4BaseAssets.AAPLc_UNDERLYING',
            dynamicConfig: {
              collateralFactor: '65',
              maxLiquidationBonus: '105.5',
              liquidationFee: '10',
            },
          },
          {
            spokeLib: 'AaveV4BaseSpokes.MAG7_SPOKE',
            spoke: 'AaveV4BaseSpokes.MAG7_SPOKE',
            hub: 'AaveV4BaseHubs.EQUITIES_HUB',
            underlying: 'AaveV4BaseAssets.AMZNc_UNDERLYING',
            dynamicConfig: {
              collateralFactor: '65',
              maxLiquidationBonus: '105.5',
              liquidationFee: '10',
            },
          },
          {
            spokeLib: 'AaveV4BaseSpokes.MAG7_SPOKE',
            spoke: 'AaveV4BaseSpokes.MAG7_SPOKE',
            hub: 'AaveV4BaseHubs.EQUITIES_HUB',
            underlying: 'AaveV4BaseAssets.GOOGLc_UNDERLYING',
            dynamicConfig: {
              collateralFactor: '65',
              maxLiquidationBonus: '105.5',
              liquidationFee: '10',
            },
          },
          {
            spokeLib: 'AaveV4BaseSpokes.MAG7_SPOKE',
            spoke: 'AaveV4BaseSpokes.MAG7_SPOKE',
            hub: 'AaveV4BaseHubs.EQUITIES_HUB',
            underlying: 'AaveV4BaseAssets.MSFTc_UNDERLYING',
            dynamicConfig: {
              collateralFactor: '65',
              maxLiquidationBonus: '105.5',
              liquidationFee: '10',
            },
          },
          {
            spokeLib: 'AaveV4BaseSpokes.MAG7_SPOKE',
            spoke: 'AaveV4BaseSpokes.MAG7_SPOKE',
            hub: 'AaveV4BaseHubs.EQUITIES_HUB',
            underlying: 'AaveV4BaseAssets.NVDAc_UNDERLYING',
            dynamicConfig: {
              collateralFactor: '65',
              maxLiquidationBonus: '105.5',
              liquidationFee: '10',
            },
          },
          {
            spokeLib: 'AaveV4BaseSpokes.MAG7_SPOKE',
            spoke: 'AaveV4BaseSpokes.MAG7_SPOKE',
            hub: 'AaveV4BaseHubs.EQUITIES_HUB',
            underlying: 'AaveV4BaseAssets.SPCXc_UNDERLYING',
            dynamicConfig: {
              collateralFactor: '53',
              maxLiquidationBonus: '106.5',
              liquidationFee: '10',
            },
          },
        ],
      },
      cache: {blockNumber: 66006107},
    },
  },
};
