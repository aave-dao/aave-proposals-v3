import {Console, Effect, FileSystem, Layer, Path, Schema} from 'effect';
import {ChildProcess, ChildProcessSpawner} from 'effect/process';
import {NodeRuntime, NodeServices} from '@effect/platform-node';
import {generateProposalFiles, writeFiles} from '../generator';
import {generateFolderName} from '../common';
import {allModulesFixture, useCasesFixture, baseFixture, Fixture} from '../features/v4/fixtures';
import {resetRegistry} from '../features/v4/labelRegistry';
import {Formatter} from '../effect/Formatter';
import {ProjectRoot} from '../effect/ProjectRoot';

// The snapshot specs only diff strings, so a payload or test that does not build passes
// them; this writes the fixtures into `src/`, where forge resolves them like any other
// proposal, and builds them for real.
const FIXTURES: Record<string, () => Fixture> = {
  allModules: allModulesFixture,
  useCases: useCasesFixture,
  base: baseFixture,
};

class FixtureExistsError extends Schema.TaggedError<FixtureExistsError>()('FixtureExistsError', {
  folder: Schema.String,
}) {
  override get message() {
    return `${this.folder} already exists, refusing to overwrite`;
  }
}

class ForgeBuildError extends Schema.TaggedError<ForgeBuildError>()('ForgeBuildError', {
  exitCode: Schema.Number,
}) {}

const emit = Effect.fn('emit')(function* (fixture: () => Fixture) {
  const fs = yield* FileSystem.FileSystem;
  const path = yield* Path.Path;
  resetRegistry();
  const {options, marketConfigs} = fixture();
  const folder = path.join(yield* ProjectRoot, 'src', generateFolderName(options));
  if (yield* fs.exists(folder)) return yield* new FixtureExistsError({folder});
  yield* Effect.addFinalizer(() => fs.remove(folder, {recursive: true}).pipe(Effect.ignore));
  yield* writeFiles(
    {...options, force: true},
    yield* generateProposalFiles(options, marketConfigs),
  );
  const sources = yield* fs.readDirectory(folder);
  return sources.filter((f) => f.endsWith('.sol')).map((f) => path.join(folder, f));
});

const program = Effect.gen(function* () {
  const sources: string[] = [];
  for (const [name, fixture] of Object.entries(FIXTURES)) {
    yield* Console.log(`generating ${name}`);
    sources.push(...(yield* emit(fixture)));
  }
  yield* Console.log(`building ${sources.length} files`);
  const spawner = yield* ChildProcessSpawner.ChildProcessSpawner;
  const exitCode = yield* spawner.exitCode(
    ChildProcess.make('forge', ['build', ...sources], {
      env: {FOUNDRY_PROFILE: 'test'},
      extendEnv: true,
      stdout: 'inherit',
      stderr: 'inherit',
    }),
  );
  if (exitCode !== 0) return yield* new ForgeBuildError({exitCode});
}).pipe(Effect.scoped);

program.pipe(
  Effect.provide(
    Layer.mergeAll(Formatter.layer, ProjectRoot.layer).pipe(Layer.provideMerge(NodeServices.layer)),
  ),
  NodeRuntime.runMain,
);
