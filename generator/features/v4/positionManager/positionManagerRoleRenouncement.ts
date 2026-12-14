import {Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifierV4} from '../../../types';
import {V4PMRoleRenouncement} from '../../types';
import {addressPrompt} from '../../../prompts/addressPrompt';
import {positionManagerKeys, positionManagerLibAccessor} from '../marketBook';
import {selectSpoke} from '../hubSpokeSelect';
import {accessorIdentifier, shortKey} from '../testHelpers';
import {buildAddressConstant} from '../constants';

export const positionManagerRoleRenouncement: FeatureModule<V4PMRoleRenouncement[]> = {
  value: FEATURE.V4_PM_ROLE_RENOUNCEMENT,
  description: 'PositionManager: renounce a role',
  cli: Effect.fn('positionManagerRoleRenouncement.cli')(function* ({market}) {
    const m = market as MarketIdentifierV4;
    const response: V4PMRoleRenouncement[] = [];
    let more = true;
    while (more) {
      const pm = yield* Prompt.Select({
        message: 'Select PositionManager',
        choices: positionManagerKeys(m).map((k) => ({title: k, value: k})),
      });
      const spoke = yield* selectSpoke(m);
      const user = yield* addressPrompt({message: 'User to renounce role for', required: true});
      response.push({
        positionManager: positionManagerLibAccessor(m, pm) as `0x${string}`,
        spoke: spoke.expr,
        user: user as `0x${string}`,
      });
      more = yield* Prompt.Confirm({message: 'Add another?', initial: false});
    }
    return response;
  }),
  build({market, cfg}) {
    const constants: string[] = [];
    const entries = cfg.map((c, ix) => {
      const userName = `PM_ROLE_RENOUNCE_USER_${ix}`;
      constants.push(buildAddressConstant(market, userName, c.user));
      return `items[__INDEX__] = IConfigEngine.PositionManagerRoleRenouncement({
        positionManager: address(${c.positionManager}),
        spoke: address(${c.spoke}),
        user: ${userName}
      });`;
    });
    const testFns = cfg.map((c, ix) => {
      const pmKey = shortKey(c.positionManager);
      const spokeKey = accessorIdentifier(c.spoke);
      const userName = `PM_ROLE_RENOUNCE_USER_${ix}`;
      return `function test_positionManagerRoleRenouncement_${pmKey}_${spokeKey}_${ix}() public {
        GovV3Helpers.executePayload(vm, address(proposal));
        assertFalse(
          ISpoke(address(${c.spoke})).isPositionManager(proposal.${userName}(), address(${c.positionManager})),
          'role not renounced'
        );
      }`;
    });
    const response: CodeArtifact = {
      code: {
        constants,
        v4Getters: {
          positionManagerRoleRenouncements: {
            returnType: 'IConfigEngine.PositionManagerRoleRenouncement',
            entries,
          },
        },
      },
      test: {fn: testFns},
    };
    return response;
  },
};
