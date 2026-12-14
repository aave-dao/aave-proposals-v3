import {Prompt} from 'effect/cli';
import {Hex, getAddress, isAddress} from 'viem';
import {GenericPrompt} from './types';
import {advancedInput} from './advancedInput';
import {flagAsRequired} from '../common';

export function addressPrompt(prompt: GenericPrompt<true>): Prompt.Prompt<Hex>;
export function addressPrompt(prompt: GenericPrompt): Prompt.Prompt<Hex | ''>;
export function addressPrompt({message, required}: GenericPrompt): Prompt.Prompt<Hex | ''> {
  return advancedInput({
    message: flagAsRequired(message, required),
    validate: (v) => (required ? isAddress(v) : isAddress(v) || v === ''),
    pattern: /^(0|0x|0x[A-Fa-f0-9]{0,40})?$/,
  }).pipe(Prompt.map((value) => (isAddress(value) ? value : '')));
}

export function translateJsAddressToSol(value?: string) {
  if (!value) return `EngineFlags.KEEP_CURRENT_ADDRESS`;
  return getAddress(value);
}
