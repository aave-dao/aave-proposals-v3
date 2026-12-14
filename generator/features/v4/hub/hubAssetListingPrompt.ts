import {Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {Hex} from 'viem';
import {MarketIdentifierV4} from '../../../types';
import {V4HubAssetListing} from '../../types';
import {numberPrompt} from '../../../prompts/numberPrompt';
import {percentPrompt} from '../../../prompts/percentPrompt';
import {validateWith} from '../../../prompts/validate';
import {literal} from '../sentinels';
import {promptFeeReceiver} from '../feeReceiver';
import {promptProxyAdminOwner} from '../proxyAdminOwner';
import {promptIrStrategy} from '../irStrategy';
import {hubDisplayName} from '../labelRegistry';
import {readErc20Symbol} from '../onchain';

const nonEmpty = validateWith((v) => v.trim().length > 0 || 'A value is required');

const percentOrZero = (message: string) =>
  percentPrompt({message}).pipe(Prompt.map((v) => v || '0'));

/// Shared prompt flow for listing an asset on a Hub. Collects fee receiver, IR
/// strategy and interest rate data (as human percentages), and an optional
/// TokenizationSpoke. Offers the non-borrowable collateral preset, which lets
/// `V4EngineDefaults` hold the drawn rate at 0 instead of collecting rates.
export const promptHubAssetListing = Effect.fn('promptHubAssetListing')(function* (
  m: MarketIdentifierV4,
  entity: {hubLib: string; hub: string; underlying: string; underlyingAddress: Hex},
) {
  const feeReceiver = yield* promptFeeReceiver(m);
  const irStrategy = yield* promptIrStrategy(m);

  const nonBorrowable = yield* Prompt.Confirm({
    message:
      'Non-borrowable collateral preset (V4EngineDefaults.nonBorrowableIRData(), liquidityFee 0)?',
    initial: false,
  });
  let liquidityFee = '0';
  let irData: V4HubAssetListing['irData'];
  if (!nonBorrowable) {
    liquidityFee = yield* percentOrZero('liquidityFee (%)');
    irData = {
      optimalUsageRatio: literal(yield* percentOrZero('optimalUsageRatio (%)')),
      baseDrawnRate: literal(yield* percentOrZero('baseDrawnRate (%)')),
      rateGrowthBeforeOptimal: literal(yield* percentOrZero('rateGrowthBeforeOptimal (%)')),
      rateGrowthAfterOptimal: literal(yield* percentOrZero('rateGrowthAfterOptimal (%)')),
    };
  }

  const withTokenization = yield* Prompt.Confirm({
    message: 'Deploy a TokenizationSpoke for this asset?',
    initial: false,
  });
  let tokenization: V4HubAssetListing['tokenization'];
  if (withTokenization) {
    const hubName = hubDisplayName(entity.hub);
    const symbol = yield* readErc20Symbol(m, entity.underlyingAddress);
    // the preset caps a non-borrowable asset's wrapper at 0, so there is nothing to collect
    const addCap = nonBorrowable
      ? '0'
      : yield* numberPrompt({message: 'TokenizationSpoke addCap (whole units)'}).pipe(
          Prompt.map((v) => v || '0'),
        );
    tokenization = {
      addCap,
      proxyAdminOwner: yield* promptProxyAdminOwner(m),
      // an empty name reverts the deployment in HubEngine._deployAndRegisterTokenizationSpoke
      name: yield* Prompt.String({
        message: 'TokenizationSpoke name',
        default: `Wrapped Aave ${hubName} ${symbol}`,
        validate: nonEmpty,
      }),
      symbol: yield* Prompt.String({
        message: 'TokenizationSpoke symbol',
        default: `wa${hubName.replace(/\s/g, '')}${symbol}`,
        validate: nonEmpty,
      }),
    };
  }

  return {
    hubLib: entity.hubLib,
    hub: entity.hub,
    underlying: entity.underlying,
    feeReceiver,
    liquidityFee,
    irStrategy,
    ...(nonBorrowable ? {irPreset: 'nonBorrowable' as const} : {irData}),
    tokenization,
  } satisfies V4HubAssetListing;
});
