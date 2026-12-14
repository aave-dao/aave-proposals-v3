import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifier} from '../types';
import {EModeCategoryCreation, EModeCategoryPartial} from './types';
import {stringPrompt} from '../prompts/stringPrompt';
import {percentPrompt, translateJsPercentToSol} from '../prompts/percentPrompt';
import {boolPrompt, BooleanSelectValues} from '../prompts/boolPrompt';
import {
  assetsSelectPrompt,
  getNewListingSymbols,
  translateAssetToAssetLibUnderlying,
} from '../prompts/assetsSelectPrompt';
import {pascalCase} from '../common';
import {eModeCreationTests} from './eModesTestHelpers';

export const fetchEmodeCategoryData = <T extends boolean>(
  required?: T,
): Prompt.Prompt<
  EModeCategoryPartial & {
    isolated: T extends true ? Exclude<BooleanSelectValues, 'KEEP_CURRENT'> : BooleanSelectValues;
  }
> =>
  Prompt.all({
    ltv: percentPrompt({
      message: 'ltv',
      required,
    }),
    liqThreshold: percentPrompt({
      message: 'liqThreshold',
      required,
    }),
    liqBonus: percentPrompt({
      message: 'liqBonus',
      required,
    }),
    label: stringPrompt({
      message: 'label',
      required,
    }),
    isolated: boolPrompt({
      message: 'isolated',
      required,
    }),
  });

const fetchEmodeCategoryCreation = (
  market: MarketIdentifier,
  additionalAssets: string[],
): Prompt.Prompt<EModeCategoryCreation> =>
  Prompt.all({
    eModeData: fetchEmodeCategoryData(true),
    collateralAssets: assetsSelectPrompt({
      message: 'Select the assets you want to add as collateral',
      market,
      additionalAssets,
    }),
    borrowableAssets: assetsSelectPrompt({
      message: 'Select the assets you want to add as borrowable',
      market,
      additionalAssets,
    }),
  }).pipe(
    Prompt.map(({eModeData, collateralAssets, borrowableAssets}) => ({
      ...eModeData,
      collateralAssets,
      borrowableAssets,
    })),
  );

const subCli = Effect.fn('eModeCreations.subCli')(function* (
  market: MarketIdentifier,
  additionalAssets: string[],
) {
  const answers: EmodeCreations = [];
  let more: boolean = true;
  yield* Console.log(`Fetching information for Emode creation on ${market}`);

  while (more) {
    answers.push(yield* fetchEmodeCategoryCreation(market, additionalAssets));
    more = yield* Prompt.Confirm({
      message: 'Do you want to add another emode category?',
      initial: false,
    });
  }

  return answers;
});

type EmodeCreations = EModeCategoryCreation[];

export const eModeCreations: FeatureModule<EmodeCreations> = {
  value: FEATURE.EMODES_CREATION,
  description: 'eModeCategoriesCreation (adding eModes)',
  cli: Effect.fn('eModeCreations.cli')(function* ({market, configs}) {
    const response: EmodeCreations = yield* subCli(market, getNewListingSymbols(configs));
    return response;
  }),
  build({market, cfg, configs}) {
    const newListings = new Set(getNewListingSymbols(configs));
    const listings = [
      ...(configs[FEATURE.ASSET_LISTING] ?? []),
      ...(configs[FEATURE.ASSET_LISTING_CUSTOM] ?? []).map((l) => l.base),
    ];
    const response: CodeArtifact = {
      code: {
        fn: [
          `function eModeCategoryCreations() public pure override returns (IAaveV3ConfigEngine.EModeCategoryCreation[] memory) {
          IAaveV3ConfigEngine.EModeCategoryCreation[] memory eModeCreations = new IAaveV3ConfigEngine.EModeCategoryCreation[](${
            cfg.length
          });

          ${cfg
            .map(
              (cfg, ix) => `
              address[] memory collateralAssets_${pascalCase(cfg.label)} = new address[](${cfg.collateralAssets.length});
              address[] memory borrowableAssets_${pascalCase(cfg.label)} = new address[](${cfg.borrowableAssets.length});

              ${cfg.collateralAssets
                .map(
                  (asset, i) =>
                    `collateralAssets_${pascalCase(cfg.label)}[${i}] = ${translateAssetToAssetLibUnderlying(asset, market, newListings)};`,
                )
                .join('\n')}
              ${cfg.borrowableAssets
                .map(
                  (asset, i) =>
                    `borrowableAssets_${pascalCase(cfg.label)}[${i}] = ${translateAssetToAssetLibUnderlying(asset, market, newListings)};`,
                )
                .join('\n')}

              eModeCreations[${ix}] = IAaveV3ConfigEngine.EModeCategoryCreation({
                ltv: ${translateJsPercentToSol(cfg.ltv)},
                liqThreshold: ${translateJsPercentToSol(cfg.liqThreshold)},
                liqBonus: ${translateJsPercentToSol(cfg.liqBonus)},
                label: '${cfg.label}',
                isolated: ${cfg.isolated === 'ENABLED'},
                collaterals: collateralAssets_${pascalCase(cfg.label)},
                borrowables: borrowableAssets_${pascalCase(cfg.label)}
              });`,
            )
            .join('\n')}

          return eModeCreations;
        }`,
        ],
      },
      test: {
        fn: eModeCreationTests(market, cfg, newListings, listings),
      },
    };
    return response;
  },
};
