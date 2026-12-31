import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifier} from '../types';
import {RateStrategyParams, RateStrategyUpdate} from './types';
import {
  assetsSelectPrompt,
  translateAssetToAssetLibUnderlying,
} from '../prompts/assetsSelectPrompt';
import {percentPrompt, translateJsPercentToSol} from '../prompts/percentPrompt';

export async function fetchRateStrategyParamsV2(required?: boolean): Promise<RateStrategyParams> {
  return {
    optimalUtilizationRate: await percentPrompt({
      message: 'optimalUtilizationRate',
      required,
    }),
    baseVariableBorrowRate: await percentPrompt({
      message: 'baseVariableBorrowRate',
      required,
    }),
    variableRateSlope1: await percentPrompt({
      message: 'variableRateSlope1',
      required,
    }),
    variableRateSlope2: await percentPrompt({
      message: 'variableRateSlope2',
      required,
    }),
    stableRateSlope1: await percentPrompt({
      message: 'stableRateSlope1',
      required,
    }),
    stableRateSlope2: await percentPrompt({
      message: 'stableRateSlope2',
      required,
    }),
  };
}

export async function fetchRateStrategyParamsV3(required?: boolean) {
  return {
    optimalUtilizationRate: await percentPrompt({
      message: 'optimalUtilizationRate',
      required,
    }),
    baseVariableBorrowRate: await percentPrompt({
      message: 'baseVariableBorrowRate',
      required,
    }),
    variableRateSlope1: await percentPrompt({
      message: 'variableRateSlope1',
      required,
    }),
    variableRateSlope2: await percentPrompt({
      message: 'variableRateSlope2',
      required,
    }),
  };
}

export const rateUpdatesV2: FeatureModule<RateStrategyUpdate[]> = {
  value: FEATURE.RATE_UPDATE_V2,
  description: 'RateStrategiesUpdates',
  async cli({market}) {
    console.log(`Fetching information for RatesUpdate on ${market}`);
    const assets = await assetsSelectPrompt({
      message: 'Select the assets you want to amend',
      market,
    });
    const response: RateStrategyUpdate[] = [];
    for (const asset of assets) {
      console.log(`Fetching info for ${asset}`);
      response.push({asset, params: await fetchRateStrategyParamsV2()});
    }
    return response;
  },
  build({market, cfg}) {
    const response: CodeArtifact = {
      code: {
        fn: [
          `function rateStrategiesUpdates()
          public
          pure
          override
          returns (IAaveV2ConfigEngine.RateStrategyUpdate[] memory)
        {
          IAaveV2ConfigEngine.RateStrategyUpdate[] memory rateStrategies = new IAaveV2ConfigEngine.RateStrategyUpdate[](${
            cfg.length
          });
          ${cfg
            .map(
              (cfg, ix) => `rateStrategies[${ix}] = IAaveV2ConfigEngine.RateStrategyUpdate({
                asset: ${translateAssetToAssetLibUnderlying(cfg.asset, market)},
                params: IV2RateStrategyFactory.RateStrategyParams({
                  optimalUtilizationRate: ${translateJsPercentToSol(
                    cfg.params.optimalUtilizationRate,
                    true,
                  )},
                  baseVariableBorrowRate: ${translateJsPercentToSol(
                    cfg.params.baseVariableBorrowRate,
                    true,
                  )},
                  variableRateSlope1: ${translateJsPercentToSol(
                    cfg.params.variableRateSlope1,
                    true,
                  )},
                  variableRateSlope2: ${translateJsPercentToSol(
                    cfg.params.variableRateSlope2,
                    true,
                  )},
                  stableRateSlope1: ${translateJsPercentToSol(cfg.params.stableRateSlope1, true)},
                  stableRateSlope2: ${translateJsPercentToSol(cfg.params.stableRateSlope2, true)}
                })
              });`,
            )
            .join('\n')}


          return rateStrategies;
        }`,
        ],
      },
    };
    return response;
  },
};

