import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifier} from '../types';
import {IERC20Metadata_ABI} from '@aave-effect/evm';
import {CHAIN_TO_CHAIN_ID, getMarketChain, getExplorerLink, toSolidityIdentifier} from '../common';
import {testExecuteProposal} from '../utils/constants';
import {EmissionUpdate} from './types';
import {addressPrompt, translateJsAddressToSol} from '../prompts/addressPrompt';
import {readChain} from '../effect/chain';

const fetchEmission = Effect.fn('fetchEmission')(function* (market: MarketIdentifier) {
  const asset = yield* addressPrompt({
    message: 'Address of the reward asset for which emission admin will be set',
    required: true,
  });

  const symbol = yield* readChain(market, 'ERC20.symbol', (client) =>
    client.readContract({address: asset, abi: IERC20Metadata_ABI, functionName: 'symbol'}),
  ).pipe(
    Effect.catch((e) =>
      Console.log('could not fetch the symbol - this is likely an error').pipe(
        Effect.andThen(Console.log(e)),
        Effect.as(''),
      ),
    ),
  );

  const admin = yield* addressPrompt({
    message: `Address of the emission admin for the selected reward asset (${symbol})`,
    required: true,
  });
  return {
    asset: asset,
    symbol: toSolidityIdentifier(symbol),
    admin: admin,
  } satisfies EmissionUpdate;
});

export const emissionUpdates: FeatureModule<EmissionUpdate[]> = {
  value: FEATURE.EMISSION,
  description: 'Set the emission admin for an asset',
  cli: Effect.fn('emissionUpdates.cli')(function* ({market}) {
    const response: EmissionUpdate[] = [];
    let more: boolean = true;
    while (more) {
      response.push(yield* fetchEmission(market));
      more = yield* Prompt.Confirm({
        message: 'Do you want to assign an emission admin to another asset?',
        initial: false,
      });
    }
    return response;
  }),
  build({market, cfg}) {
    const response: CodeArtifact = {
      code: {
        constants: cfg
          .map((cfg) => {
            const chainId = CHAIN_TO_CHAIN_ID[getMarketChain(market)];
            return [
              `// ${getExplorerLink(chainId, cfg.asset)}\naddress public constant ${cfg.symbol} = ${translateJsAddressToSol(cfg.asset)};`,
              `// ${getExplorerLink(chainId, cfg.admin)}\naddress public constant ${cfg.symbol}_ADMIN = ${translateJsAddressToSol(cfg.admin)};`,
            ];
          })
          .flat(),
        execute: cfg.map(
          (cfg) =>
            `IEmissionManager(${market}.EMISSION_MANAGER).setEmissionAdmin(${cfg.symbol}, ${cfg.symbol}_ADMIN);`,
        ),
      },
      test: {
        fn: cfg.map(
          (cfg) => `function test_${cfg.symbol}Admin() public {
            ${testExecuteProposal(market)}
            assertEq(IEmissionManager(${market}.EMISSION_MANAGER).getEmissionAdmin(${translateJsAddressToSol(cfg.asset)}), ${translateJsAddressToSol(cfg.admin)});
          }`,
        ),
      },
      aip: {
        specification: cfg.map(
          (cfg) =>
            `The emission admin role for [${cfg.symbol}](${getExplorerLink(CHAIN_TO_CHAIN_ID[getMarketChain(market)], cfg.asset)}) is granted to [${cfg.admin}](${getExplorerLink(CHAIN_TO_CHAIN_ID[getMarketChain(market)], cfg.admin)}).\n`,
        ),
      },
    };
    return response;
  },
};
