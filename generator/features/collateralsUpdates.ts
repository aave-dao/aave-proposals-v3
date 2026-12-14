import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifier} from '../types';
import {CollateralUpdate, CollateralUpdatePartial} from './types';
import {
  assetsSelectPrompt,
  translateAssetToAssetLibUnderlying,
} from '../prompts/assetsSelectPrompt';
import {percentPrompt, translateJsPercentToSol} from '../prompts/percentPrompt';

export const fetchCollateralUpdate = (
  market: MarketIdentifier,
  required?: boolean,
): Prompt.Prompt<CollateralUpdatePartial> =>
  Prompt.all({
    ltv: percentPrompt({
      message: 'Loan to value',
      required,
    }),
    liqThreshold: percentPrompt({
      message: 'Liquidation Threshold',
      required,
    }),
    liqBonus: percentPrompt({
      message: 'Liquidation bonus',
      required,
    }),
    liqProtocolFee: percentPrompt({
      message: 'Liquidation protocol fee',
      required,
    }),
  });

type CollateralUpdates = CollateralUpdate[];

function renderCollateralUpdates(
  market: MarketIdentifier,
  cfgs: CollateralUpdates,
  varName: string,
) {
  return cfgs
    .map(
      (cfg, ix) => `${varName}[${ix}] = IAaveV3ConfigEngine.CollateralUpdate({
               asset: ${translateAssetToAssetLibUnderlying(cfg.asset, market)},
               ltv: ${translateJsPercentToSol(cfg.ltv)},
               liqThreshold: ${translateJsPercentToSol(cfg.liqThreshold)},
               liqBonus: ${translateJsPercentToSol(cfg.liqBonus)},
               liqProtocolFee: ${translateJsPercentToSol(cfg.liqProtocolFee)}
             });`,
    )
    .join('\n');
}

function collateralUpdateOverrides(market: MarketIdentifier, cfgs: CollateralUpdates): string[] {
  return [
    `function _expectedCollateralChanges() internal pure override returns (IAaveV3ConfigEngine.CollateralUpdate[] memory) {
      IAaveV3ConfigEngine.CollateralUpdate[] memory collateralUpdate;
      collateralUpdate = new IAaveV3ConfigEngine.CollateralUpdate[](${cfgs.length});

      ${renderCollateralUpdates(market, cfgs, 'collateralUpdate')}
      return collateralUpdate;
    }`,
  ];
}

export const collateralsUpdates: FeatureModule<CollateralUpdates> = {
  value: FEATURE.COLLATERALS_UPDATE,
  description: 'CollateralsUpdates (ltv,lt,lb,liqProtocolFee,eModeCategory)',
  cli: Effect.fn('collateralsUpdates.cli')(function* ({market}) {
    yield* Console.log(`Fetching information for Collateral Updates on ${market}`);

    const assets = yield* assetsSelectPrompt({
      message: 'Select the assets you want to amend',
      market,
    });
    return yield* Effect.forEach(assets, (asset) =>
      Console.log(`collecting info for ${asset}`).pipe(
        Effect.andThen(fetchCollateralUpdate(market)),
        Effect.map((update): CollateralUpdate => ({asset, ...update})),
      ),
    );
  }),
  build({market, cfg}) {
    const response: CodeArtifact = {
      code: {
        fn: [
          `function collateralsUpdates() public pure override returns (IAaveV3ConfigEngine.CollateralUpdate[] memory) {
          IAaveV3ConfigEngine.CollateralUpdate[] memory collateralUpdate = new IAaveV3ConfigEngine.CollateralUpdate[](${
            cfg.length
          });

          ${renderCollateralUpdates(market, cfg, 'collateralUpdate')}

          return collateralUpdate;
        }`,
        ],
      },
      test: {
        fn: collateralUpdateOverrides(market, cfg),
        updatedAssets: cfg.map((cfg) => translateAssetToAssetLibUnderlying(cfg.asset, market)),
      },
    };
    return response;
  },
};
