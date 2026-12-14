import {Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifierV4} from '../../../types';
import {V4SpokePositionManagerUpdate} from '../../types';
import {positionManagerKeys, positionManagerLibAccessor} from '../marketBook';
import {selectSpoke} from '../hubSpokeSelect';
import {accessorIdentifier, shortKey, testAddressRef, wrapAddress} from '../testHelpers';

export const spokePositionManagerUpdate: FeatureModule<V4SpokePositionManagerUpdate[]> = {
  value: FEATURE.V4_SPOKE_POSITION_MANAGER_UPDATE,
  description: 'Spoke: activate/deactivate PositionManagers',
  cli: Effect.fn('spokePositionManagerUpdate.cli')(function* ({market}) {
    const m = market as MarketIdentifierV4;
    const response: V4SpokePositionManagerUpdate[] = [];
    let more = true;
    while (more) {
      const spoke = yield* selectSpoke(m);
      const pms = yield* Prompt.MultiSelect({
        message: 'Select PositionManagers',
        choices: positionManagerKeys(m).map((k) => ({title: k, value: k})),
        min: 1,
      });
      const active = yield* Prompt.Confirm({message: 'Active?', initial: true});
      for (const pm of pms) {
        response.push({
          spokeLib: spoke.expr,
          spoke: spoke.expr,
          positionManager: positionManagerLibAccessor(m, pm) as `0x${string}`,
          active,
        });
      }
      more = yield* Prompt.Confirm({message: 'Configure another spoke?', initial: false});
    }
    return response;
  }),
  build({market, cfg}) {
    const entries = cfg.map(
      (c) => `items[__INDEX__] = IConfigEngine.PositionManagerUpdate({
        spokeConfigurator: ${market}.SPOKE_CONFIGURATOR,
        spoke: ${wrapAddress(c.spoke)},
        positionManager: ${wrapAddress(c.positionManager)},
        active: ${c.active}
      });`,
    );
    const inputAsserts = cfg.map((c) =>
      [
        `assertEq(items[__INDEX__].spoke, ${testAddressRef(c.spoke)}, 'spoke');`,
        `assertEq(items[__INDEX__].positionManager, ${wrapAddress(c.positionManager)}, 'positionManager');`,
        `assertEq(items[__INDEX__].active, ${c.active}, 'active');`,
      ].join('\n        '),
    );
    const testFns = cfg.map((c) => {
      const spokeKey = accessorIdentifier(c.spoke);
      const pmKey = shortKey(c.positionManager);
      return `function test_spokePositionManagerUpdate_${spokeKey}_${pmKey}() public {
        GovV3Helpers.executePayload(vm, address(proposal));
        assertEq(
          ISpoke(${testAddressRef(c.spoke)}).isPositionManagerActive(${wrapAddress(c.positionManager)}),
          ${c.active},
          'positionManager active mismatch'
        );
      }`;
    });
    const response: CodeArtifact = {
      code: {
        v4Getters: {
          spokePositionManagerUpdates: {
            returnType: 'IConfigEngine.PositionManagerUpdate',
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
