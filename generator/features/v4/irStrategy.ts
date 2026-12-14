import {Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {getAddress} from 'viem';
import {MarketIdentifierV4} from '../../types';
import {addressPrompt} from '../../prompts/addressPrompt';
import {getV4Book} from './marketBook';
import {resolveKnownAddress} from './resolveKnownAddress';

const CUSTOM = '__custom__';

/// Prompts for an interest rate strategy and returns a Solidity codegen expression:
/// an `<Market>IRStrategies.<KEY>` accessor for a known strategy, an address-book
/// accessor for a reverse-resolved custom address, or a raw checksummed literal that
/// the listing build emits as a per-listing named constant.
export const promptIrStrategy = Effect.fn('promptIrStrategy')(function* (m: MarketIdentifierV4) {
  const strategies = Object.keys((getV4Book(m) as any).IR_STRATEGIES ?? {});
  const choice = yield* Prompt.Select({
    message: 'IR strategy',
    choices: [
      ...strategies.map((k) => ({title: k, value: k})),
      {title: 'Custom address…', value: CUSTOM},
    ],
  });
  if (choice !== CUSTOM) return `${m}IRStrategies.${choice}`;
  const address = yield* addressPrompt({message: 'IR strategy address', required: true});
  return resolveKnownAddress(m, address)?.expr ?? getAddress(address);
});
