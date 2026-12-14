import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {ENGINE_FLAGS, MarketIdentifier} from './types';
import {getEModes} from './common';

// TRANSLATIONS
function translateEModeToEModeLib(value: string, market: MarketIdentifier) {
  if (value === ENGINE_FLAGS.KEEP_CURRENT) return `EngineFlags.KEEP_CURRENT`;
  return `${market}EModes.${value}`;
}

// PROMPTS
interface EModeSelectPrompt {
  message: string;
  market: MarketIdentifier;
}

export type PercentInputValues = typeof ENGINE_FLAGS.KEEP_CURRENT | string;

export type NumberInputValues = typeof ENGINE_FLAGS.KEEP_CURRENT | string;

const eModeChoices = (market: MarketIdentifier) =>
  getEModes(market as any).map(({value}) => ({title: value, value}));

export const eModeSelect = Effect.fn('eModeSelect')(function* ({
  message,
  market,
}: EModeSelectPrompt) {
  const choices = eModeChoices(market);
  if (choices.length === 0) {
    yield* Console.log('No e-mode category active on the current market');
    return '0';
  }
  const eMode = yield* Prompt.Select({message, choices});
  return translateEModeToEModeLib(eMode, market);
});

export const eModesSelect = Effect.fn('eModesSelect')(function* ({
  message,
  market,
}: EModeSelectPrompt) {
  const choices = eModeChoices(market);
  if (choices.length === 0) {
    yield* Console.log('No e-mode category active on the current market');
    return undefined;
  }
  const values = yield* Prompt.MultiSelect({message, choices, min: 1});
  return values.map((mode) => translateEModeToEModeLib(mode, market));
});
