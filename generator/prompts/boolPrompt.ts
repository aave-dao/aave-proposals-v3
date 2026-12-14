import {Prompt} from 'effect/cli';
import {ENGINE_FLAGS} from '../types';
import {GenericPrompt} from './types';

export type BooleanSelectValues =
  | typeof ENGINE_FLAGS.KEEP_CURRENT
  | typeof ENGINE_FLAGS.ENABLED
  | typeof ENGINE_FLAGS.DISABLED;

type BoolAnswer<T extends boolean> = T extends true
  ? Exclude<BooleanSelectValues, 'KEEP_CURRENT'>
  : BooleanSelectValues;

export const boolPrompt = <T extends boolean = false>({
  message,
  required,
  defaultValue,
}: GenericPrompt<T> & {defaultValue?: BoolAnswer<T>}): Prompt.Prompt<BoolAnswer<T>> => {
  const values: BooleanSelectValues[] = [
    ...(required ? [] : [ENGINE_FLAGS.KEEP_CURRENT]),
    ENGINE_FLAGS.ENABLED,
    ENGINE_FLAGS.DISABLED,
  ];
  return Prompt.Select({
    message,
    choices: values.map((value) => ({
      title: value,
      value: value as BoolAnswer<T>,
      selected: value === defaultValue,
    })),
  });
};

export function translateJsBoolToSol(value: string) {
  switch (value) {
    case ENGINE_FLAGS.ENABLED:
      return `EngineFlags.ENABLED`;
    case ENGINE_FLAGS.DISABLED:
      return `EngineFlags.DISABLED`;
    case ENGINE_FLAGS.KEEP_CURRENT:
      return `EngineFlags.KEEP_CURRENT`;
    default:
      throw new Error('unknown boolean select value');
  }
}
