import {Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifier} from '../../../types';
import {V4TargetFunctionRoleUpdate} from '../../types';
import {addressPrompt} from '../../../prompts/addressPrompt';
import {buildAddressConstant, sanitizeIdentifier} from '../constants';
import {accessorIdentifier, wrapAddress} from '../testHelpers';

/// Test asserting every wiring the payload declares for `targetTestRef` landed on the
/// AccessManager. Matching on the target rather than on a config position, as the getter
/// also carries the wiring of every other feature in the payload.
export function rolesWiredTest(key: string, targetTestRef: string, referenceExpr: string): string {
  return `function test_rolesWired_${key}() public {
        IConfigEngine.TargetFunctionRoleUpdate[] memory items = proposal.accessManagerTargetFunctionRoleUpdates();
        GovV3Helpers.executePayload(vm, address(proposal));
        uint256 matched;
        for (uint256 i; i < items.length; ++i) {
          if (items[i].target != ${targetTestRef}) continue;
          _assertRolesWired(items[i], ${referenceExpr});
          ++matched;
        }
        assertGt(matched, 0, 'no wiring for target');
      }`;
}

/// Name of the payload constant holding a raw-address target. Derived from the address
/// rather than the config position, so the same target named by two features yields one
/// constant instead of two colliding ones.
function targetConstantName(c: V4TargetFunctionRoleUpdate): string {
  return `ROLE_${sanitizeIdentifier(c.roleId)}_TARGET_${accessorIdentifier(c.target)}`;
}

/// Codegen for a target-function-role update's `target`: a raw address is emitted as
/// a named constant; a codegen expr (accessor or payload constant) is used directly.
function targetCodegen(
  market: MarketIdentifier,
  constants: string[],
  c: V4TargetFunctionRoleUpdate,
): string {
  if (c.target.startsWith('0x')) {
    const targetName = targetConstantName(c);
    constants.push(buildAddressConstant(market, targetName, c.target as `0x${string}`));
    return targetName;
  }
  return wrapAddress(c.target);
}

/// Solidity-identifier-safe key for a target, used in generated test names.
function targetIdentifier(c: V4TargetFunctionRoleUpdate): string {
  if (c.target.startsWith('0x')) return targetConstantName(c);
  return accessorIdentifier(c.target);
}

function targetTestCodegen(c: V4TargetFunctionRoleUpdate): string {
  if (c.target.startsWith('0x')) return `proposal.${targetConstantName(c)}()`;
  if (c.target.includes('.')) return `address(${c.target})`;
  return `proposal.${c.target}()`;
}

export const accessManagerTargetFunctionRoleUpdate: FeatureModule<V4TargetFunctionRoleUpdate[]> = {
  value: FEATURE.V4_AM_TARGET_FUNCTION_ROLE_UPDATE,
  description: 'AccessManager: map selectors to a role on a target',
  cli: Effect.fn('accessManagerTargetFunctionRoleUpdate.cli')(function* () {
    const response: V4TargetFunctionRoleUpdate[] = [];
    let more = true;
    while (more) {
      const target = yield* addressPrompt({message: 'Target contract address', required: true});
      const roleId = yield* Prompt.String({message: 'Role ID (uint64)'});
      const selectorsCsv = yield* Prompt.String({
        message: 'Selectors (comma-separated, e.g. 0x12345678,0xabcdef00)',
      });
      const selectors = selectorsCsv
        .split(',')
        .map((s) => s.trim())
        .filter(Boolean);
      response.push({
        target: target as `0x${string}`,
        selectors,
        roleId,
      });
      more = yield* Prompt.Confirm({message: 'Add another?', initial: false});
    }
    return response;
  }),
  build({market, cfg}) {
    const constants: string[] = [];
    const entries = cfg.map((c) => {
      const targetExpr = targetCodegen(market, constants, c);
      return `{
        bytes4[] memory selectors = new bytes4[](${c.selectors.length});
        ${c.selectors.map((s, jx) => `selectors[${jx}] = bytes4(${s});`).join('\n')}
        items[__INDEX__] = IConfigEngine.TargetFunctionRoleUpdate({
          authority: address(${market}.ACCESS_MANAGER),
          target: ${targetExpr},
          selectors: selectors,
          roleId: ${c.roleId}
        });
      }`;
    });
    const inputAsserts = cfg.map((c) =>
      [
        `assertEq(items[__INDEX__].authority, address(${market}.ACCESS_MANAGER), 'authority');`,
        `assertEq(items[__INDEX__].target, ${targetTestCodegen(c)}, 'target');`,
        `assertEq(uint256(items[__INDEX__].roleId), uint256(${c.roleId}), 'roleId');`,
      ].join('\n        '),
    );
    // one test per target, as the same target named twice yields a single test
    const byTarget = new Map<string, V4TargetFunctionRoleUpdate>();
    cfg.forEach((c) => byTarget.set(c.target, byTarget.get(c.target) ?? c));
    const testFns = [...byTarget.values()].map((c) =>
      rolesWiredTest(targetIdentifier(c), targetTestCodegen(c), 'address(0)'),
    );
    const response: CodeArtifact = {
      code: {
        constants,
        v4Getters: {
          accessManagerTargetFunctionRoleUpdates: {
            returnType: 'IConfigEngine.TargetFunctionRoleUpdate',
            entries,
            inputAsserts,
          },
        },
      },
      test: {fn: testFns},
    };
    return response;
  },
};
