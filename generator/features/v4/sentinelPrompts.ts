import {Prompt} from 'effect/cli';
import {Sentinel} from '../types';
import {numberPrompt} from '../../prompts/numberPrompt';
import {percentPrompt} from '../../prompts/percentPrompt';
import {decimalPrompt} from '../../prompts/decimalPrompt';
import {addressPrompt} from '../../prompts/addressPrompt';
import {keepCurrent, keepCurrentAddress, literal, enabled, disabled} from './sentinels';

/// Percent input -> literal (human percent, converted to BPS at build) or keepCurrent.
export const sentinelPercent = (message: string): Prompt.Prompt<Sentinel> =>
  percentPrompt({message: `${message} (empty = keep current)`}).pipe(
    Prompt.map((v) => (v ? literal(v) : keepCurrent())),
  );

/// Whole-number input -> literal or keepCurrent.
export const sentinelWhole = (message: string): Prompt.Prompt<Sentinel> =>
  numberPrompt({message: `${message} (empty = keep current)`}).pipe(
    Prompt.map((v) => (v ? literal(v) : keepCurrent())),
  );

/// Decimal (health-factor) input -> literal (converted to WAD at build) or keepCurrent.
export const sentinelWad = (message: string): Prompt.Prompt<Sentinel> =>
  decimalPrompt({message: `${message} (empty = keep current)`}).pipe(
    Prompt.map((v) => (v ? literal(v) : keepCurrent())),
  );

export const sentinelBool = (message: string): Prompt.Prompt<Sentinel> =>
  Prompt.Select({
    message,
    choices: [
      {title: 'keep current', value: keepCurrent, selected: true},
      {title: 'enable', value: enabled},
      {title: 'disable', value: disabled},
    ],
  }).pipe(Prompt.map((make) => make()));

export const sentinelAddress = (message: string): Prompt.Prompt<Sentinel> =>
  addressPrompt({message: `${message} (empty = keep current)`}).pipe(
    Prompt.map((v) => (v ? literal(v) : keepCurrentAddress())),
  );
