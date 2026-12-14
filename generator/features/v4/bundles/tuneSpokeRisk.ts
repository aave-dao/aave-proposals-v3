import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifierV4} from '../../../types';
import {numberPrompt} from '../../../prompts/numberPrompt';
import {spokeKeys, assetKeys, assetLibAccessor, getV4Book} from '../marketBook';
import {selectHub, selectSpokes} from '../hubSpokeSelect';
import {readHubAssets, readHubSpokeAddresses} from '../onchain';
import {hubSpokeConfigUpdate} from '../hub/hubSpokeConfigUpdate';
import {V4HubSpokeConfigUpdate} from '../../types';
import {keepCurrent, literal} from '../sentinels';
import {sentinelBool} from '../sentinelPrompts';
import {Sentinel} from '../../types';

const sentinelNumber = (message: string): Prompt.Prompt<Sentinel> =>
  numberPrompt({message: `${message} (empty = keep current)`}).pipe(
    Prompt.map((v) => (v ? literal(v.replace(/\B(?=(\d{3})+(?!\d))/g, '_')) : keepCurrent())),
  );

export const tuneSpokeRisk: FeatureModule<V4HubSpokeConfigUpdate[]> = {
  value: FEATURE.V4_USECASE_TUNE_SPOKE_RISK,
  description: 'Bundle: tune Spoke caps/risk per (hub, spoke, asset) with on-chain validation',
  cli: Effect.fn('tuneSpokeRisk.cli')(function* ({market, cache}) {
    const m = market as MarketIdentifierV4;
    const book = getV4Book(m);
    const updates: V4HubSpokeConfigUpdate[] = [];
    let more = true;
    while (more) {
      const hub = yield* selectHub(m);
      const hubAssets = yield* readHubAssets(m, hub.address, cache.blockNumber);

      const candidateAssets = assetKeys(m).filter((k) =>
        hubAssets.some(
          (a) => a.underlying.toLowerCase() === (book.ASSETS[k].UNDERLYING as string).toLowerCase(),
        ),
      );
      const assets = yield* Prompt.MultiSelect({
        message: 'Select assets to tune (only assets already listed on hub are shown)',
        choices: candidateAssets.map((k) => ({title: k, value: k})),
        min: 1,
      });

      for (const asset of assets) {
        const underlying = book.ASSETS[asset].UNDERLYING as `0x${string}`;
        const hubAsset = hubAssets.find(
          (a) => a.underlying.toLowerCase() === underlying.toLowerCase(),
        )!;
        const registeredSpokeAddrs = yield* readHubSpokeAddresses(
          m,
          hub.address,
          hubAsset.assetId,
          cache.blockNumber,
        );
        const lowerRegistered = new Set(registeredSpokeAddrs.map((a) => a.toLowerCase()));
        const candidateSpokes = spokeKeys(m).filter((k) =>
          lowerRegistered.has((book.SPOKES[k] as string).toLowerCase()),
        );
        if (candidateSpokes.length === 0) {
          yield* Console.log(`No spokes registered on ${hub.key} for ${asset}; skipping.`);
          continue;
        }
        const spokes = yield* selectSpokes(m, {
          message: `Select spokes for ${asset}`,
          only: candidateSpokes,
        });
        for (const spoke of spokes) {
          updates.push({
            hubLib: hub.expr,
            hub: hub.key,
            underlying: assetLibAccessor(m, asset),
            spoke: spoke.expr,
            addCap: yield* sentinelNumber(`${spoke.key}/${asset} addCap`),
            drawCap: yield* sentinelNumber(`${spoke.key}/${asset} drawCap`),
            riskPremiumThreshold: yield* sentinelNumber(
              `${spoke.key}/${asset} riskPremiumThreshold (bps)`,
            ),
            active: yield* sentinelBool(`${spoke.key}/${asset} active?`),
            halted: yield* sentinelBool(`${spoke.key}/${asset} halted?`),
          });
        }
      }
      more = yield* Prompt.Confirm({message: 'Tune more spokes?', initial: false});
    }
    return updates;
  }),
  build({options, market, cache, cfg, configs}) {
    if (cfg.length === 0) return {code: {}};
    return hubSpokeConfigUpdate.build({options, market, cache, cfg, configs});
  },
};
