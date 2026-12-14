import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifierV4} from '../../../types';
import {V4HubSpokeToAssetsAddition} from '../../types';
import {numberPrompt} from '../../../prompts/numberPrompt';
import {percentPrompt} from '../../../prompts/percentPrompt';
import {groupThousands, percentToBps} from '../units';
import {assetKeys, assetLibAccessor} from '../marketBook';
import {selectHub, selectSpoke} from '../hubSpokeSelect';
import {
  accessorIdentifier,
  assetIdentifier,
  checksumAddress,
  testAddressRef,
  wrapAddress,
} from '../testHelpers';

/// Appends to the registration already targeting the same (hub, spoke) instead of pushing
/// a second one, so onboarding N assets on a spoke collects them under a single entry.
export function pushSpokeAssets(
  additions: V4HubSpokeToAssetsAddition[],
  target: Omit<V4HubSpokeToAssetsAddition, 'assets'>,
  assets: V4HubSpokeToAssetsAddition['assets'],
): void {
  const existing = additions.find((a) => a.hubLib === target.hubLib && a.spoke === target.spoke);
  if (existing) existing.assets.push(...assets);
  else additions.push({...target, assets: [...assets]});
}

export const hubSpokeToAssetsAddition: FeatureModule<V4HubSpokeToAssetsAddition[]> = {
  value: FEATURE.V4_HUB_SPOKE_TO_ASSETS_ADDITION,
  description: 'Hub: register a Spoke for multiple assets',
  cli: Effect.fn('hubSpokeToAssetsAddition.cli')(function* ({market}) {
    const m = market as MarketIdentifierV4;
    const response: V4HubSpokeToAssetsAddition[] = [];
    let more = true;
    while (more) {
      const hub = yield* selectHub(m);
      const spoke = yield* selectSpoke(m, {raw: true});
      const assets = yield* Prompt.MultiSelect({
        message: 'Select assets to register on the spoke',
        choices: assetKeys(m).map((k) => ({title: k, value: k})),
        min: 1,
      });
      const assetConfigs = [] as V4HubSpokeToAssetsAddition['assets'];
      for (const asset of assets) {
        yield* Console.log(`Config for ${asset} on ${spoke.key}`);
        const addCap = (yield* numberPrompt({message: `${asset} addCap (whole units)`})) || '0';
        const drawCap = (yield* numberPrompt({message: `${asset} drawCap (whole units)`})) || '0';
        const riskPremiumThreshold =
          (yield* percentPrompt({message: `${asset} riskPremiumThreshold (%)`})) || '0';
        let active = true;
        let halted = false;
        const customize = yield* Prompt.Confirm({
          message: `${asset}: customize active/halted flags?`,
          initial: false,
        });
        if (customize) {
          active = yield* Prompt.Confirm({message: `${asset} active?`, initial: true});
          halted = yield* Prompt.Confirm({message: `${asset} halted?`, initial: false});
        }
        assetConfigs.push({
          underlying: assetLibAccessor(m, asset),
          addCap,
          drawCap,
          riskPremiumThreshold,
          active,
          halted,
        });
      }
      pushSpokeAssets(response, {hubLib: hub.expr, hub: hub.key, spoke: spoke.expr}, assetConfigs);
      more = yield* Prompt.Confirm({message: 'Register another spoke?', initial: false});
    }
    return response;
  }),
  build({market, cfg}) {
    const entries = cfg.map((c) => {
      const inner = c.assets
        .map(
          (a, jx) => `subAssets[${jx}] = IConfigEngine.SpokeAssetConfig({
            underlying: ${checksumAddress(a.underlying)},
            config: IHub.SpokeConfig({
              addCap: ${groupThousands(a.addCap)},
              drawCap: ${groupThousands(a.drawCap)},
              riskPremiumThreshold: ${percentToBps(a.riskPremiumThreshold)},
              active: ${a.active},
              halted: ${a.halted}
            })
          });`,
        )
        .join('\n');
      return `{
        IConfigEngine.SpokeAssetConfig[] memory subAssets = new IConfigEngine.SpokeAssetConfig[](${c.assets.length});
        ${inner}
        items[__INDEX__] = IConfigEngine.SpokeToAssetsAddition({
          hubConfigurator: ${market}.HUB_CONFIGURATOR,
          hub: ${wrapAddress(c.hubLib)},
          spoke: ${wrapAddress(c.spoke)},
          assets: subAssets
        });
      }`;
    });
    const inputAsserts = cfg.map((c) =>
      [
        `assertEq(items[__INDEX__].spoke, ${testAddressRef(c.spoke)}, 'spoke');`,
        `assertEq(items[__INDEX__].assets.length, ${c.assets.length}, 'assets length');`,
        ...c.assets.flatMap((a, jx) => [
          `assertEq(items[__INDEX__].assets[${jx}].underlying, ${testAddressRef(a.underlying)}, 'underlying');`,
          `assertEq(uint256(items[__INDEX__].assets[${jx}].config.addCap), ${groupThousands(a.addCap)}, 'addCap');`,
          `assertEq(uint256(items[__INDEX__].assets[${jx}].config.drawCap), ${groupThousands(a.drawCap)}, 'drawCap');`,
          `assertEq(uint256(items[__INDEX__].assets[${jx}].config.riskPremiumThreshold), ${percentToBps(a.riskPremiumThreshold)}, 'riskPremiumThreshold');`,
          `assertEq(items[__INDEX__].assets[${jx}].config.active, ${a.active}, 'active');`,
          `assertEq(items[__INDEX__].assets[${jx}].config.halted, ${a.halted}, 'halted');`,
        ]),
      ].join('\n        '),
    );
    const testFns: string[] = [];
    for (const c of cfg) {
      const hubKey = accessorIdentifier(c.hubLib);
      const spokeKey = accessorIdentifier(c.spoke);
      for (const a of c.assets) {
        const assetKey = assetIdentifier(a.underlying);
        testFns.push(
          `function test_hubSpokeToAssetsAddition_${hubKey}_${spokeKey}_${assetKey}() public {
            GovV3Helpers.executePayload(vm, address(proposal));
            IHub hub = IHub(${wrapAddress(c.hubLib)});
            uint256 assetId = hub.getAssetId(${testAddressRef(a.underlying)});
            assertTrue(hub.isSpokeListed(assetId, ${testAddressRef(c.spoke)}), 'spoke not listed');
            IHub.SpokeConfig memory cfg = hub.getSpokeConfig(assetId, ${testAddressRef(c.spoke)});
            assertEq(uint256(cfg.addCap), uint256(${groupThousands(a.addCap)}), 'addCap mismatch');
            assertEq(uint256(cfg.drawCap), uint256(${groupThousands(a.drawCap)}), 'drawCap mismatch');
            assertEq(uint256(cfg.riskPremiumThreshold), uint256(${percentToBps(a.riskPremiumThreshold)}), 'riskPremiumThreshold mismatch');
            assertEq(cfg.active, ${a.active}, 'active mismatch');
            assertEq(cfg.halted, ${a.halted}, 'halted mismatch');
          }`,
        );
      }
    }
    const response: CodeArtifact = {
      code: {
        v4Getters: {
          hubSpokeToAssetsAdditions: {
            returnType: 'IConfigEngine.SpokeToAssetsAddition',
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
