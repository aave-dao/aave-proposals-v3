import {Console, Effect, FileSystem, Path} from 'effect';
import {Prompt} from 'effect/cli';
import {generateContractName, generateFolderName, isWhitelabelMarket} from './common';
import {proposalTemplate} from './templates/proposal.template';
import {testTemplate} from './templates/test.template';
import {ConfigFile, Files, MarketConfigs, MarketIdentifier, Options} from './types';
import {generateScript} from './templates/script.template';
import {generateZkSyncScript} from './templates/zksync.script.template';
import {generateAIP} from './templates/aip.template';
import {finalizeV4Artifacts, finalizeV4EntityConstants} from './features/v4/bundleHelpers';
import {snapshot as labelSnapshot} from './features/v4/labelRegistry';
import {Formatter} from './effect/Formatter';
import {TemplateError} from './effect/errors';
import {ProjectRoot} from './effect/ProjectRoot';

const render = (template: string, f: () => string) =>
  Effect.try({try: f, catch: (cause) => new TemplateError({template, cause})});

const configFileSource = (options: Options, marketConfigs: MarketConfigs) => {
  const marketOptions: ConfigFile['marketOptions'] = {};
  for (const market of Object.keys(marketConfigs) as MarketIdentifier[]) {
    const labels = labelSnapshot(market as any);
    marketOptions[market] = {
      configs: marketConfigs[market]!.configs,
      cache: marketConfigs[market]!.cache,
      ...(Object.keys(labels).length > 0 ? {labels} : {}),
    };
  }
  const config: ConfigFile = {rootOptions: options, marketOptions};
  return `import {ConfigFile} from '../../generator/types';
    export const config: ConfigFile = ${JSON.stringify(config)}`;
};

export const generateProposalFiles = Effect.fn('generateProposalFiles')(function* (
  options: Options,
  marketConfigs: MarketConfigs,
) {
  const {format} = yield* Formatter;
  // Keep this order: the config snapshots the label registry before the v4 finalizers run,
  // and each market is finalized right before its own templates read its artifacts.
  const jsonConfig = yield* format('ts', configFileSource(options, marketConfigs));

  yield* Console.log('generating script');
  const defaultScript = yield* format(
    'sol',
    yield* render('script', () => generateScript(options)),
  );
  const zkSyncScript = Object.keys(marketConfigs).includes('AaveV3ZkSync')
    ? yield* format('sol', yield* render('zkSync script', () => generateZkSyncScript(options)))
    : undefined;

  yield* Console.log('generating aip');
  const aip = yield* format('md', yield* render('aip', () => generateAIP(options, marketConfigs)));

  const payloads = yield* Effect.forEach(options.markets, (market) =>
    Effect.gen(function* () {
      const marketConfig = marketConfigs[market]!;
      const test = yield* render(`test (${market})`, () => {
        // merges the v4 getters (and the tests over them) before the test template reads
        // the artifacts, so a getter fed by several features is asserted once as a whole
        finalizeV4Artifacts(marketConfig);
        finalizeV4EntityConstants(marketConfig, market);
        return testTemplate(options, marketConfig, market);
      });
      const payload = yield* render(`payload (${market})`, () =>
        proposalTemplate(options, marketConfig, market),
      );
      return {
        market,
        payload: yield* format('sol', payload),
        test: yield* format('sol', test),
        contractName: generateContractName(options, market),
      };
    }),
  );

  return {
    jsonConfig,
    scripts: zkSyncScript === undefined ? {defaultScript} : {defaultScript, zkSyncScript},
    aip,
    payloads,
  } satisfies Files;
});

export const generateFiles = (options: Options, marketConfigs: MarketConfigs): Promise<Files> =>
  Effect.runPromise(
    generateProposalFiles(options, marketConfigs).pipe(Effect.provide(Formatter.layer)),
  );

export const writeFiles = Effect.fn('writeFiles')(function* (options: Options, files: Files) {
  const fs = yield* FileSystem.FileSystem;
  const path = yield* Path.Path;
  const root = yield* ProjectRoot;
  const {jsonConfig, scripts, aip, payloads} = files;
  const baseName = generateFolderName(options);
  const baseFolder = path.join(root, 'src', baseName);
  const zkSyncBaseFolder = path.join(root, 'zksync/src', baseName);

  const baseExists = yield* fs.exists(baseFolder);
  if (baseExists || (scripts.zkSyncScript && (yield* fs.exists(zkSyncBaseFolder)))) {
    if (!options.force && baseExists) {
      const proceed = yield* Prompt.Confirm({
        message: 'A proposal already exists at that location, do you want to continue?',
        initial: false,
      });
      if (!proceed) return;
    }
  } else {
    yield* fs.makeDirectory(baseFolder, {recursive: true});
    if (scripts.zkSyncScript) yield* fs.makeDirectory(zkSyncBaseFolder, {recursive: true});
  }

  const askBeforeWrite = Effect.fn('askBeforeWrite')(function* (target: string, content: string) {
    if (!options.force && (yield* fs.exists(target))) {
      if ((yield* fs.readFileString(target)) === content) return;
      const overwrite = yield* Prompt.Confirm({
        message: `A file already exists at ${target} do you want to overwrite`,
        initial: false,
      });
      if (!overwrite) return;
    }
    yield* fs.writeFileString(target, content);
  });

  const scriptName = `${generateContractName(options)}.s.sol`;
  yield* askBeforeWrite(path.join(baseFolder, 'config.ts'), jsonConfig);
  if (options.markets.some((market) => !isWhitelabelMarket(market))) {
    yield* askBeforeWrite(path.join(baseFolder, `${options.shortName}.md`), aip);
  }
  yield* askBeforeWrite(path.join(baseFolder, scriptName), scripts.defaultScript);
  if (scripts.zkSyncScript) {
    yield* askBeforeWrite(path.join(zkSyncBaseFolder, scriptName), scripts.zkSyncScript);
  }
  for (const {market, payload, test, contractName} of payloads) {
    const folder = market === 'AaveV3ZkSync' ? zkSyncBaseFolder : baseFolder;
    yield* askBeforeWrite(path.join(folder, `${contractName}.sol`), payload);
    yield* askBeforeWrite(path.join(folder, `${contractName}.t.sol`), test);
  }
});
