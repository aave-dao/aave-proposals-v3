import {Console, Effect, Option, Path, Schema, Stdio} from 'effect';
import {Argument, CliOutput, Command, Flag, GlobalFlag, Prompt} from 'effect/cli';
import {getDate, isWhitelabelMarket, pascalCase} from './common';
import {
  AnyFeatureModule,
  MARKETS,
  MarketConfig,
  MarketConfigs,
  MarketIdentifier,
  Options,
  VOTING_NETWORK,
} from './types';
import {featureModulesFor} from './features/registry';
import {hydrate as hydrateLabels} from './features/v4/labelRegistry';
import {generateProposalFiles, writeFiles} from './generator';
import {fetchMarketCache} from './effect/chain';
import {ConfigFileLoadError, FeatureBuildError} from './effect/errors';
import {validateWith} from './prompts/validate';

const flags = {
  force: Flag.Boolean('force').pipe(
    Flag.withAlias('f'),
    Flag.withDescription('force creation (might overwrite existing files)'),
    Flag.withDefault(false),
  ),
  markets: Flag.Literals('markets', MARKETS).pipe(Flag.withAlias('p'), Flag.atLeast(0)),
  title: Flag.String('title').pipe(
    Flag.withAlias('t'),
    Flag.withDescription('aip title'),
    Flag.optional,
  ),
  author: Flag.String('author').pipe(
    Flag.withAlias('a'),
    Flag.withDescription('author'),
    Flag.optional,
  ),
  discussion: Flag.String('discussion').pipe(
    Flag.withAlias('d'),
    Flag.withDescription('forum link'),
    Flag.optional,
  ),
  snapshot: Flag.String('snapshot').pipe(
    Flag.withAlias('s'),
    Flag.withDescription('snapshot link'),
    Flag.optional,
  ),
  votingNetwork: Flag.Literals('votingNetwork', Object.values(VOTING_NETWORK)).pipe(
    Flag.withAlias('v'),
    Flag.withDescription('network where voting should take place for the proposal'),
    Flag.optional,
  ),
  configFile: Flag.String('configFile').pipe(
    Flag.withAlias('c'),
    Flag.withDescription('path to config file'),
    Flag.optional,
  ),
  update: Flag.Boolean('update').pipe(
    Flag.withAlias('u'),
    Flag.withDescription('when used with -c update block height'),
    Flag.withDefault(false),
  ),
  // `-p A B` lists several markets, and every market after the first arrives as an operand.
  moreMarkets: Argument.Literals('markets', MARKETS).pipe(Argument.variadic()),
};

type Flags = Command.Command.Config.Infer<typeof flags>;

type GivenOptions = Partial<
  Pick<
    Options,
    | 'force'
    | 'title'
    | 'author'
    | 'discussion'
    | 'snapshot'
    | 'votingNetwork'
    | 'configFile'
    | 'update'
  > & {markets: MarketIdentifier[]}
>;
type FlagName = keyof GivenOptions;

const FLAG_ALIASES: Record<string, FlagName> = {
  f: 'force',
  p: 'markets',
  t: 'title',
  a: 'author',
  d: 'discussion',
  s: 'snapshot',
  v: 'votingNetwork',
  c: 'configFile',
  u: 'update',
};
const BOOLEAN_FLAGS: ReadonlyArray<FlagName> = ['force', 'update'];

const isFlagName = (name: string): name is FlagName =>
  Object.values(FLAG_ALIASES).some((flag) => flag === name);

// config.ts serializes the options in insertion order, which has always been the order the
// flags were typed in, so the given flags are replayed in argv order.
export const flagOrder = (args: ReadonlyArray<string>): FlagName[] => {
  const order: FlagName[] = [];
  const add = (name: FlagName) => {
    if (!order.includes(name)) order.push(name);
  };
  for (const arg of args) {
    if (arg === '--') break;
    if (arg.startsWith('--')) {
      const name = arg.slice(2).split('=')[0];
      if (isFlagName(name)) add(name);
    } else if (arg.startsWith('-') && arg.length > 1) {
      for (const letter of arg.slice(1)) {
        const name = FLAG_ALIASES[letter];
        if (!name) break;
        add(name);
        if (!BOOLEAN_FLAGS.includes(name)) break;
      }
    }
  }
  return order;
};

