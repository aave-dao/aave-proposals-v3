import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifier} from '../types';
import {BorrowUpdate} from './types';
import {
  assetsSelectPrompt,
  translateAssetToAssetLibUnderlying,
} from '../prompts/assetsSelectPrompt';
import {boolPrompt, translateJsBoolToSol} from '../prompts/boolPrompt';
import {percentPrompt, translateJsPercentToSol} from '../prompts/percentPrompt';

export const fetchBorrowUpdate = <T extends boolean>(required?: T) =>
  Prompt.all({
    enabledToBorrow: boolPrompt({
      message: 'enabled to borrow',
      required,
    }),
    flashloanable: boolPrompt({
      message: 'flashloanable',
      required,
    }),
    reserveFactor: percentPrompt({
      message: 'reserve factor',
      required,
    }),
  });

type BorrowUpdates = BorrowUpdate[];

function renderBorrowUpdateEntries(market: MarketIdentifier, cfgs: BorrowUpdates, varName: string) {
  return cfgs
    .map(
      (cfg, ix) => `${varName}[${ix}] = IAaveV3ConfigEngine.BorrowUpdate({
               asset: ${translateAssetToAssetLibUnderlying(cfg.asset, market)},
               enabledToBorrow: ${translateJsBoolToSol(cfg.enabledToBorrow)},
               flashloanable: ${translateJsBoolToSol(cfg.flashloanable)},
               reserveFactor: ${translateJsPercentToSol(cfg.reserveFactor)}
             });`,
    )
    .join('\n');
}

function borrowUpdateOverrides(market: MarketIdentifier, cfgs: BorrowUpdates): string[] {
  return [
    `function _expectedBorrowChanges() internal pure override returns (IAaveV3ConfigEngine.BorrowUpdate[] memory) {
      IAaveV3ConfigEngine.BorrowUpdate[] memory borrowUpdates;
      borrowUpdates = new IAaveV3ConfigEngine.BorrowUpdate[](${cfgs.length});

      ${renderBorrowUpdateEntries(market, cfgs, 'borrowUpdates')}
      return borrowUpdates;
    }`,
  ];
}

export const borrowsUpdates: FeatureModule<BorrowUpdates> = {
  value: FEATURE.BORROWS_UPDATE,
  description: 'BorrowsUpdates (enabledToBorrow, flashloanable, reserveFactor)',
  cli: Effect.fn('borrowsUpdates.cli')(function* ({market}) {
    const assets = yield* assetsSelectPrompt({
      message: 'Select the assets you want to amend',
      market,
    });
    return yield* Effect.forEach(assets, (asset) =>
      Console.log(`Fetching information for BorrowUpdates on ${market} ${asset}`).pipe(
        Effect.andThen(fetchBorrowUpdate(false)),
        Effect.map((update): BorrowUpdate => ({...update, asset})),
      ),
    );
  }),
  build({market, cfg}) {
    const response: CodeArtifact = {
      code: {
        fn: [
          `function borrowsUpdates() public pure override returns (IAaveV3ConfigEngine.BorrowUpdate[] memory) {
          IAaveV3ConfigEngine.BorrowUpdate[] memory borrowUpdates = new IAaveV3ConfigEngine.BorrowUpdate[](${
            cfg.length
          });

          ${renderBorrowUpdateEntries(market, cfg, 'borrowUpdates')}

          return borrowUpdates;
        }`,
        ],
      },
      test: {
        fn: borrowUpdateOverrides(market, cfg),
        updatedAssets: cfg.map((cfg) => translateAssetToAssetLibUnderlying(cfg.asset, market)),
      },
    };
    return response;
  },
};
