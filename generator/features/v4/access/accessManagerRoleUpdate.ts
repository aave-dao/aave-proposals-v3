import {Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule} from '../../../types';
import {V4RoleUpdate} from '../../types';
import {keepCurrentUint64, keepCurrentUint32, literal, renderSentinel} from '../sentinels';
import {Sentinel} from '../../types';
import {isLiteral, literalValue} from '../testHelpers';
import {sanitizeIdentifier} from '../constants';

const uint64SentinelPrompt = (message: string): Prompt.Prompt<Sentinel> =>
  Prompt.String({message: `${message} (empty = keep current)`}).pipe(
    Prompt.map((v) => (v ? literal(v) : keepCurrentUint64())),
  );

const uint32SentinelPrompt = (message: string): Prompt.Prompt<Sentinel> =>
  Prompt.String({message: `${message} (empty = keep current)`}).pipe(
    Prompt.map((v) => (v ? literal(v) : keepCurrentUint32())),
  );

export const accessManagerRoleUpdate: FeatureModule<V4RoleUpdate[]> = {
  value: FEATURE.V4_AM_ROLE_UPDATE,
  description: 'AccessManager: update role admin, guardian, grant delay, and/or label',
  cli: Effect.fn('accessManagerRoleUpdate.cli')(function* () {
    const response: V4RoleUpdate[] = [];
    let more = true;
    while (more) {
      const roleId = yield* Prompt.String({message: 'Role ID (uint64)'});
      const admin = yield* uint64SentinelPrompt('New admin role (uint64)');
      const guardian = yield* uint64SentinelPrompt('New guardian role (uint64)');
      const grantDelay = yield* uint32SentinelPrompt('New grant delay (uint32, seconds)');
      const label = yield* Prompt.String({message: 'New label (empty = keep current)'});
      const labelUpdate = label
        ? yield* Prompt.Confirm({
            message: 'Is the role already labeled? (relabel clears the existing label first)',
            initial: false,
          })
        : false;
      response.push({
        roleId,
        admin,
        guardian,
        grantDelay,
        label,
        labelUpdate,
      });
      more = yield* Prompt.Confirm({message: 'Add another?', initial: false});
    }
    return response;
  }),
  build({market, cfg}) {
    const entries = cfg.map(
      (c) => `items[__INDEX__] = IConfigEngine.RoleUpdate({
        authority: address(${market}.ACCESS_MANAGER),
        roleId: ${c.roleId},
        admin: ${renderSentinel(c.admin)},
        guardian: ${renderSentinel(c.guardian)},
        grantDelay: ${renderSentinel(c.grantDelay)},
        label: '${c.label.replace(/'/g, "\\'")}',
        labelUpdate: ${c.labelUpdate}
      });`,
    );
    const testFns = cfg.map((c, ix) => {
      const fnSuffix = `${sanitizeIdentifier(c.roleId)}_${ix}`;
      const asserts: string[] = [];
      if (isLiteral(c.admin)) {
        asserts.push(
          `assertEq(uint256(IAccessManager(address(${market}.ACCESS_MANAGER)).getRoleAdmin(uint64(${c.roleId}))), uint256(${literalValue(c.admin)}), 'admin mismatch');`,
        );
      }
      if (isLiteral(c.guardian)) {
        asserts.push(
          `assertEq(uint256(IAccessManager(address(${market}.ACCESS_MANAGER)).getRoleGuardian(uint64(${c.roleId}))), uint256(${literalValue(c.guardian)}), 'guardian mismatch');`,
        );
      }
      if (isLiteral(c.grantDelay)) {
        asserts.push(
          `assertEq(uint256(IAccessManager(address(${market}.ACCESS_MANAGER)).getRoleGrantDelay(uint64(${c.roleId}))), uint256(${literalValue(c.grantDelay)}), 'grantDelay mismatch');`,
        );
      }
      return `function test_accessManagerRoleUpdate_${fnSuffix}() public {
        GovV3Helpers.executePayload(vm, address(proposal));
        ${asserts.join('\n        ')}
      }`;
    });
    const response: CodeArtifact = {
      code: {
        v4Getters: {
          accessManagerRoleUpdates: {
            returnType: 'IConfigEngine.RoleUpdate',
            entries,
          },
        },
      },
      test: {fn: testFns},
    };
    return response;
  },
};
