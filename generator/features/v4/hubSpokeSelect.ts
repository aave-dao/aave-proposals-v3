import {Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {Hex, getAddress} from 'viem';
import {MarketIdentifierV4} from '../../types';
import {addressPrompt} from '../../prompts/addressPrompt';
import {
  getV4Book,
  hubKeys,
  spokeKeys,
  rawSpokeKeys,
  hubLibAccessor,
  spokeLibAccessor,
} from './marketBook';
import {resolveEntity} from './entityInput';

const CUSTOM = '__custom__';

export type SelectedHub = {
  /// Display label / identifier: a book key, or the assigned label for a custom hub.
  key: string;
  /// Underlying address, used for on-chain reads.
  address: Hex;
  /// Solidity expression for codegen: a `<Market>Hubs.<KEY>` accessor for book
  /// hubs, or a named-constant identifier for a custom hub.
  expr: string;
  /// True for a custom hub not present in the address book (a fresh deploy).
  isNew: boolean;
};

export type SelectedSpoke = {
  key: string;
  address: Hex;
  expr: string;
  isNew: boolean;
};

const customHub = Effect.fn('customHub')(function* (m: MarketIdentifierV4) {
  const address = yield* addressPrompt({message: 'Hub address', required: true});
  const {expr, label, isKnown} = yield* resolveEntity(m, address, 'hub');
  return {key: label, address: getAddress(address), expr, isNew: !isKnown} satisfies SelectedHub;
});

const customSpoke = Effect.fn('customSpoke')(function* (m: MarketIdentifierV4) {
  const address = yield* addressPrompt({message: 'Spoke address', required: true});
  const {expr, label, isKnown} = yield* resolveEntity(m, address, 'spoke');
  return {key: label, address: getAddress(address), expr, isNew: !isKnown} satisfies SelectedSpoke;
});

function bookSpokes(m: MarketIdentifierV4, raw: boolean): SelectedSpoke[] {
  const book = getV4Book(m);
  if (raw) {
    return rawSpokeKeys(m).map((s) => ({
      key: s.key,
      address: (book.SPOKES[s.key] ?? book.TOKENIZATION_SPOKES?.[s.key] ?? '') as Hex,
      expr: s.accessor,
      isNew: false,
    }));
  }
  return spokeKeys(m).map((k) => ({
    key: k,
    address: book.SPOKES[k] as Hex,
    expr: spokeLibAccessor(m, k),
    isNew: false,
  }));
}

/// Prompt for a single hub, allowing either a known address-book hub or a custom
/// hub address not present in the book.
export const selectHub = Effect.fn('selectHub')(function* (m: MarketIdentifierV4) {
  const book = getV4Book(m);
  const choice = yield* Prompt.Select({
    message: 'Select hub',
    choices: [
      ...hubKeys(m).map((k) => ({title: k, value: k})),
      {title: 'Custom address…', value: CUSTOM},
    ],
  });
  if (choice === CUSTOM) return yield* customHub(m);
  return {
    key: choice,
    address: book.HUBS[choice] as Hex,
    expr: hubLibAccessor(m, choice),
    isNew: false,
  } satisfies SelectedHub;
});

/// Prompt for a single spoke, allowing either a known address-book spoke or a
/// custom spoke address not present in the book. Pass `raw` to iterate the full
/// `ALL_SPOKES_RAW` set (incl. tokenization/treasury spokes).
export const selectSpoke = Effect.fn('selectSpoke')(function* (
  m: MarketIdentifierV4,
  opts: {raw?: boolean} = {},
) {
  const spokes = bookSpokes(m, opts.raw ?? false);
  const choice = yield* Prompt.Select({
    message: 'Select spoke',
    choices: [
      ...spokes.map((s) => ({title: s.key, value: s.key})),
      {title: 'Custom address…', value: CUSTOM},
    ],
  });
  if (choice === CUSTOM) return yield* customSpoke(m);
  return spokes.find((s) => s.key === choice)!;
});

/// Prompt for multiple spokes via a checkbox, then optionally append custom spoke
/// addresses not present in the book. `only` restricts the book choices to the
/// given keys (used for on-chain-filtered candidate lists).
export const selectSpokes = Effect.fn('selectSpokes')(function* (
  m: MarketIdentifierV4,
  opts: {message?: string; raw?: boolean; only?: string[]} = {},
) {
  const allow = opts.only ? new Set(opts.only) : undefined;
  const spokes = bookSpokes(m, opts.raw ?? false).filter((s) => !allow || allow.has(s.key));
  const chosen = yield* Prompt.MultiSelect({
    message: opts.message ?? 'Select spokes',
    choices: spokes.map((s) => ({title: s.key, value: s})),
  });
  const result: SelectedSpoke[] = [...chosen];
  let more = yield* Prompt.Confirm({message: 'Add a custom spoke address?', initial: false});
  while (more) {
    result.push(yield* customSpoke(m));
    more = yield* Prompt.Confirm({message: 'Add another custom spoke address?', initial: false});
  }
  return result;
});
