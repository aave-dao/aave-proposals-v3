import {describe, expect, it} from '@effect/vitest';
import {Effect} from 'effect';
import {scriptedTerminal} from '../effect/testing';
import {addressPrompt, translateJsAddressToSol} from './addressPrompt';

const enter = {key: 'enter'};

describe('addresses', () => {
  describe('addressPrompt', () => {
    it.effect('handles "required"', () => {
      const terminal = scriptedTerminal([
        enter,
        'XX0xXXae7ab96520de3a18e5e111b5eaab095312d7fe84',
        enter,
      ]);
      return Effect.gen(function* () {
        expect(yield* addressPrompt({message: 'Enter address?', required: true})).toEqual(
          '0xae7ab96520de3a18e5e111b5eaab095312d7fe84',
        );
        const screens = terminal.screens();
        expect(screens[0]).toEqual('? Enter address?*');
        expect(screens).toContain('? Enter address?*\n> You must provide a valid value');
        expect(screens).toContain('? Enter address?* 0xae7ab96520de3a18e5e111b5eaab095312d7fe84');
      }).pipe(Effect.provide(terminal.layer));
    });

    it.effect('handles "optional"', () => {
      const terminal = scriptedTerminal([enter]);
      return Effect.gen(function* () {
        expect(yield* addressPrompt({message: 'Enter address?'})).toEqual('');
        expect(terminal.screens()[0]).toEqual('? Enter address?');
      }).pipe(Effect.provide(terminal.layer));
    });
  });

  /**
   * Translates, translate the js input value to solidity
   */
  describe('translate', () => {
    it('translateJsAddressToSol: should properly translate values to addresses', () => {
      expect(translateJsAddressToSol('')).toBe('EngineFlags.KEEP_CURRENT_ADDRESS');
      expect(translateJsAddressToSol('0xae7ab96520de3a18e5e111b5eaab095312d7fe84')).toBe(
        '0xae7ab96520DE3A18E5e111B5EaAb095312D7fE84',
      );
    });
  });
});
