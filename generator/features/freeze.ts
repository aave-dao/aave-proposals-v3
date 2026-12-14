import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifier} from '../types';
import {FreezeUpdate} from './types';
import {
  assetsSelectPrompt,
  translateAssetToAssetLibUnderlying,
} from '../prompts/assetsSelectPrompt';

function freezeUpdateOverrides(market: MarketIdentifier, cfgs: FreezeUpdate[]): string[] {
  return [
    `function _expectedFreezeChanges() internal pure override returns (address[] memory assets, bool[] memory frozen) {
      assets = new address[](${cfgs.length});
      frozen = new bool[](${cfgs.length});

      ${cfgs
        .map(
          (cfg, ix) => `assets[${ix}] = ${translateAssetToAssetLibUnderlying(cfg.asset, market)};
      frozen[${ix}] = ${cfg.shouldBeFrozen};`,
        )
        .join('\n')}
    }`,
  ];
}

export const freezeUpdates: FeatureModule<FreezeUpdate[]> = {
  value: FEATURE.FREEZE,
  description: 'Freeze/Unfreeze a reserve',
  cli: Effect.fn('freezeUpdates.cli')(function* ({market}) {
    const assets = yield* assetsSelectPrompt({
      message: 'Select the assets you want to change',
      market,
    });
    return yield* Effect.forEach(assets, (asset) =>
      Console.log(`collecting info for ${asset}`).pipe(
        Effect.andThen(Prompt.Confirm({message: 'Should the asset be frozen?'})),
        Effect.map((shouldBeFrozen): FreezeUpdate => ({asset, shouldBeFrozen})),
      ),
    );
  }),
  build({market, cfg}) {
    const response: CodeArtifact = {
      code: {
        execute: cfg.map(
          (cfg) =>
            `${market}.POOL_CONFIGURATOR.setReserveFreeze(${translateAssetToAssetLibUnderlying(
              cfg.asset,
              market,
            )}, ${cfg.shouldBeFrozen});`,
        ),
      },
      test: {
        fn: freezeUpdateOverrides(market, cfg),
        updatedAssets: cfg.map((cfg) => translateAssetToAssetLibUnderlying(cfg.asset, market)),
      },
    };
    return response;
  },
};
