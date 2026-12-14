import {Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule} from '../../../types';
import {addressPrompt} from '../../../prompts/addressPrompt';
import {accessManagerRoleMembership} from '../access/accessManagerRoleMembership';
import {accessManagerRoleUpdate} from '../access/accessManagerRoleUpdate';
import {V4RoleMembership, V4RoleUpdate} from '../../types';
import {keepCurrentUint64, keepCurrentUint32, literal, renderSentinel} from '../sentinels';
import {Sentinel} from '../../types';
import {mergeArtifact} from '../bundleHelpers';

type BundleCfg = {
  memberships: V4RoleMembership[];
  updates: V4RoleUpdate[];
};

const sentinelUint64 = (message: string): Prompt.Prompt<Sentinel> =>
  Prompt.String({message: `${message} (empty = keep current)`}).pipe(
    Prompt.map((v) => (v ? literal(v) : keepCurrentUint64())),
  );

const sentinelUint32 = (message: string): Prompt.Prompt<Sentinel> =>
  Prompt.String({message: `${message} (empty = keep current)`}).pipe(
    Prompt.map((v) => (v ? literal(v) : keepCurrentUint32())),
  );

export const manageRole: FeatureModule<BundleCfg> = {
  value: FEATURE.V4_USECASE_MANAGE_ROLE,
  description: 'Bundle: grant/revoke a role and optionally update its metadata',
  cli: Effect.fn('manageRole.cli')(function* () {
    const result: BundleCfg = {memberships: [], updates: []};
    let more = true;
    while (more) {
      const roleId = yield* Prompt.String({message: 'Role ID (uint64)'});
      const grant = yield* Prompt.Confirm({
        message: 'Grant the role? (no = revoke)',
        initial: true,
      });
      const account = yield* addressPrompt({message: 'Account', required: true});
      const executionDelay = grant
        ? yield* Prompt.String({message: 'Execution delay (seconds, uint32)', default: '0'})
        : '0';
      result.memberships.push({
        roleId,
        account: account as `0x${string}`,
        granted: grant,
        executionDelay,
      });

      const wantMeta = yield* Prompt.Confirm({
        message: 'Also update this role metadata (admin/guardian/grantDelay/label)?',
        initial: false,
      });
      if (wantMeta) {
        const admin = yield* sentinelUint64('New admin role (uint64)');
        const guardian = yield* sentinelUint64('New guardian role (uint64)');
        const grantDelay = yield* sentinelUint32('New grant delay (uint32, seconds)');
        const label = yield* Prompt.String({message: 'New label (empty = keep current)'});
        const labelUpdate = label
          ? yield* Prompt.Confirm({
              message: 'Is the role already labeled? (relabel clears the existing label first)',
              initial: false,
            })
          : false;
        result.updates.push({roleId, admin, guardian, grantDelay, label, labelUpdate});
      }
      more = yield* Prompt.Confirm({message: 'Manage another role?', initial: false});
    }
    return result;
  }),
  build({options, market, cache, cfg, configs}) {
    const artifact: CodeArtifact = {code: {}};
    if (cfg.memberships.length > 0) {
      mergeArtifact(
        artifact,
        accessManagerRoleMembership.build({
          options,
          market,
          cache,
          cfg: cfg.memberships,
          configs,
        }),
      );
    }
    if (cfg.updates.length > 0) {
      mergeArtifact(
        artifact,
        accessManagerRoleUpdate.build({
          options,
          market,
          cache,
          cfg: cfg.updates,
          configs,
        }),
      );
    }
    return artifact;
  },
};
