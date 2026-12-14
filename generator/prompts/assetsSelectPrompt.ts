import {Prompt} from 'effect/cli';
import {GenericMarketPrompt} from './types';
import {getAssets} from '../common';
import {FEATURE, MarketConfig, MarketIdentifier} from '../types';

interface AssetsSelectPrompt extends GenericMarketPrompt {
  additionalAssets?: string[];
}

export const assetsSelectPrompt = ({
  market,
  message,
  additionalAssets = [],
}: AssetsSelectPrompt): Prompt.Prompt<Array<string>> =>
  Prompt.MultiSelect({
    message,
    choices: [
      ...getAssets(market).map((asset) => ({title: asset, value: asset})),
      ...additionalAssets.map((asset) => ({title: `${asset} (new listing)`, value: asset})),
    ],
  });

export function translateAssetToAssetLibUnderlying(
  value: string,
  market: MarketIdentifier,
  newListings: ReadonlySet<string> = new Set(),
) {
  if (newListings.has(value)) return value;
  return `${market}Assets.${value}_UNDERLYING`;
}

export function getNewListingSymbols(configs: MarketConfig['configs']): string[] {
  const symbols: string[] = [];
  const standard = configs[FEATURE.ASSET_LISTING];
  if (standard) symbols.push(...standard.map((l) => l.assetSymbol));
  const custom = configs[FEATURE.ASSET_LISTING_CUSTOM];
  if (custom) symbols.push(...custom.map((l) => l.base.assetSymbol));
  return symbols;
}
