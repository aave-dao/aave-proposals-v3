import {Context, Effect, Layer} from 'effect';
import prettier from 'prettier';
import {FormatError} from './errors';

export type SourceKind = 'sol' | 'md' | 'ts';

export class Formatter extends Context.Service<
  Formatter,
  {readonly format: (kind: SourceKind, source: string) => Effect.Effect<string, FormatError>}
>()('generator/Formatter') {
  static readonly layer = Layer.effect(
    Formatter,
    Effect.gen(function* () {
      const resolve = (kind: SourceKind) =>
        Effect.tryPromise({
          try: () => prettier.resolveConfig(`foo.${kind}`),
          catch: (cause) => new FormatError({filepath: `foo.${kind}`, cause}),
        });
      const configs = yield* Effect.all(
        {sol: resolve('sol'), md: resolve('md'), ts: resolve('ts')},
        {concurrency: 'unbounded'},
      );

      return {
        format: (kind, source) =>
          Effect.tryPromise({
            try: () => prettier.format(source, {...configs[kind], filepath: `foo.${kind}`}),
            catch: (cause) => new FormatError({filepath: `foo.${kind}`, cause}),
          }),
      };
    }),
  );
}
