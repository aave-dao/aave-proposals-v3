// sum.test.js
import {expect, describe, it} from 'vitest';
import {MOCK_OPTIONS, rateUpdateV2} from './mocks/configs';
import {generateFiles} from '../generator';
import {FEATURE, MarketConfigs, MarketIdentifier} from '../types';
import {rateUpdatesV2, rateUpdatesV3} from './rateUpdates';
import {RateStrategyUpdate} from './types';
import {compileGeneratedFiles} from '../utils/compileGeneratedFiles';

describe('feature: rateUpdatesV2', () => {
  it('should return reasonable code', () => {
    const output = rateUpdatesV2.build({
      options: MOCK_OPTIONS,
      market: 'AaveV2EthereumAMM',
      cfg: rateUpdateV2,
      cache: {blockNumber: 42},
      configs: {},
    });
    expect(output).toMatchSnapshot();
  });

  it('should properly generate files', async () => {
    const marketConfigs: MarketConfigs = {
      ['AaveV2EthereumAMM']: {
        artifacts: [
          rateUpdatesV2.build({
            options: {...MOCK_OPTIONS, markets: ['AaveV2EthereumAMM']},
            market: 'AaveV2EthereumAMM',
            cfg: rateUpdateV2,
            cache: {blockNumber: 42},
            configs: {[FEATURE.RATE_UPDATE_V2]: rateUpdateV2},
          }),
        ],
        configs: {[FEATURE.RATE_UPDATE_V2]: rateUpdateV2},
        cache: {blockNumber: 42},
      },
    };
    const files = await generateFiles(
      {...MOCK_OPTIONS, markets: ['AaveV2EthereumAMM']},
      marketConfigs,
    );
    expect(files).toMatchSnapshot();
  });

  it('generates compilable Solidity', async () => {
    const options = {...MOCK_OPTIONS, markets: ['AaveV2EthereumAMM' as const]};
    const configs = {[FEATURE.RATE_UPDATE_V2]: rateUpdateV2};
    const marketConfigs: MarketConfigs = {
      AaveV2EthereumAMM: {
        artifacts: [
          rateUpdatesV2.build({
            options,
            market: 'AaveV2EthereumAMM',
            cfg: rateUpdateV2,
            cache: {blockNumber: 42},
            configs,
          }),
        ],
        configs,
        cache: {blockNumber: 42},
      },
    };

    compileGeneratedFiles(await generateFiles(options, marketConfigs));
  }, 60_000);
});

const rateUpdateV3: RateStrategyUpdate[] = [
  {
    asset: 'WETH',
    params: {
      optimalUtilizationRate: '',
      baseVariableBorrowRate: '6',
      variableRateSlope1: '',
      variableRateSlope2: '',
    },
  },
  {
    asset: 'DAI',
    params: {
      optimalUtilizationRate: '45',
      baseVariableBorrowRate: '0',
      variableRateSlope1: '2.5',
      variableRateSlope2: '62.5',
    },
  },
];

const rateUpdateV3ZkSync: RateStrategyUpdate[] = rateUpdateV3.map((update) =>
  update.asset === 'DAI' ? {...update, asset: 'USDC'} : update,
);

function v3MarketConfigs(
  market: MarketIdentifier,
  cfg: RateStrategyUpdate[] = rateUpdateV3,
): MarketConfigs {
  const options = {...MOCK_OPTIONS, markets: [market]};
  const configs = {[FEATURE.RATE_UPDATE_V3]: cfg};
  return {
    [market]: {
      artifacts: [
        rateUpdatesV3.build({
          options,
          market,
          cfg,
          cache: {blockNumber: 42},
          configs,
        }),
      ],
      configs,
      cache: {blockNumber: 42},
    },
  };
}

describe('feature: rateUpdatesV3', () => {
  it('asserts every set rate and keeps every KEEP_CURRENT rate at its value before execution', async () => {
    const files = await generateFiles(MOCK_OPTIONS, v3MarketConfigs('AaveV3Ethereum'));
    const test = files.payloads[0].test;
    expect(test).toContain('is ProtocolV3TestBase, RateChecks');
    expect(test).toContain("import {RateChecks} from './RateChecks.sol';");
    const flat = test.replace(/\s+/g, '');
    const dp = 'AaveV3Ethereum.AAVE_PROTOCOL_DATA_PROVIDER';
    expect(flat).toContain(`before[0]=_rates(${dp},AaveV3EthereumAssets.WETH_UNDERLYING);`);
    expect(flat).toContain(`before[1]=_rates(${dp},AaveV3EthereumAssets.DAI_UNDERLYING);`);
    expect(flat).toContain('executePayload(vm,address(proposal),AaveV3Ethereum.POOL);');
    expect(flat).toContain(
      "'WETH',before[0],[uint256(EngineFlags.KEEP_CURRENT),6_00,EngineFlags.KEEP_CURRENT,EngineFlags.KEEP_CURRENT]",
    );
    expect(flat).toContain("'DAI',before[1],[uint256(45_00),0,2_50,62_50]");
    expect(files.rateChecks).toContain('abstract contract RateChecks is Test');
    expect(files.rateChecks?.replace(/\s+/g, '')).toContain(
      'uint256want=expected[i]==EngineFlags.KEEP_CURRENT?before[i]:expected[i];',
    );
    expect(files).toMatchSnapshot();
  });

  it('imports the shared RateChecks from src/ in the ZkSync test', async () => {
    const options = {...MOCK_OPTIONS, markets: ['AaveV3ZkSync' as const]};
    const files = await generateFiles(options, v3MarketConfigs('AaveV3ZkSync', rateUpdateV3ZkSync));
    expect(files.payloads[0].test).toContain(
      "import {RateChecks} from '../../../src/20231023_AaveV3ZkSync_Test/RateChecks.sol';",
    );
    expect(files.payloads[0].test).toContain('AaveV3ZkSyncAssets.USDC_UNDERLYING');
    expect(files.rateChecks).toBeDefined();
  });

  it('emits no rate test and no RateChecks when no asset is selected', async () => {
    const files = await generateFiles(MOCK_OPTIONS, v3MarketConfigs('AaveV3Ethereum', []));
    expect(files.payloads[0].test).not.toContain('test_interestRates');
    expect(files.payloads[0].test).not.toContain('RateChecks');
    expect(files.rateChecks).toBeUndefined();
  });

  it('emits no RateChecks for a proposal without a V3 rate update', async () => {
    const options = {...MOCK_OPTIONS, markets: ['AaveV2EthereumAMM' as const]};
    const configs = {[FEATURE.RATE_UPDATE_V2]: rateUpdateV2};
    const files = await generateFiles(options, {
      AaveV2EthereumAMM: {
        artifacts: [
          rateUpdatesV2.build({
            options,
            market: 'AaveV2EthereumAMM',
            cfg: rateUpdateV2,
            cache: {blockNumber: 42},
            configs,
          }),
        ],
        configs,
        cache: {blockNumber: 42},
      },
    });
    expect(files.rateChecks).toBeUndefined();
    expect(files.payloads[0].test).not.toContain('RateChecks');
  });

  it('generates compilable Solidity', async () => {
    compileGeneratedFiles(await generateFiles(MOCK_OPTIONS, v3MarketConfigs('AaveV3Ethereum')));
  }, 60_000);
});