const givenOptions = (flags: Flags, args: ReadonlyArray<string>): GivenOptions => {
  const markets = [...flags.markets, ...flags.moreMarkets];
  const values: GivenOptions = {
    force: flags.force || undefined,
    markets: markets.length > 0 ? markets : undefined,
    title: Option.getOrUndefined(flags.title),
    author: Option.getOrUndefined(flags.author),
    discussion: Option.getOrUndefined(flags.discussion),
    snapshot: Option.getOrUndefined(flags.snapshot),
    votingNetwork: Option.getOrUndefined(flags.votingNetwork),
    configFile: Option.getOrUndefined(flags.configFile),
    update: flags.update || undefined,
  };
  const given: GivenOptions = {};
  for (const name of flagOrder(args)) {
    if (values[name] !== undefined) Object.assign(given, {[name]: values[name]});
  }
  return given;
};

const nonEmpty = (error: string) => validateWith((v) => v.length > 0 || error);

const collectOptions = Effect.fn('collectOptions')(function* (given: GivenOptions) {
  const markets =
    given.markets ??
    (yield* Prompt.MultiSelect({
      message: 'Markets this proposal targets',
      choices: MARKETS.map((market) => ({title: market, value: market})),
      min: 1,
    }));
  const governed = markets.some((market) => !isWhitelabelMarket(market));

  const title =
    given.title ||
    (yield* Prompt.String({
      message:
        'Short title of your proposal that will be used as contract name(please refrain from including author or date)',
      validate: validateWith((input) => {
        if (input.length == 0) return "Your title can't be empty";
        // fully qualified identifiers are not allowed to be longer then 300 chars on etherscan api
        // the path is roughly src(3)/date(8)_title/title_date(8):title_date(8), so 3 + 3*8 + 3 title.length
        // so 80 sounds like a reasonable upper bound to stay below 300 character limit
        if (input.trim().length > 80) return 'Your title is to long';
        return true;
      }),
    }));

  let author = given.author;
  if (!author) {
    author = yield* Prompt.String({
      message: 'Author of your proposal',
      validate: nonEmpty("Your author can't be empty"),
    });
  } else if (author.includes('TTT')) {
    const name = yield* Prompt.String({
      message: 'Skyward proposal, please provide the name this proposal should be attributed to',
      validate: nonEmpty("Author name can't be empty"),
    });
    author = author.replace('TTT', name);
  }

  const discussion =
    !given.discussion && governed
      ? yield* Prompt.String({message: 'Link to forum discussion'})
      : undefined;
  const snapshot =
    !given.snapshot && governed ? yield* Prompt.String({message: 'Link to snapshot'}) : undefined;
  const votingNetwork =
    !given.votingNetwork && governed
      ? yield* Prompt.Select({
          message: 'Select network where voting should takes place for the proposal',
          choices: Object.values(VOTING_NETWORK).map((v) => ({
            title: v != VOTING_NETWORK.AVALANCHE ? v : VOTING_NETWORK.AVALANCHE + ' (DEFAULT)',
            value: v,
            selected: v === VOTING_NETWORK.AVALANCHE,
          })),
        })
      : undefined;

  const options: Options = {
    ...given,
    markets,
    title,
    shortName: pascalCase(title),
    date: getDate(),
    author,
    ...(discussion !== undefined ? {discussion} : {}),
    ...(snapshot !== undefined ? {snapshot} : {}),
    ...(votingNetwork !== undefined ? {votingNetwork} : {}),
  };
  return options;
});

const buildArtifact = (
  module: AnyFeatureModule,
  options: Options,
  market: MarketIdentifier,
  marketConfig: MarketConfig,
) =>
  Effect.try({
    try: () =>
      module.build({
        options,
        market,
        cfg: marketConfig.configs[module.value],
        cache: marketConfig.cache,
        configs: marketConfig.configs,
      }),
    catch: (cause) => new FeatureBuildError({market, feature: module.value, cause}),
  });

const collectMarket = Effect.fn('collectMarket')(function* (
  options: Options,
  market: MarketIdentifier,
) {
  const marketConfig: MarketConfig = {
    configs: {},
    artifacts: [],
    cache: yield* fetchMarketCache(market),
  };
  const modules = featureModulesFor(market);
  const features = yield* Prompt.MultiSelect({
    message: `What do you want to do on ${market}?`,
    choices: modules.map((m) => ({title: m.description, value: m.value})),
  });
  for (const feature of features) {
    const module = modules.find((m) => m.value === feature)!;
    marketConfig.configs[feature] = yield* module.cli({
      options,
      market,
      cache: marketConfig.cache,
      configs: marketConfig.configs,
    });
    marketConfig.artifacts.push(yield* buildArtifact(module, options, market, marketConfig));
  }
  return marketConfig;
});

