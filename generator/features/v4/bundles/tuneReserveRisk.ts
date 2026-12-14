import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifierV4} from '../../../types';
import {numberPrompt} from '../../../prompts/numberPrompt';
import {assetKeys, assetLibAccessor, getV4Book} from '../marketBook';
import {selectHub, selectSpoke} from '../hubSpokeSelect';
import {readSpokeReserves} from '../onchain';
import {spokeReserveConfigUpdate} from '../spoke/spokeReserveConfigUpdate';
import {spokeLiquidationConfigUpdate} from '../spoke/spokeLiquidationConfigUpdate';
import {spokeDynamicReserveConfigUpdate} from '../spoke/spokeDynamicReserveConfigUpdate';
import {
  V4SpokeReserveConfigUpdate,
  V4SpokeLiquidationConfigUpdate,
  V4SpokeDynamicReserveConfigUpdate,
} from '../../types';
import {keepCurrent, literal} from '../sentinels';
import {sentinelAddress, sentinelBool} from '../sentinelPrompts';
import {Sentinel} from '../../types';
import {mergeArtifact} from '../bundleHelpers';

type BundleCfg = {
  reserveUpdates: V4SpokeReserveConfigUpdate[];
  liquidationUpdates: V4SpokeLiquidationConfigUpdate[];
  dynamicUpdates: V4SpokeDynamicReserveConfigUpdate[];
};

const sentinelNumber = (message: string): Prompt.Prompt<Sentinel> =>
  numberPrompt({message: `${message} (empty = keep current)`}).pipe(
    Prompt.map((v) => (v ? literal(v.replace(/\B(?=(\d{3})+(?!\d))/g, '_')) : keepCurrent())),
  );

export const tuneReserveRisk: FeatureModule<BundleCfg> = {
  value: FEATURE.V4_USECASE_TUNE_RESERVE_RISK,
  description:
    'Bundle: tune reserve risk (config + liquidation + dynamic) with on-chain validation',
  cli: Effect.fn('tuneReserveRisk.cli')(function* ({market, cache}) {
    const m = market as MarketIdentifierV4;
    const book = getV4Book(m);
    const result: BundleCfg = {reserveUpdates: [], liquidationUpdates: [], dynamicUpdates: []};
    let more = true;
    while (more) {
      const hub = yield* selectHub(m);
      const spoke = yield* selectSpoke(m);
      const reserves = yield* readSpokeReserves(m, spoke.address, cache.blockNumber);
      const candidateAssets = assetKeys(m).filter((k) =>
        reserves.some(
          (r) => r.underlying.toLowerCase() === (book.ASSETS[k].UNDERLYING as string).toLowerCase(),
        ),
      );
      if (candidateAssets.length === 0) {
        yield* Console.log(`No listed reserves on ${spoke.key}; skipping.`);
        more = yield* Prompt.Confirm({message: 'Tune more?', initial: false});
        continue;
      }
      const assets = yield* Prompt.MultiSelect({
        message: `Select reserves on ${spoke.key} to tune`,
        choices: candidateAssets.map((k) => ({title: k, value: k})),
        min: 1,
      });

      const wantReserveCfg = yield* Prompt.Confirm({
        message: 'Update reserve config?',
        initial: true,
      });
      const wantLiquidation = yield* Prompt.Confirm({
        message: 'Update spoke-wide liquidation config?',
        initial: false,
      });
      const wantDynamic = yield* Prompt.Confirm({
        message: 'Update dynamic reserve config?',
        initial: false,
      });

      for (const asset of assets) {
        if (wantReserveCfg) {
          result.reserveUpdates.push({
            spokeLib: spoke.expr,
            spoke: spoke.expr,
            hub: hub.expr,
            underlying: assetLibAccessor(m, asset),
            priceSource: yield* sentinelAddress(`${asset} priceSource`),
            collateralRisk: yield* sentinelNumber(`${asset} collateralRisk (bps)`),
            paused: yield* sentinelBool(`${asset} paused?`),
            frozen: yield* sentinelBool(`${asset} frozen?`),
            borrowable: yield* sentinelBool(`${asset} borrowable?`),
            receiveSharesEnabled: yield* sentinelBool(`${asset} receiveSharesEnabled?`),
          });
        }
        if (wantDynamic) {
          const dynamicConfigKey = yield* Prompt.String({
            message: `${asset} dynamicConfigKey (uint32)`,
          });
          result.dynamicUpdates.push({
            spokeLib: spoke.expr,
            spoke: spoke.expr,
            hub: hub.expr,
            underlying: assetLibAccessor(m, asset),
            dynamicConfigKey,
            collateralFactor: yield* sentinelNumber(`${asset} collateralFactor (bps)`),
            maxLiquidationBonus: yield* sentinelNumber(`${asset} maxLiquidationBonus (bps)`),
            liquidationFee: yield* sentinelNumber(`${asset} liquidationFee (bps)`),
          });
        }
      }
      if (wantLiquidation) {
        result.liquidationUpdates.push({
          spokeLib: spoke.expr,
          spoke: spoke.expr,
          targetHealthFactor: yield* sentinelNumber('targetHealthFactor (WAD)'),
          healthFactorForMaxBonus: yield* sentinelNumber('healthFactorForMaxBonus (WAD)'),
          liquidationBonusFactor: yield* sentinelNumber('liquidationBonusFactor (bps)'),
        });
      }
      more = yield* Prompt.Confirm({message: 'Tune more?', initial: false});
    }
    return result;
  }),
  build({options, market, cache, cfg, configs}) {
    const artifact: CodeArtifact = {code: {}};
    if (cfg.reserveUpdates.length > 0) {
      mergeArtifact(
        artifact,
        spokeReserveConfigUpdate.build({
          options,
          market,
          cache,
          cfg: cfg.reserveUpdates,
          configs,
        }),
      );
    }
    if (cfg.liquidationUpdates.length > 0) {
      mergeArtifact(
        artifact,
        spokeLiquidationConfigUpdate.build({
          options,
          market,
          cache,
          cfg: cfg.liquidationUpdates,
          configs,
        }),
      );
    }
    if (cfg.dynamicUpdates.length > 0) {
      mergeArtifact(
        artifact,
        spokeDynamicReserveConfigUpdate.build({
          options,
          market,
          cache,
          cfg: cfg.dynamicUpdates,
          configs,
        }),
      );
    }
    return artifact;
  },
};
