import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifier} from '../types';
import {eModeSelect} from '../prompts';
import {AssetEModeUpdate} from './types';
import {
  assetsSelectPrompt,
  getNewListingSymbols,
  translateAssetToAssetLibUnderlying,
} from '../prompts/assetsSelectPrompt';
import {boolPrompt, translateJsBoolToSol} from '../prompts/boolPrompt';

const subCli = Effect.fn('eModeAssets.subCli')(function* (
  market: MarketIdentifier,
  additionalAssets: string[],
) {
  yield* Console.log(`Fetching information for Emode assets on ${market}`);
  const assets = yield* assetsSelectPrompt({
    message: 'Select the assets you want to amend eMode for',
    market,
    additionalAssets,
  });
  return yield* Effect.forEach(
    assets,
    Effect.fnUntraced(function* (asset) {
      yield* Console.log(`collecting info for ${asset}`);
      const eModeCategory = yield* eModeSelect({
        message: `Select the eMode you want to assign to ${asset}`,
        market,
      });
      const flags = yield* Prompt.all({
        collateral: boolPrompt({
          message: `Should the asset ${asset} be enabled as collateral inside the EMode?`,
        }),
        borrowable: boolPrompt({
          message: `Should the asset ${asset} be enabled as borrowable inside the EMode?`,
        }),
        ltvzero: boolPrompt({
          message: `Should ltvzero be enabled for the asset ${asset} inside the EMode?`,
        }),
      });
      return {asset, eModeCategory, ...flags} satisfies AssetEModeUpdate;
    }),
  );
});

type EmodeAssetUpdates = AssetEModeUpdate[];

export const eModeAssets: FeatureModule<EmodeAssetUpdates> = {
  value: FEATURE.EMODES_ASSETS,
  description: 'assetsEModeUpdates (setting eMode for an asset)',
  cli: Effect.fn('eModeAssets.cli')(function* ({market, configs}) {
    const response: EmodeAssetUpdates = yield* subCli(market, getNewListingSymbols(configs));
    return response;
  }),
  build({market, cfg, configs}) {
    const newListings = new Set(getNewListingSymbols(configs));
    const response: CodeArtifact = {
      code: {
        fn: [
          `function assetsEModeUpdates() public pure override returns (IAaveV3ConfigEngine.AssetEModeUpdate[] memory) {
          IAaveV3ConfigEngine.AssetEModeUpdate[] memory assetEModeUpdates = new IAaveV3ConfigEngine.AssetEModeUpdate[](${
            cfg.length
          });

          ${cfg
            .map(
              (cfg, ix) => `assetEModeUpdates[${ix}] = IAaveV3ConfigEngine.AssetEModeUpdate({
               asset: ${translateAssetToAssetLibUnderlying(cfg.asset, market, newListings)},
               eModeCategory: ${cfg.eModeCategory},
               borrowable: ${translateJsBoolToSol(cfg.borrowable)},
               collateral: ${translateJsBoolToSol(cfg.collateral)},
               ltvzero: ${translateJsBoolToSol(cfg.ltvzero)},
             });`,
            )
            .join('\n')}

          return assetEModeUpdates;
        }`,
        ],
      },
    };
    return response;
  },
};
