import {ConfigProvider, Effect, Layer} from 'effect';
import {CliConfig, Command} from 'effect/cli';
import {FetchHttpClient} from 'effect/http';
import {NodeRuntime, NodeServices} from '@effect/platform-node';
import {Rpc} from '@aave-effect/chains';
import {builtIns, generate} from './command';
import {Formatter} from './effect/Formatter';
import {ProjectRoot} from './effect/ProjectRoot';

// like `dotenv/config`: `.env` only fills in what the environment leaves unset
const DotEnv = ConfigProvider.layerAdd(
  ConfigProvider.fromDotEnv().pipe(Effect.orElseSucceed(() => ConfigProvider.fromUnknown({}))),
);

const MainLayer = Layer.mergeAll(
  Rpc.layer.pipe(Layer.provide(FetchHttpClient.layer)),
  Formatter.layer,
  ProjectRoot.layer,
  CliConfig.layer({builtIns}),
).pipe(Layer.provideMerge(DotEnv), Layer.provideMerge(NodeServices.layer));

Command.run(generate, {version: '1.0.0'}).pipe(Effect.provide(MainLayer), NodeRuntime.runMain);
