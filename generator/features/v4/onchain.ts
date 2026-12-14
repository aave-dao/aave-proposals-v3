import {Effect} from 'effect';
import {Hex} from 'viem';
import {IERC20Metadata_ABI} from '@aave-effect/evm';
import {IHubV4_ABI, ISpokeV4_ABI} from '@aave-dao/aave-address-book/abis';
import {MarketIdentifierV4} from '../../types';
import {readChain} from '../../effect/chain';

export const PAUSED_MASK = 0x01;
export const FROZEN_MASK = 0x02;
export const BORROWABLE_MASK = 0x04;
export const RECEIVE_SHARES_ENABLED_MASK = 0x08;

export type HubAssetSnapshot = {
  assetId: number;
  underlying: Hex;
  decimals: number;
  liquidityFee: number;
  irStrategy: Hex;
  reinvestmentController: Hex;
  feeReceiver: Hex;
};

export type SpokeReserveSnapshot = {
  reserveId: number;
  underlying: Hex;
  hub: Hex;
  assetId: number;
  decimals: number;
  collateralRisk: number;
  paused: boolean;
  frozen: boolean;
  borrowable: boolean;
  receiveSharesEnabled: boolean;
  dynamicConfigKey: number;
};

// Bounded fan-out for per-index reads: fast, without tripping RPC rate limits.
const READ_CONCURRENCY = 8;

const at = (blockNumber?: number) => (blockNumber !== undefined ? BigInt(blockNumber) : undefined);

const indices = (count: bigint | number) => Array.from({length: Number(count)}, (_, i) => i);

export const readHubAssets = Effect.fn('readHubAssets')(function* (
  market: MarketIdentifierV4,
  hub: Hex,
  blockNumber?: number,
) {
  const count = yield* readChain(market, 'Hub.getAssetCount', (client) =>
    client.readContract({
      address: hub,
      abi: IHubV4_ABI,
      functionName: 'getAssetCount',
      blockNumber: at(blockNumber),
    }),
  );
  return yield* Effect.forEach(
    indices(count),
    (assetId) =>
      readChain(market, 'Hub.getAsset', (client) =>
        client.readContract({
          address: hub,
          abi: IHubV4_ABI,
          functionName: 'getAsset',
          args: [BigInt(assetId)],
          blockNumber: at(blockNumber),
        }),
      ).pipe(
        Effect.map(
          (asset): HubAssetSnapshot => ({
            assetId,
            underlying: asset.underlying,
            decimals: Number(asset.decimals),
            liquidityFee: Number(asset.liquidityFee),
            irStrategy: asset.irStrategy,
            reinvestmentController: asset.reinvestmentController,
            feeReceiver: asset.feeReceiver,
          }),
        ),
      ),
    {concurrency: READ_CONCURRENCY},
  );
});

export const readHubSpokeAddresses = Effect.fn('readHubSpokeAddresses')(function* (
  market: MarketIdentifierV4,
  hub: Hex,
  assetId: number,
  blockNumber?: number,
) {
  const count = yield* readChain(market, 'Hub.getSpokeCount', (client) =>
    client.readContract({
      address: hub,
      abi: IHubV4_ABI,
      functionName: 'getSpokeCount',
      args: [BigInt(assetId)],
      blockNumber: at(blockNumber),
    }),
  );
  return yield* Effect.forEach(
    indices(count),
    (i) =>
      readChain(market, 'Hub.getSpokeAddress', (client) =>
        client.readContract({
          address: hub,
          abi: IHubV4_ABI,
          functionName: 'getSpokeAddress',
          args: [BigInt(assetId), BigInt(i)],
          blockNumber: at(blockNumber),
        }),
      ),
    {concurrency: READ_CONCURRENCY},
  );
});

export const readSpokeReserves = Effect.fn('readSpokeReserves')(function* (
  market: MarketIdentifierV4,
  spoke: Hex,
  blockNumber?: number,
) {
  const count = yield* readChain(market, 'Spoke.getReserveCount', (client) =>
    client.readContract({
      address: spoke,
      abi: ISpokeV4_ABI,
      functionName: 'getReserveCount',
      blockNumber: at(blockNumber),
    }),
  );
  return yield* Effect.forEach(
    indices(count),
    (reserveId) =>
      readChain(market, 'Spoke.getReserve', (client) =>
        client.readContract({
          address: spoke,
          abi: ISpokeV4_ABI,
          functionName: 'getReserve',
          args: [BigInt(reserveId)],
          blockNumber: at(blockNumber),
        }),
      ).pipe(
        Effect.map((r): SpokeReserveSnapshot => {
          const flags = Number(r.flags);
          return {
            reserveId,
            underlying: r.underlying,
            hub: r.hub,
            assetId: Number(r.assetId),
            decimals: Number(r.decimals),
            collateralRisk: Number(r.collateralRisk),
            paused: (flags & PAUSED_MASK) !== 0,
            frozen: (flags & FROZEN_MASK) !== 0,
            borrowable: (flags & BORROWABLE_MASK) !== 0,
            receiveSharesEnabled: (flags & RECEIVE_SHARES_ENABLED_MASK) !== 0,
            dynamicConfigKey: Number(r.dynamicConfigKey),
          };
        }),
      ),
    {concurrency: READ_CONCURRENCY},
  );
});

export const readErc20Symbol = (market: MarketIdentifierV4, address: Hex) =>
  readChain(market, 'ERC20.symbol', (client) =>
    client.readContract({address, abi: IERC20Metadata_ABI, functionName: 'symbol'}),
  );

export function isAssetListedOnHub(
  snapshots: HubAssetSnapshot[],
  underlying: Hex,
): HubAssetSnapshot | undefined {
  const lower = underlying.toLowerCase();
  return snapshots.find((s) => s.underlying.toLowerCase() === lower);
}

export function isReserveListedOnSpoke(
  snapshots: SpokeReserveSnapshot[],
  underlying: Hex,
): SpokeReserveSnapshot | undefined {
  const lower = underlying.toLowerCase();
  return snapshots.find((s) => s.underlying.toLowerCase() === lower);
}
