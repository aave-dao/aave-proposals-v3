import {Cause, Effect, FileSystem, Layer, Option, Path, Queue, Terminal} from 'effect';

export type Keystroke = string | {key: string};

const toInputs = (strokes: ReadonlyArray<Keystroke>): Terminal.UserInput[] =>
  strokes.flatMap((stroke) =>
    typeof stroke === 'string'
      ? [...stroke].map((char) => ({
          input: Option.some(char),
          key: {name: char, ctrl: false, meta: false, shift: false},
        }))
      : [{input: Option.none(), key: {name: stroke.key, ctrl: false, meta: false, shift: false}}],
  );

const stripAnsi = (text: string) => text.replace(/\x1b\[[0-9;?]*[A-Za-z]|\x07/g, '');

export const scriptedTerminal = (
  strokes: ReadonlyArray<Keystroke>,
  fileSystem: Partial<FileSystem.FileSystem> = {},
) => {
  const frames: string[] = [];
  const layer = Layer.mergeAll(
    Layer.succeed(
      Terminal.Terminal,
      Terminal.make({
        columns: Effect.succeed(120),
        rows: Effect.succeed(40),
        size: Effect.die('unused'),
        readLine: Effect.die('unused'),
        readInput: Effect.gen(function* () {
          const queue = yield* Queue.unbounded<Terminal.UserInput, Cause.Done>();
          yield* Queue.offerAll(queue, toInputs(strokes));
          yield* Queue.end(queue);
          return queue;
        }),
        display: (text) => Effect.sync(() => void frames.push(text)),
      }),
    ),
    FileSystem.layerNoop(fileSystem),
    Path.layer,
  );
  const screens = () =>
    frames
      .map((frame) =>
        stripAnsi(frame)
          .split('\n')
          .map((line) => line.trimEnd())
          .join('\n')
          .trim(),
      )
      .filter(Boolean);
  return {layer, screens, screen: () => screens().join('\n')};
};
