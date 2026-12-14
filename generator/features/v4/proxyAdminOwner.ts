import {Effect} from 'effect';
import {Prompt} from 'effect/cli';
import * as addressBook from '@aave-dao/aave-address-book';
import {MarketIdentifierV4} from '../../types';
import {getMarketChain} from '../../common';
import {addressPrompt} from '../../prompts/addressPrompt';
import {resolveEntity} from './entityInput';

/// Prompts for a TokenizationSpoke proxy admin owner and returns a Solidity codegen
/// expression. Defaults to the market chain's Executor LVL1 (with the option to
/// override); a custom address is reverse-resolved against the address book or
/// emitted as a labeled constant.
export const promptProxyAdminOwner = Effect.fn('promptProxyAdminOwner')(function* (
  m: MarketIdentifierV4,
) {
  const chain = getMarketChain(m);
  const executor = (addressBook as Record<string, {EXECUTOR_LVL_1?: string}>)[
    `GovernanceV3${chain}`
  ]?.EXECUTOR_LVL_1;
  if (executor) {
    const useExecutor = yield* Prompt.Confirm({
      message: `Use Executor LVL1 (${executor}) as TokenizationSpoke proxy admin owner?`,
      initial: true,
    });
    if (useExecutor) return `GovernanceV3${chain}.EXECUTOR_LVL_1`;
  }
  const value = yield* addressPrompt({
    message: 'TokenizationSpoke proxy admin owner',
    required: true,
  });
  return (yield* resolveEntity(m, value, 'account')).expr;
});
