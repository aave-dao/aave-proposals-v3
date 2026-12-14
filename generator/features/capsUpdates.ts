import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifier} from '../types';
import {CapsUpdate, CapsUpdatePartial} from './types';
import {
  assetsSelectPrompt,
  translateAssetToAssetLibUnderlying,
} from '../prompts/assetsSelectPrompt';
import {numberPrompt, translateJsNumberToSol} from '../prompts/numberPrompt';

export const fetchCapsUpdate = (required?: boolean): Prompt.Prompt<CapsUpdatePartial> =>
  Prompt.all({
    supplyCap: numberPrompt({message: 'New supply cap', required}),
    borrowCap: numberPrompt({
      message: 'New borrow cap (must be 1 for asset not borrowable)',
      required,
    }),
  });

type CapsUpdates = CapsUpdate[];

function renderCapsUpdateEntries(market: MarketIdentifier, cfgs: CapsUpdates, varName: string) {
  return cfgs
    .map(
      (cfg, ix) => `${varName}[${ix}] = IAaveV3ConfigEngine.CapsUpdate({
               asset: ${translateAssetToAssetLibUnderlying(cfg.asset, market)},
               supplyCap: ${translateJsNumberToSol(cfg.supplyCap)},
               borrowCap: ${translateJsNumberToSol(cfg.borrowCap)}
             });`,
    )
    .join('\n');
}

function capsUpdateOverrides(market: MarketIdentifier, cfgs: CapsUpdates): string[] {
  return [
    `function _expectedCapsChanges() internal pure override returns (IAaveV3ConfigEngine.CapsUpdate[] memory) {
      IAaveV3ConfigEngine.CapsUpdate[] memory capsUpdate;
      capsUpdate = new IAaveV3ConfigEngine.CapsUpdate[](${cfgs.length});

      ${renderCapsUpdateEntries(market, cfgs, 'capsUpdate')}
      return capsUpdate;
    }`,
  ];
}

export const capsUpdates: FeatureModule<CapsUpdates> = {
  value: FEATURE.CAPS_UPDATE,
  description: 'CapsUpdates (supplyCap, borrowCap)',
  cli: Effect.fn('capsUpdates.cli')(function* ({market}) {
    yield* Console.log(`Fetching information for CapsUpdates on ${market}`);
    const assets = yield* assetsSelectPrompt({
      message: 'Select the assets you want to amend',
      market,
    });
    return yield* Effect.forEach(assets, (asset) =>
      Console.log(`collecting info for ${asset}`).pipe(
        Effect.andThen(fetchCapsUpdate()),
        Effect.map((caps): CapsUpdate => ({asset, ...caps})),
      ),
    );
  }),
  build({market, cfg}) {
    const response: CodeArtifact = {
      code: {
        fn: [
          `function capsUpdates() public pure override returns (IAaveV3ConfigEngine.CapsUpdate[] memory) {
          IAaveV3ConfigEngine.CapsUpdate[] memory capsUpdate = new IAaveV3ConfigEngine.CapsUpdate[](${
            cfg.length
          });

          ${renderCapsUpdateEntries(market, cfg, 'capsUpdate')}

          return capsUpdate;
        }`,
        ],
      },
      test: {
        fn: capsUpdateOverrides(market, cfg),
        updatedAssets: cfg.map((cfg) => translateAssetToAssetLibUnderlying(cfg.asset, market)),
      },
    };
    return response;
  },
};
