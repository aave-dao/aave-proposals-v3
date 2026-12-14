import {describe, expect, it} from '@effect/vitest';
import {Effect, Layer, Stdio} from 'effect';
import {CliConfig, Command} from 'effect/cli';
import {ChildProcessSpawner} from 'effect/process';
import {ChainId, Rpc} from '@aave-effect/chains';
import {builtIns, flagOrder, generate} from './command';
import {Formatter} from './effect/Formatter';
import {ProjectRoot} from './effect/ProjectRoot';
import {Keystroke, scriptedTerminal} from './effect/testing';

const BLOCK = 24_000_000;

const runCli = (args: ReadonlyArray<string>, strokes: ReadonlyArray<Keystroke>) => {
  const written = new Map<string, string>();
  const terminal = scriptedTerminal(strokes, {
    exists: () => Effect.succeed(false),
    makeDirectory: () => Effect.void,
    writeFileString: (path, content) => Effect.sync(() => void written.set(path, content)),
  });
  const blockNumber = () => `0x${BLOCK.toString(16)}`;
  const layer = Layer.mergeAll(
    terminal.layer,
    Formatter.layer,
    Rpc.layerTest({[ChainId.mainnet]: blockNumber, [ChainId.polygon]: blockNumber}),
    Layer.succeed(ProjectRoot, '/repo'),
    Stdio.layerTest({args: Effect.succeed(args)}),
    CliConfig.layer({builtIns}),
    Layer.succeed(
      ChildProcessSpawner.ChildProcessSpawner,
      ChildProcessSpawner.make(() => Effect.die('unused')),
    ),
  );
  return Command.runWith(generate, {version: 'test'})(args).pipe(
    Effect.provide(layer),
    Effect.as(written),
  );
};

const configOf = (written: Map<string, string>) =>
  [...written].find(([path]) => path.endsWith('config.ts'))![1];

// "What do you want to do on <market>?": the cursor starts on "select all", and `up` wraps
// to the last choice, the custom-code placeholder.
const pickPlaceholder: Keystroke[] = [{key: 'up'}, {key: 'space'}, {key: 'enter'}];

describe('cli', () => {
  it.effect('generates a proposal from flags and the feature selection', () =>
    Effect.gen(function* () {
      const written = yield* runCli(
        [
          ...['-p', 'AaveV3Ethereum', '-t', 'Test Proposal', '-a', 'Aave Labs'],
          ...['-d', 'https://governance.aave.com/t/test', '-s', 'direct-to-aip'],
          ...['-v', 'AVALANCHE'],
        ],
        pickPlaceholder,
      );

      const files = [...written.keys()].map((path) => path.replace(/\d{8}/g, 'DATE')).sort();
      expect(files).toEqual([
        '/repo/src/DATE_AaveV3Ethereum_TestProposal/AaveV3Ethereum_TestProposal_DATE.sol',
        '/repo/src/DATE_AaveV3Ethereum_TestProposal/AaveV3Ethereum_TestProposal_DATE.t.sol',
        '/repo/src/DATE_AaveV3Ethereum_TestProposal/TestProposal.md',
        '/repo/src/DATE_AaveV3Ethereum_TestProposal/TestProposal_DATE.s.sol',
        '/repo/src/DATE_AaveV3Ethereum_TestProposal/config.ts',
      ]);
      expect(configOf(written)).toContain(`cache: {blockNumber: ${BLOCK}}`);
      expect(configOf(written)).toContain('configs: {OTHERS: {}}');
    }),
  );

  it.effect('parses the voting network as a scalar', () =>
    Effect.gen(function* () {
      const written = yield* runCli(
        [
          ...['-p', 'AaveV3Ethereum', '-t', 'T', '-a', 'A', '-d', 'D', '-s', 'S'],
          ...['--votingNetwork', 'AVALANCHE'],
        ],
        pickPlaceholder,
      );
      expect(configOf(written)).toContain("votingNetwork: 'AVALANCHE'");
    }),
  );

  it.effect('takes several markets after one -p', () =>
    Effect.gen(function* () {
      const written = yield* runCli(
        [
          ...['-p', 'AaveV3Ethereum', 'AaveV3Polygon'],
          ...['-t', 'T', '-a', 'A', '-d', 'D', '-s', 'S', '-v', 'POLYGON'],
        ],
        [...pickPlaceholder, ...pickPlaceholder],
      );
      expect(configOf(written)).toContain("markets: ['AaveV3Ethereum', 'AaveV3Polygon']");
    }),
  );

  it.effect('stores the options in the order the flags were given', () =>
    Effect.gen(function* () {
      const written = yield* runCli(
        [
          ...['-a', 'A', '-p', 'AaveV3Ethereum', '-f', '-v', 'POLYGON'],
          ...['-s', 'S', '-t', 'T', '-d', 'D'],
        ],
        pickPlaceholder,
      );
      const rootOptions = configOf(written).match(/rootOptions: \{([^}]*)\}/)![1];
      const keys = [...rootOptions.matchAll(/(\w+):/g)].map(([, key]) => key);
      expect(keys).toEqual([
        'author',
        'markets',
        'force',
        'votingNetwork',
        'snapshot',
        'title',
        'discussion',
        'shortName',
        'date',
      ]);
    }),
  );

  it.effect('rejects a market that does not exist', () =>
    Effect.gen(function* () {
      const exit = yield* runCli(['-p', 'AaveV9Moon'], []).pipe(Effect.exit);
      expect(exit._tag).toBe('Failure');
    }),
  );

  it('orders flags like commander', () => {
    expect(flagOrder(['-c', 'x.ts', '-f'])).toEqual(['configFile', 'force']);
    expect(flagOrder(['-fu', '--configFile=x.ts'])).toEqual(['force', 'update', 'configFile']);
    expect(flagOrder(['--markets', 'AaveV3Ethereum', '-tFoo'])).toEqual(['markets', 'title']);
  });
});
