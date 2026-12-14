import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifierV4} from '../../../types';
import {percentPrompt} from '../../../prompts/percentPrompt';
import {decimalPrompt} from '../../../prompts/decimalPrompt';
import {numberPrompt} from '../../../prompts/numberPrompt';
import {addressPrompt} from '../../../prompts/addressPrompt';
import {positionManagerKeys, positionManagerLibAccessor} from '../marketBook';
import {selectHub, selectSpoke} from '../hubSpokeSelect';
import {selectAsset} from '../assetSelect';
import {
  readSpokeReserves,
  isReserveListedOnSpoke,
  readHubAssets,
  isAssetListedOnHub,
} from '../onchain';
import {spokeReserveListing} from '../spoke/spokeReserveListing';
import {hubAssetListing} from '../hub/hubAssetListing';
import {promptHubAssetListing} from '../hub/hubAssetListingPrompt';
import {spokeReserveConfigUpdate} from '../spoke/spokeReserveConfigUpdate';
import {spokeLiquidationConfigUpdate} from '../spoke/spokeLiquidationConfigUpdate';
import {spokePositionManagerUpdate} from '../spoke/spokePositionManagerUpdate';
import {hubSpokeToAssetsAddition, pushSpokeAssets} from '../hub/hubSpokeToAssetsAddition';
import {accessWiringArtifact} from '../accessWiring';
import {
  V4SpokeReserveListing,
  V4SpokeReserveConfigUpdate,
  V4SpokeLiquidationConfigUpdate,
  V4SpokePositionManagerUpdate,
  V4HubSpokeToAssetsAddition,
  V4HubAssetListing,
  V4SpokeConfigEntry,
} from '../../types';
import {keepCurrent, keepCurrentAddress, literal, enabled, disabled} from '../sentinels';
import {mergeArtifact} from '../bundleHelpers';

type BundleCfg = {
  /// Codegen exprs of freshly deployed hubs/spokes needing their AccessManager wiring.
  freshHubs: string[];
  freshSpokes: string[];
  hubAssetListings: V4HubAssetListing[];
  listings: V4SpokeReserveListing[];
  updates: V4SpokeReserveConfigUpdate[];
  liquidationUpdates: V4SpokeLiquidationConfigUpdate[];
  hubSpokeAdditions: V4HubSpokeToAssetsAddition[];
  pmUpdates: V4SpokePositionManagerUpdate[];
};

const liquidationPrompt = Effect.fn('liquidationPrompt')(function* (spokeExpr: string) {
  const t = yield* decimalPrompt({
    message: 'targetHealthFactor (health factor, e.g. 1.05)',
    required: true,
  });
  const h = yield* decimalPrompt({
    message: 'healthFactorForMaxBonus (health factor)',
    required: true,
  });
  const b = (yield* percentPrompt({message: 'liquidationBonusFactor (%)'})) || '0';
  return {
    spokeLib: spokeExpr,
    spoke: spokeExpr,
    targetHealthFactor: literal(t),
    healthFactorForMaxBonus: literal(h),
    liquidationBonusFactor: literal(b),
  } satisfies V4SpokeLiquidationConfigUpdate;
});

const spokeReserveConfig = Effect.fn('spokeReserveConfig')(function* () {
  const config: V4SpokeReserveListing['config'] = {
    collateralRisk: (yield* percentPrompt({message: 'collateralRisk (%)'})) || '0',
    paused: false,
    frozen: false,
    borrowable: true,
    receiveSharesEnabled: true,
  };
  const customize = yield* Prompt.Confirm({
    message: 'Customize reserve flags (paused/frozen/borrowable/receiveShares)?',
    initial: false,
  });
  if (customize) {
    config.paused = yield* Prompt.Confirm({message: 'paused?', initial: false});
    config.frozen = yield* Prompt.Confirm({message: 'frozen?', initial: false});
    config.borrowable = yield* Prompt.Confirm({message: 'borrowable?', initial: true});
    config.receiveSharesEnabled = yield* Prompt.Confirm({
      message: 'receiveSharesEnabled?',
      initial: true,
    });
  }
  return config;
});

