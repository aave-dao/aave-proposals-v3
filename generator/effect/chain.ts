import {Effect} from 'effect';
import {type ChainClient, Rpc, rpcCall} from '@aave-effect/chains';
import {CHAIN_TO_CHAIN_ID, getMarketChain} from '../common';
import type {MarketCache, MarketIdentifier} from '../types';

export const chainIdOf = (market: MarketIdentifier) => CHAIN_TO_CHAIN_ID[getMarketChain(market)];

export const readChain = <A>(
  market: MarketIdentifier,
  label: string,
  read: (client: ChainClient) => Promise<A>,
) =>
  Effect.gen(function* () {
    const client = yield* (yield* Rpc).client(chainIdOf(market));
    return yield* rpcCall(`${label} on ${market}`, () => read(client));
  });

export const fetchMarketCache = Effect.fn('fetchMarketCache')(function* (market: MarketIdentifier) {
  const blockNumber = yield* readChain(market, 'getBlockNumber', (client) =>
    client.getBlockNumber(),
  );
  return {blockNumber: Number(blockNumber)} satisfies MarketCache;
});