const LabeledEntity = Schema.Struct({
  label: Schema.String,
  address: Schema.String,
  kind: Schema.Literals(['hub', 'spoke', 'tokenizationSpoke', 'asset', 'account']),
});

const StoredMarket = Schema.Struct({
  // each feature's `build` is the one that reads its own config
  configs: Schema.Record(Schema.String, Schema.Any),
  cache: Schema.Struct({blockNumber: Schema.Number}),
  labels: Schema.optionalKey(Schema.Record(Schema.String, LabeledEntity)),
});

const ConfigModule = Schema.Struct({
  config: Schema.Struct({
    rootOptions: Options,
    marketOptions: Schema.Record(Schema.String, StoredMarket),
  }),
});

const isMarket = Schema.is(Schema.Literals(MARKETS));

// Checked with `Schema.is` instead of decoded, because decoding rebuilds objects in schema
// order and the stored options are written back to config.ts in the order they were read.
const loadConfigFile = Effect.fn('loadConfigFile')(function* (file: string) {
  const path = yield* Path.Path;
  const module: unknown = yield* Effect.tryPromise({
    try: () => import(path.join(process.cwd(), file)),
    catch: (cause) => new ConfigFileLoadError({path: file, cause}),
  });
  if (Schema.is(ConfigModule)(module)) return module.config;
  const issue = yield* Effect.flip(Schema.decodeUnknownEffect(ConfigModule)(module));
  return yield* new ConfigFileLoadError({path: file, cause: issue});
});

const fromConfigFile = Effect.fn('fromConfigFile')(function* (file: string, given: GivenOptions) {
  const config = yield* loadConfigFile(file);
  const options: Options = {...given, ...config.rootOptions};
  const marketConfigs: MarketConfigs = {};
  for (const [market, stored] of Object.entries(config.marketOptions)) {
    if (isMarket(market)) marketConfigs[market] = {...stored, artifacts: []};
  }
  for (const market of options.markets) {
    const marketConfig = marketConfigs[market];
    if (!marketConfig) {
      marketConfigs[market] = yield* collectMarket(options, market);
      continue;
    }
    hydrateLabels(market as any, marketConfig.labels);
    const modules = featureModulesFor(market);
    for (const feature of Object.keys(marketConfig.configs)) {
      const module = modules.find((m) => m.value === feature)!;
      if (options.update) marketConfig.cache = yield* fetchMarketCache(market);
      marketConfig.artifacts.push(yield* buildArtifact(module, options, market, marketConfig));
    }
  }
  return {options, marketConfigs};
});

const interactive = Effect.fn('interactive')(function* (given: GivenOptions) {
  const options = yield* collectOptions(given);
  const marketConfigs: MarketConfigs = {};
  for (const market of options.markets) {
    marketConfigs[market] = yield* collectMarket(options, market);
  }
  return {options, marketConfigs};
});

export const generate = Command.make('proposal-generator', flags, (flags) =>
  Effect.gen(function* () {
    const given = givenOptions(flags, yield* (yield* Stdio.Stdio).args);
    const {options, marketConfigs} = yield* given.configFile
      ? fromConfigFile(given.configFile, given)
      : interactive(given);
    yield* generateProposalFiles(options, marketConfigs).pipe(
      Effect.flatMap((files) => writeFiles(options, files)),
      Effect.tapError(() => Console.log(JSON.stringify({options, marketConfigs}, null, 2))),
    );
  }),
).pipe(Command.withDescription('CLI to generate aave proposals'));

// commander's `-V`, which leaves `-v` to the voting network
const Version = GlobalFlag.Action({
  flag: Flag.Boolean('version').pipe(
    Flag.withAlias('V'),
    Flag.withDescription('output the version number'),
    Flag.withDefault(false),
  ),
  run: (_, {command, version}) =>
    Effect.gen(function* () {
      const presenter = yield* CliOutput.Presenter;
      yield* presenter.present({_tag: 'Version', name: command.name, version});
    }),
});

export const builtIns = GlobalFlag.BuiltIns.map((flag) =>
  flag === GlobalFlag.Version ? Version : flag,
);