const spokeAssetConfig = Effect.fn('spokeAssetConfig')(function* (label: string) {
  const addCap = (yield* numberPrompt({message: `${label} addCap (whole units)`})) || '0';
  const drawCap = (yield* numberPrompt({message: `${label} drawCap (whole units)`})) || '0';
  const riskPremiumThreshold =
    (yield* percentPrompt({message: `${label} riskPremiumThreshold (%)`})) || '0';
  let active = true;
  let halted = false;
  if (
    yield* Prompt.Confirm({message: `${label}: customize active/halted flags?`, initial: false})
  ) {
    active = yield* Prompt.Confirm({message: `${label} active?`, initial: true});
    halted = yield* Prompt.Confirm({message: `${label} halted?`, initial: false});
  }
  return {
    addCap,
    drawCap,
    riskPremiumThreshold,
    active,
    halted,
  } satisfies Omit<V4SpokeConfigEntry, 'underlying'>;
});

const selectPositionManagers = (
  m: MarketIdentifierV4,
  spokeExpr: string,
): Prompt.Prompt<V4SpokePositionManagerUpdate[]> =>
  Prompt.MultiSelect({
    message: 'Enable PositionManagers on this spoke (none = skip)',
    choices: positionManagerKeys(m).map((k) => ({title: k, value: k})),
  }).pipe(
    Prompt.map((pms) =>
      pms.map((pm) => ({
        spokeLib: spokeExpr,
        spoke: spokeExpr,
        positionManager: positionManagerLibAccessor(m, pm) as `0x${string}`,
        active: true,
      })),
    ),
  );

