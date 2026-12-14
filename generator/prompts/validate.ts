import {Effect} from 'effect';

export const validateWith =
  (check: (value: string) => true | string) =>
  (value: string): Effect.Effect<string, string> => {
    const result = check(value);
    return result === true ? Effect.succeed(value) : Effect.fail(result);
  };
