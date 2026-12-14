import {Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifierV4} from '../../../types';
import {V4SpokeDynamicReserveConfigAddition} from '../../types';
import {percentPrompt} from '../../../prompts/percentPrompt';
import {percentToBps} from '../units';
import {assetKeys, assetLibAccessor} from '../marketBook';
import {selectHub, selectSpoke} from '../hubSpokeSelect';
import {accessorIdentifier, shortKey, checksumAddress, wrapAddress} from '../testHelpers';

export const spokeDynamicReserveConfigAddition: FeatureModule<
  V4SpokeDynamicReserveConfigAddition[]
> = {
  value: FEATURE.V4_SPOKE_DYNAMIC_RESERVE_CONFIG_ADDITION,
  description: 'Spoke: add a dynamic reserve config',
  cli: Effect.fn('spokeDynamicReserveConfigAddition.cli')(function* ({market}) {
    const m = market as MarketIdentifierV4;
    const response: V4SpokeDynamicReserveConfigAddition[] = [];
    let more = true;
    while (more) {
      const hub = yield* selectHub(m);
      const spoke = yield* selectSpoke(m);
      const asset = yield* Prompt.Select({
        message: 'Select asset',
        choices: assetKeys(m).map((k) => ({title: k, value: k})),
      });
      response.push({
        spokeLib: spoke.expr,
        spoke: spoke.expr,
        hub: hub.expr,
        underlying: assetLibAccessor(m, asset),
        dynamicConfig: {
          collateralFactor: (yield* percentPrompt({message: 'collateralFactor (%)'})) || '0',
          maxLiquidationBonus:
            (yield* percentPrompt({message: 'maxLiquidationBonus (%, full value e.g. 104)'})) ||
            '0',
          liquidationFee: (yield* percentPrompt({message: 'liquidationFee (%)'})) || '0',
        },
      });
      more = yield* Prompt.Confirm({message: 'Add another?', initial: false});
    }
    return response;
  }),
  build({market, cfg}) {
    const entries = cfg.map(
      (c) => `items[__INDEX__] = IConfigEngine.DynamicReserveConfigAddition({
        spokeConfigurator: ${market}.SPOKE_CONFIGURATOR,
        spoke: ${wrapAddress(c.spoke)},
        hub: ${wrapAddress(c.hub)},
        underlying: ${checksumAddress(c.underlying)},
        dynamicConfig: ISpoke.DynamicReserveConfig({
          collateralFactor: uint16(${percentToBps(c.dynamicConfig.collateralFactor)}),
          maxLiquidationBonus: uint32(${percentToBps(c.dynamicConfig.maxLiquidationBonus)}),
          liquidationFee: uint16(${percentToBps(c.dynamicConfig.liquidationFee)})
        })
      });`,
    );
    const testFns = cfg.map((c) => {
      const spokeKey = accessorIdentifier(c.spoke);
      const assetKey = shortKey(c.underlying);
      return `function test_spokeDynamicReserveConfigAddition_${spokeKey}_${assetKey}() public {
        GovV3Helpers.executePayload(vm, address(proposal));
        ISpoke spoke = ISpoke(${wrapAddress(c.spoke)});
        IHub hub = IHub(${wrapAddress(c.hub)});
        uint256 assetId = hub.getAssetId(${checksumAddress(c.underlying)});
        uint256 reserveId = spoke.getReserveId(address(hub), assetId);
        ISpoke.Reserve memory reserve = spoke.getReserve(reserveId);
        ISpoke.DynamicReserveConfig memory dyn = spoke.getDynamicReserveConfig(reserveId, reserve.dynamicConfigKey);
        assertEq(uint256(dyn.collateralFactor), uint256(${percentToBps(c.dynamicConfig.collateralFactor)}), 'collateralFactor mismatch');
        assertEq(uint256(dyn.maxLiquidationBonus), uint256(${percentToBps(c.dynamicConfig.maxLiquidationBonus)}), 'maxLiquidationBonus mismatch');
        assertEq(uint256(dyn.liquidationFee), uint256(${percentToBps(c.dynamicConfig.liquidationFee)}), 'liquidationFee mismatch');
      }`;
    });
    const response: CodeArtifact = {
      code: {
        v4Getters: {
          spokeDynamicReserveConfigAdditions: {
            returnType: 'IConfigEngine.DynamicReserveConfigAddition',
            entries,
          },
        },
      },
      test: {fn: testFns},
    };
    return response;
  },
};
