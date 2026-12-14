import {describe, expect, it} from '@effect/vitest';
import {Effect} from 'effect';
import {scriptedTerminal} from './effect/testing';
import {
  numberPrompt,
  transformNumberToHumanReadable,
  translateJsNumberToSol,
} from './prompts/numberPrompt';
import {
  percentPrompt,
  transformNumberToPercent,
  translateJsPercentToSol,
} from './prompts/percentPrompt';

const enter = {key: 'enter'};

describe('prompts', () => {
  describe('numberInput', () => {
    it.effect('handles "yes"', () => {
      const terminal = scriptedTerminal(['yes112.3', enter]);
      return Effect.gen(function* () {
        expect(yield* numberPrompt({message: 'Enter number?'})).toEqual('1123');
        const screens = terminal.screens();
        expect(screens[0]).toEqual('? Enter number?');
        expect(screens).toContain('? Enter number? 1,123');
        expect(screens).toContain('? Enter number? 112\n> Only full numbers are allowed');
      }).pipe(Effect.provide(terminal.layer));
    });
  });

  describe('percentPrompt', () => {
    it.effect('handles "yes"', () => {
      const terminal = scriptedTerminal(['yes12.3', enter]);
      return Effect.gen(function* () {
        expect(yield* percentPrompt({message: 'Enter number?'})).toEqual('12.3');
        const screens = terminal.screens();
        expect(screens[0]).toEqual('? Enter number?');
        expect(screens).toContain('? Enter number? 12.3 %');
      }).pipe(Effect.provide(terminal.layer));
    });
  });
  /**
   * Transformers are here to format the input based on a users input
   * They do not change the users input value though, the effect is purely visual
   */
  describe('transforms', () => {
    it('transformNumberToHumanReadable: should return a human readable full number', () => {
      expect(transformNumberToHumanReadable('1000')).toBe('1,000');
      expect(transformNumberToHumanReadable('1000000')).toBe('1,000,000');
    });

    it('transformNumberToPercent: should return a human readable % number', () => {
      expect(transformNumberToPercent('100')).toBe('100 %');
      expect(transformNumberToPercent('3333.33')).toBe('3,333.33 %');
      expect(transformNumberToPercent('0.33')).toBe('0.33 %');
      expect(transformNumberToPercent('0.3')).toBe('0.3 %');
    });
  });

  /**
   * Translates, translate the js input value to solidity
   */
  describe('translate', () => {
    it('translateJsNumberToSol: should properly translate values', () => {
      expect(translateJsNumberToSol('0')).toBe('0');
      expect(translateJsNumberToSol('1000')).toBe('1_000');
      expect(translateJsNumberToSol('1000000')).toBe('1_000_000');
    });

    it('translateJsPercentToSol: should properly translate % values', () => {
      expect(translateJsPercentToSol('0')).toBe('0');
      expect(translateJsPercentToSol('100')).toBe('100_00');
      expect(translateJsPercentToSol('3333.33')).toBe('3_333_33');
      expect(translateJsPercentToSol('0.33')).toBe('33');
      expect(translateJsPercentToSol('0.3')).toBe('30');
    });
  });
});