export const RATE_CHECKS = 'RateChecks';
export const usesRateChecks = (code: string) => /\b_assertRates\(/.test(code);

/// Shared by every market test of one proposal, so the rate assertions live once per folder.
export const rateChecksSol = `// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import 'forge-std/Test.sol';
import {IPoolDataProvider} from 'aave-address-book/AaveV3.sol';
import {IDefaultInterestRateStrategyV2} from 'aave-v3-origin/contracts/interfaces/IDefaultInterestRateStrategyV2.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';

abstract contract ${RATE_CHECKS} is Test {
  /// @dev [optimalUsageRatio, baseVariableBorrowRate, variableRateSlope1, variableRateSlope2] in bps
  function _rates(IPoolDataProvider dataProvider, address asset) internal view returns (uint256[4] memory) {
    IDefaultInterestRateStrategyV2.InterestRateData memory ir = IDefaultInterestRateStrategyV2(
      dataProvider.getInterestRateStrategyAddress(asset)
    ).getInterestRateDataBps(asset);
    return [
      uint256(ir.optimalUsageRatio),
      ir.baseVariableBorrowRate,
      ir.variableRateSlope1,
      ir.variableRateSlope2
    ];
  }

  /// @dev an expected value of EngineFlags.KEEP_CURRENT asserts the value is unchanged from before execution
  function _assertRates(
    IPoolDataProvider dataProvider,
    address asset,
    string memory symbol,
    uint256[4] memory before,
    uint256[4] memory expected
  ) internal view {
    uint256[4] memory actual = _rates(dataProvider, asset);
    string[4] memory names = [
      'optimalUsageRatio',
      'baseVariableBorrowRate',
      'variableRateSlope1',
      'variableRateSlope2'
    ];
    for (uint256 i; i < 4; i++) {
      uint256 want = expected[i] == EngineFlags.KEEP_CURRENT ? before[i] : expected[i];
      assertEq(actual[i], want, string.concat(symbol, ' ', names[i]));
    }
  }
}
`;

function rateTest(market: MarketIdentifier, cfg: RateStrategyUpdate[]): string {
  const dataProvider = `${market}.AAVE_PROTOCOL_DATA_PROVIDER`;
  const assets = cfg.map(({asset}) => translateAssetToAssetLibUnderlying(asset, market));
  return `function test_interestRates() public {
    uint256[4][${cfg.length}] memory before;
    ${assets.map((asset, ix) => `before[${ix}] = _rates(${dataProvider}, ${asset});`).join('\n')}

    executePayload(vm, address(proposal), ${market}.POOL);

    ${cfg
      .map(
        ({asset, params}, ix) =>
          `_assertRates(${dataProvider}, ${assets[ix]}, '${asset}', before[${ix}], [uint256(${translateJsPercentToSol(
            params.optimalUtilizationRate,
          )}), ${translateJsPercentToSol(params.baseVariableBorrowRate)}, ${translateJsPercentToSol(
            params.variableRateSlope1,
          )}, ${translateJsPercentToSol(params.variableRateSlope2)}]);`,
      )
      .join('\n')}
  }`;
}

export const rateUpdatesV3: FeatureModule<RateStrategyUpdate[]> = {
  value: FEATURE.RATE_UPDATE_V3,
  description: 'RateStrategiesUpdates',
  async cli({market}) {
    console.log(`Fetching information for RatesUpdate on ${market}`);
    const assets = await assetsSelectPrompt({
      message: 'Select the assets you want to amend',
      market,
    });
    const response: RateStrategyUpdate[] = [];
    for (const asset of assets) {
      console.log(`Fetching info for ${asset}`);
      response.push({asset, params: await fetchRateStrategyParamsV3()});
    }
    return response;
  },
  build({market, cfg}) {
    const response: CodeArtifact = {
      code: {
        fn: [
          `function rateStrategiesUpdates()
          public
          pure
          override
          returns (IAaveV3ConfigEngine.RateStrategyUpdate[] memory)
        {
          IAaveV3ConfigEngine.RateStrategyUpdate[] memory rateStrategies = new IAaveV3ConfigEngine.RateStrategyUpdate[](${
            cfg.length
          });
          ${cfg
            .map(
              (cfg, ix) => `rateStrategies[${ix}] = IAaveV3ConfigEngine.RateStrategyUpdate({
                  asset: ${translateAssetToAssetLibUnderlying(cfg.asset, market)},
                  params: IAaveV3ConfigEngine.InterestRateInputData({
                    optimalUsageRatio: ${translateJsPercentToSol(
                      cfg.params.optimalUtilizationRate,
                    )},
                    baseVariableBorrowRate: ${translateJsPercentToSol(
                      cfg.params.baseVariableBorrowRate,
                    )},
                    variableRateSlope1: ${translateJsPercentToSol(cfg.params.variableRateSlope1)},
                    variableRateSlope2: ${translateJsPercentToSol(cfg.params.variableRateSlope2)}
                  })
                });`,
            )
            .join('\n')}


          return rateStrategies;
        }`,
        ],
      },
      ...(cfg.length ? {test: {fn: [rateTest(market, cfg)]}} : {}),
    };
    return response;
  },
};
