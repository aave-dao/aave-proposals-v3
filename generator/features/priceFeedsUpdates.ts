import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule} from '../types';
import {PriceFeedUpdate, PriceFeedUpdatePartial} from './types';
import {addressPrompt, translateJsAddressToSol} from '../prompts/addressPrompt';
import {
  assetsSelectPrompt,
  translateAssetToAssetLibUnderlying,
} from '../prompts/assetsSelectPrompt';

const fetchPriceFeedUpdate = (): Prompt.Prompt<PriceFeedUpdatePartial> =>
  Prompt.all({
    priceFeed: addressPrompt({
      message: 'New price feed address',
      required: true,
    }),
  });

export const priceFeedsUpdates: FeatureModule<PriceFeedUpdate[]> = {
  value: FEATURE.PRICE_FEEDS_UPDATE,
  description: 'PriceFeedsUpdates (replacing priceFeeds)',
  cli: Effect.fn('priceFeedsUpdates.cli')(function* ({market}) {
    const assets = yield* assetsSelectPrompt({
      message: 'Select the assets you want to amend',
      market,
    });
    return yield* Effect.forEach(assets, (asset) =>
      Console.log(`collecting info for ${asset}`).pipe(
        Effect.andThen(fetchPriceFeedUpdate()),
        Effect.map((update): PriceFeedUpdate => ({asset, ...update})),
      ),
    );
  }),
  build({market, cfg}) {
    const response: CodeArtifact = {
      code: {
        fn: [
          `function priceFeedsUpdates() public pure override returns (IAaveV3ConfigEngine.PriceFeedUpdate[] memory) {
          IAaveV3ConfigEngine.PriceFeedUpdate[] memory priceFeedUpdates = new IAaveV3ConfigEngine.PriceFeedUpdate[](${
            cfg.length
          });

          ${cfg
            .map(
              (cfg, ix) => `priceFeedUpdates[${ix}] = IAaveV3ConfigEngine.PriceFeedUpdate({
               asset: ${translateAssetToAssetLibUnderlying(cfg.asset, market)},
               priceFeed: ${translateJsAddressToSol(cfg.priceFeed)}
             });`,
            )
            .join('\n')}

          return priceFeedUpdates;
        }`,
        ],
      },
    };
    return response;
  },
};
