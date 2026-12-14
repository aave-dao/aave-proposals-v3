import {Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {MarketIdentifierV4} from '../../types';
import {addressPrompt} from '../../prompts/addressPrompt';
import {treasurySpoke} from './marketBook';
import {resolveEntity} from './entityInput';

/// Prompts for an asset's fee receiver and returns a Solidity codegen expression.
/// Defaults to the market's deployed TreasurySpoke (`<Market>.TREASURY_SPOKE`), with
/// the option to override; a custom address is reverse-resolved against the address
/// book or emitted as a labeled constant.
export const promptFeeReceiver = Effect.fn('promptFeeReceiver')(function* (m: MarketIdentifierV4) {
  const treasury = treasurySpoke(m);
  if (treasury) {
    const useTreasury = yield* Prompt.Confirm({
      message: `Use TreasurySpoke (${treasury.address}) as fee receiver?`,
      initial: true,
    });
    if (useTreasury) return `${m}.TREASURY_SPOKE`;
  }
  const value = yield* addressPrompt({message: 'Fee receiver (Spoke address)', required: true});
  return (yield* resolveEntity(m, value, 'spoke')).expr;
});
