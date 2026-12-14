import {Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifierV4} from '../../../types';
import {positionManagerKeys} from '../marketBook';
import {selectSpokes} from '../hubSpokeSelect';
import {accessManagerTargetFunctionRoleUpdate} from '../access/accessManagerTargetFunctionRoleUpdate';
import {spokePositionManagerUpdate} from '../spoke/spokePositionManagerUpdate';
import {positionManagerSpokeRegistration} from '../positionManager/positionManagerSpokeRegistration';
import {
  V4TargetFunctionRoleUpdate,
  V4SpokePositionManagerUpdate,
  V4PMSpokeRegistration,
} from '../../types';
import {positionManagerLibAccessor} from '../marketBook';
import {mergeArtifact} from '../bundleHelpers';

type BundleCfg = {
  targetFunctionRoles: V4TargetFunctionRoleUpdate[];
  spokeActivations: V4SpokePositionManagerUpdate[];
  pmRegistrations: V4PMSpokeRegistration[];
};

export const wirePositionManager: FeatureModule<BundleCfg> = {
  value: FEATURE.V4_USECASE_WIRE_POSITION_MANAGER,
  description: 'Bundle: wire a PositionManager (selectors + spoke activations + PM registrations)',
  cli: Effect.fn('wirePositionManager.cli')(function* ({market}) {
    const m = market as MarketIdentifierV4;
    const result: BundleCfg = {targetFunctionRoles: [], spokeActivations: [], pmRegistrations: []};
    const pm = yield* Prompt.Select({
      message: 'Select PositionManager',
      choices: positionManagerKeys(m).map((k) => ({title: k, value: k})),
    });
    const pmAccessor = positionManagerLibAccessor(m, pm) as `0x${string}`;

    const wantSelectors = yield* Prompt.Confirm({
      message: 'Grant selectors a role on the PM via AccessManager?',
      initial: true,
    });
    if (wantSelectors) {
      const roleId = yield* Prompt.String({message: 'Role ID (uint64)'});
      const selectorsCsv = yield* Prompt.String({
        message: 'Selectors (comma-separated, e.g. 0x12345678,0xabcdef00)',
      });
      const selectors = selectorsCsv
        .split(',')
        .map((s) => s.trim())
        .filter(Boolean);
      result.targetFunctionRoles.push({
        target: pmAccessor,
        selectors,
        roleId,
      });
    }

    const spokes = yield* selectSpokes(m, {
      message: 'Activate/deactivate PM on which spokes?',
    });
    const active = yield* Prompt.Confirm({
      message: 'Activate (yes) or deactivate (no)?',
      initial: true,
    });
    for (const spoke of spokes) {
      result.spokeActivations.push({
        spokeLib: spoke.expr,
        spoke: spoke.expr,
        positionManager: pmAccessor,
        active,
      });
    }

    const wantPmReg = yield* Prompt.Confirm({
      message: 'Also call registerSpoke on the PM side?',
      initial: true,
    });
    if (wantPmReg) {
      for (const spoke of spokes) {
        result.pmRegistrations.push({
          positionManager: pmAccessor,
          spoke: spoke.expr,
          registered: active,
        });
      }
    }
    return result;
  }),
  build({options, market, cache, cfg, configs}) {
    const artifact: CodeArtifact = {code: {}};
    if (cfg.targetFunctionRoles.length > 0) {
      mergeArtifact(
        artifact,
        accessManagerTargetFunctionRoleUpdate.build({
          options,
          market,
          cache,
          cfg: cfg.targetFunctionRoles,
          configs,
        }),
      );
    }
    if (cfg.spokeActivations.length > 0) {
      mergeArtifact(
        artifact,
        spokePositionManagerUpdate.build({
          options,
          market,
          cache,
          cfg: cfg.spokeActivations,
          configs,
        }),
      );
    }
    if (cfg.pmRegistrations.length > 0) {
      mergeArtifact(
        artifact,
        positionManagerSpokeRegistration.build({
          options,
          market,
          cache,
          cfg: cfg.pmRegistrations,
          configs,
        }),
      );
    }
    return artifact;
  },
};
