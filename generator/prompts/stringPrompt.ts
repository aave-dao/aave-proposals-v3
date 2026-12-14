import {flagAsRequired} from '../common';
import {advancedInput} from './advancedInput';
import {GenericPrompt} from './types';

export const stringPrompt = ({message, defaultValue, required}: GenericPrompt) =>
  advancedInput({
    message: flagAsRequired(message, required),
    default: defaultValue,
    validate: (v) => (required ? v.trim().length != 0 : true),
  });

export function stringOrKeepCurrent(value: string) {
  if (!value) return `EngineFlags.KEEP_CURRENT_STRING`;
  return `"${value}"`;
}
