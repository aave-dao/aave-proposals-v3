import fs from 'fs';
import {expect, describe, it} from 'vitest';
import {generateZkSyncScript} from './zksync.script.template';
import {Options} from '../types';

const OPTS: Options = {
  markets: ['AaveV3ZkSync'],
  title: 'test',
  shortName: 'Test',
  date: '20260521',
  author: 'test',
  discussion: 'test',
  snapshot: 'test',
};

describe('generateZkSyncScript', () => {
  it('deploys with the salt GovV3Helpers predicts the ZkSync payload address from', () => {
    const helpers = fs.readFileSync('lib/aave-helpers/src/GovV3Helpers.sol', 'utf8');
    const salt = helpers.match(/Create2UtilsZkSync\.computeCreate2Address\('(\w+)'/)?.[1];
    expect(salt).toBeDefined();
    expect(generateZkSyncScript(OPTS)).toContain(`{salt: '${salt}'}`);
  });
});
