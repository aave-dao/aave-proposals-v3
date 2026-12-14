import {Data, Effect, Option, Terminal} from 'effect';
import {Prompt} from 'effect/cli';

export interface InputConfig {
  message: string;
  default?: string;
  transformer?: (value: string, {isFinal}: {isFinal: boolean}) => string;
  validate?: (value: string) => boolean | string;
  pattern?: RegExp;
  patternError?: string;
}

interface InputState {
  readonly value: string;
  readonly defaultValue: string | undefined;
  readonly error: string | undefined;
}

const Action = Data.taggedEnum<Prompt.ActionDefinition>();
type InputAction = Prompt.Action<InputState, string>;

const ESC = '\x1b[';
const style = (code: string, text: string) => `${ESC}${code}m${text}${ESC}0m`;
const stripAnsi = (text: string) => text.replace(/\x1b\[[0-9;]*[A-Za-z]/g, '');

const frame = (config: InputConfig, state: InputState, isFinal: boolean) => {
  const value = config.transformer?.(state.value, {isFinal}) ?? state.value;
  const defaultStr =
    state.defaultValue && !isFinal && !state.value ? style('2', ` (${state.defaultValue})`) : '';
  const line = `${style('32', '?')} ${style('1', config.message)}${defaultStr} ${
    isFinal ? style('36', value) : value
  }`;
  return state.error && !isFinal ? `${line}\n${style('31', `> ${state.error}`)}` : line;
};

const rowsOf = (text: string, columns: number) =>
  stripAnsi(text)
    .split('\n')
    .reduce((rows, line) => rows + Math.max(1, Math.ceil(line.length / columns)), 0);

const next = (state: InputState): InputAction => Action.NextFrame({state});

const onKey = (config: InputConfig, input: Terminal.UserInput, state: InputState) => {
  const {validate = () => true, pattern, patternError} = config;
  switch (input.key.name) {
    case 'enter':
    case 'return': {
      const answer = state.value || state.defaultValue || '';
      const valid = validate(answer);
      return valid === true
        ? Action.Submit({value: answer})
        : next({...state, error: valid || 'You must provide a valid value'});
    }
    case 'backspace':
      return state.value
        ? next({...state, value: state.value.slice(0, -1), error: undefined})
        : next({...state, defaultValue: undefined});
    case 'tab':
      return state.value
        ? Action.Beep()
        : next({...state, value: state.defaultValue ?? '', defaultValue: undefined});
  }
  const typed = Option.getOrElse(input.input, () => '');
  if (input.key.ctrl || input.key.meta || typed === '') return Action.Beep();
  const value = state.value + typed;
  return !pattern || pattern.test(value)
    ? next({...state, value, error: undefined})
    : next({...state, error: patternError});
};

export const advancedInput = (config: InputConfig): Prompt.Prompt<string> =>
  Prompt.Custom<InputState, string>(
    {value: '', defaultValue: config.default, error: undefined},
    {
      render: (state, action) =>
        Effect.succeed(
          Action.$match(action, {
            Beep: () => '\x07',
            NextFrame: ({state}) => frame(config, state, false),
            Submit: ({value}) => `${frame(config, {...state, value}, true)}\n`,
          }),
        ),
      process: (input, state) => Effect.succeed(onKey(config, input, state)),
      clear: (state) =>
        Effect.gen(function* () {
          const columns = yield* (yield* Terminal.Terminal).columns;
          const rows = rowsOf(frame(config, state, false), columns);
          return `${ESC}2K${ESC}G` + `${ESC}1A${ESC}2K`.repeat(rows - 1);
        }),
    },
  );
