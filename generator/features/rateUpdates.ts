import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule} from '../types';
import {RateStrategyParams, RateStrategyUpdate} from './types';
import {
  assetsSelectPrompt,
  translateAssetToAssetLibUnderlying,
} from '../prompts/assetsSelectPrompt';
import {percentPrompt, translateJsPercentToSol} from '../prompts/percentPrompt';

export const fetchRateStrategyParamsV2 = (required?: boolean): Prompt.Prompt<RateStrategyParams> =>
  Prompt.all({
    optimalUtilizationRate: percentPrompt({
      message: 'optimalUtilizationRate',
      required,
    }),
    baseVariableBorrowRate: percentPrompt({
      message: 'baseVariableBorrowRate',
      required,
    }),
    variableRateSlope1: percentPrompt({
      message: 'variableRateSlope1',
      required,
    }),
    variableRateSlope2: percentPrompt({
      message: 'variableRateSlope2',
      required,
    }),
    stableRateSlope1: percentPrompt({
      message: 'stableRateSlope1',
      required,
    }),
    stableRateSlope2: percentPrompt({
      message: 'stableRateSlope2',
      required,
    }),
  });

export const fetchRateStrategyParamsV3 = (required?: boolean) =>
  Prompt.all({
    optimalUtilizationRate: percentPrompt({
      message: 'optimalUtilizationRate',
      required,
    }),
    baseVariableBorrowRate: percentPrompt({
      message: 'baseVariableBorrowRate',
      required,
    }),
    variableRateSlope1: percentPrompt({
      message: 'variableRateSlope1',
      required,
    }),
    variableRateSlope2: percentPrompt({
      message: 'variableRateSlope2',
      required,
    }),
  });

export const rateUpdatesV2: FeatureModule<RateStrategyUpdate[]> = {
  value: FEATURE.RATE_UPDATE_V2,
  description: 'RateStrategiesUpdates',
  cli: Effect.fn('rateUpdatesV2.cli')(function* ({market}) {
    yield* Console.log(`Fetching information for RatesUpdate on ${market}`);
    const assets = yield* assetsSelectPrompt({
      message: 'Select the assets you want to amend',
      market,
    });
    return yield* Effect.forEach(assets, (asset) =>
      Console.log(`Fetching info for ${asset}`).pipe(
        Effect.andThen(fetchRateStrategyParamsV2()),
        Effect.map((params): RateStrategyUpdate => ({asset, params})),
      ),
    );
  }),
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

export const rateUpdatesV3: FeatureModule<RateStrategyUpdate[]> = {
  value: FEATURE.RATE_UPDATE_V3,
  description: 'RateStrategiesUpdates',
  cli: Effect.fn('rateUpdatesV3.cli')(function* ({market}) {
    yield* Console.log(`Fetching information for RatesUpdate on ${market}`);
    const assets = yield* assetsSelectPrompt({
      message: 'Select the assets you want to amend',
      market,
    });
    return yield* Effect.forEach(assets, (asset) =>
      Console.log(`Fetching info for ${asset}`).pipe(
        Effect.andThen(fetchRateStrategyParamsV3()),
        Effect.map((params): RateStrategyUpdate => ({asset, params})),
      ),
    );
  }),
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
    };
    return response;
  },
};