export const onboardReserveToSpoke: FeatureModule<BundleCfg> = {
  value: FEATURE.V4_USECASE_ONBOARD_RESERVE_TO_SPOKE,
  description:
    'Bundle: onboard a reserve to a Spoke (fresh-spoke wiring, hub registration, listing, liquidation, position managers)',
  cli: Effect.fn('onboardReserveToSpoke.cli')(function* ({market, cache}) {
    const m = market as MarketIdentifierV4;
    const cfg: BundleCfg = {
      freshHubs: [],
      freshSpokes: [],
      hubAssetListings: [],
      listings: [],
      updates: [],
      liquidationUpdates: [],
      hubSpokeAdditions: [],
      pmUpdates: [],
    };
    const wiredSpokes = new Set<string>();
    const wiredHubs = new Set<string>();
    // liquidation thresholds and position managers are spoke-wide, so onboarding a
    // second asset to the same spoke must not push a second entry for it
    const configuredLiquidation = new Set<string>();
    const configuredPositionManagers = new Set<string>();
    let more = true;
    while (more) {
      const hub = yield* selectHub(m);
      const spoke = yield* selectSpoke(m);
      const asset = yield* selectAsset(m);
      const underlying = asset.underlying;

      if (hub.isNew && !wiredHubs.has(hub.expr)) {
        wiredHubs.add(hub.expr);
        if (
          yield* Prompt.Confirm({
            message: `Wire configurator, fee-minter & deficit-eliminator roles on fresh hub ${hub.key}?`,
            initial: true,
          })
        ) {
          cfg.freshHubs.push(hub.expr);
        }
      }
      if (spoke.isNew && !wiredSpokes.has(spoke.expr)) {
        wiredSpokes.add(spoke.expr);
        if (
          yield* Prompt.Confirm({
            message: `Wire SpokeConfigurator & user-position-updater roles on fresh spoke ${spoke.key}?`,
            initial: true,
          })
        ) {
          cfg.freshSpokes.push(spoke.expr);
        }
      }

      const existing = spoke.isNew
        ? undefined
        : isReserveListedOnSpoke(
            yield* readSpokeReserves(m, spoke.address, cache.blockNumber),
            underlying,
          );

      if (existing) {
        yield* Console.log(
          `${asset.label} is already listed on ${spoke.key} (reserveId=${existing.reserveId}). Falling back to config update.`,
        );
        if (yield* Prompt.Confirm({message: 'Apply a reserve config update?', initial: true})) {
          cfg.updates.push({
            spokeLib: spoke.expr,
            spoke: spoke.expr,
            hub: hub.expr,
            underlying: asset.expr,
            priceSource: keepCurrentAddress(),
            collateralRisk: keepCurrent(),
            paused: existing.paused ? disabled() : keepCurrent(),
            frozen: existing.frozen ? disabled() : keepCurrent(),
            borrowable: existing.borrowable ? keepCurrent() : enabled(),
            receiveSharesEnabled: keepCurrent(),
          });
        }
      } else {
        const onHub = hub.isNew
          ? undefined
          : isAssetListedOnHub(yield* readHubAssets(m, hub.address, cache.blockNumber), underlying);
        if (!onHub) {
          yield* Console.log(
            `${asset.label} is not registered on hub ${hub.key}. Collecting hub asset listing parameters first.`,
          );
          cfg.hubAssetListings.push(
            yield* promptHubAssetListing(m, {
              hubLib: hub.expr,
              hub: hub.key,
              underlying: asset.expr,
              underlyingAddress: underlying,
            }),
          );
        }
        if (
          yield* Prompt.Confirm({
            message: `Register ${asset.label} on hub ${hub.key} for spoke ${spoke.key}?`,
            initial: true,
          })
        ) {
          pushSpokeAssets(
            cfg.hubSpokeAdditions,
            {hubLib: hub.expr, hub: hub.key, spoke: spoke.expr},
            [{underlying: asset.expr, ...(yield* spokeAssetConfig(asset.label))}],
          );
        }
        const priceSource = yield* addressPrompt({message: 'Price source', required: true});
        cfg.listings.push({
          spokeLib: spoke.expr,
          spoke: spoke.expr,
          hub: hub.expr,
          underlying: asset.expr,
          priceSource: priceSource as `0x${string}`,
          config: yield* spokeReserveConfig(),
          dynamicConfig: {
            collateralFactor: (yield* percentPrompt({message: 'collateralFactor (%)'})) || '0',
            maxLiquidationBonus:
              (yield* percentPrompt({message: 'maxLiquidationBonus (%, full value e.g. 104)'})) ||
              '0',
            liquidationFee: (yield* percentPrompt({message: 'liquidationFee (%)'})) || '0',
          },
        });
        if (
          !configuredLiquidation.has(spoke.expr) &&
          (yield* Prompt.Confirm({
            message:
              'Configure liquidation thresholds for this spoke now? (recommended on first listing)',
            initial: true,
          }))
        ) {
          configuredLiquidation.add(spoke.expr);
          cfg.liquidationUpdates.push(yield* liquidationPrompt(spoke.expr));
        }
      }

      if (!configuredPositionManagers.has(spoke.expr)) {
        configuredPositionManagers.add(spoke.expr);
        cfg.pmUpdates.push(...(yield* selectPositionManagers(m, spoke.expr)));
      }

      more = yield* Prompt.Confirm({message: 'Onboard another reserve?', initial: false});
    }
    return cfg;
  }),
  build({options, market, cache, cfg, configs}) {
    const artifact: CodeArtifact = {code: {}};
    const delegate = (mod: {build: Function}, sub: unknown[]) => {
      if (sub.length > 0)
        mergeArtifact(artifact, mod.build({options, market, cache, cfg: sub, configs}));
    };
    const freshHubs = cfg.freshHubs ?? [];
    const freshSpokes = cfg.freshSpokes ?? [];
    if (freshHubs.length > 0 || freshSpokes.length > 0) {
      mergeArtifact(
        artifact,
        accessWiringArtifact(market as MarketIdentifierV4, {hubs: freshHubs, spokes: freshSpokes}),
      );
    }
    delegate(hubAssetListing, cfg.hubAssetListings ?? []);
    delegate(spokeReserveListing, cfg.listings ?? []);
    delegate(spokeReserveConfigUpdate, cfg.updates ?? []);
    delegate(spokeLiquidationConfigUpdate, cfg.liquidationUpdates ?? []);
    delegate(hubSpokeToAssetsAddition, cfg.hubSpokeAdditions ?? []);
    delegate(spokePositionManagerUpdate, cfg.pmUpdates ?? []);
    return artifact;
  },
};
