import {CodeArtifact, FEATURE, FeatureModule, MarketIdentifier} from '../types';
import {fetchBorrowUpdate} from './borrowsUpdates';
import {fetchRateStrategyParamsV3} from './rateUpdates';
import {fetchCollateralUpdate} from './collateralsUpdates';
import {fetchCapsUpdate} from './capsUpdates';
import {Listing, ListingWithCustomImpl, TokenImplementations} from './types';
import {Console, Effect} from 'effect';
import {Prompt} from 'effect/cli';
import {IERC20Metadata_ABI} from '@aave-effect/evm';
import {
  CHAIN_TO_CHAIN_ID,
  getMarketChain,
  getExplorerLink,
  toSolidityIdentifier,
  toSolidityString,
} from '../common';
import {isAddress} from 'viem';
import {testExecuteProposal} from '../utils/constants';
import {addressPrompt, translateJsAddressToSol} from '../prompts/addressPrompt';
import {stringPrompt} from '../prompts/stringPrompt';
import {translateJsBoolToSol} from '../prompts/boolPrompt';
import {transformNumberToPercent, translateJsPercentToSol} from '../prompts/percentPrompt';
import {transformNumberToHumanReadable, translateJsNumberToSol} from '../prompts/numberPrompt';
import {readChain} from '../effect/chain';

const fetchListing = Effect.fn('fetchListing')(function* (market: MarketIdentifier) {
  const asset = yield* addressPrompt({
    message: 'Enter the address of the asset you want to list',
    required: true,
  });

  const read = <const F extends 'symbol' | 'decimals'>(functionName: F) =>
    readChain(market, `ERC20.${functionName}`, (client) =>
      client.readContract({address: asset, abi: IERC20Metadata_ABI, functionName}),
    );
  const symbol = yield* read('symbol').pipe(
    Effect.map((symbol): string | undefined => symbol),
    Effect.catch((e) =>
      Console.log('could not fetch the symbol - this is likely an error').pipe(
        Effect.andThen(Console.log(e)),
        Effect.as(undefined),
      ),
    ),
  );
  const decimals = yield* read('decimals');
  const onchainSymbol =
    symbol ?? (yield* stringPrompt({message: 'Enter the onchain symbol', required: true}));
  const assetSymbol = toSolidityIdentifier(
    yield* stringPrompt({
      message: 'Enter the asset symbol',
      required: true,
      defaultValue: toSolidityIdentifier(onchainSymbol),
    }),
  );

  return {
    assetSymbol,
    onchainSymbol,
    decimals,
    priceFeed: yield* addressPrompt({message: 'PriceFeed address', required: true}),
    ...(yield* fetchCollateralUpdate(market, true)),
    ...(yield* fetchBorrowUpdate(true)),
    ...(yield* fetchCapsUpdate(true)),
    rateStrategyParams: yield* fetchRateStrategyParamsV3(true),
    asset,
  };
});

const fetchCustomImpl = Effect.fn('fetchCustomImpl')(function* () {
  return {
    aToken: yield* addressPrompt({message: 'aToken implementation', required: true}),
    vToken: yield* addressPrompt({message: 'vToken implementation', required: true}),
  } satisfies TokenImplementations;
});

// Relax address fields because rendered Solidity may use variable names instead of literal addresses.
type RenderableListing = Omit<Listing, 'asset' | 'priceFeed'> & {
  asset: string;
  priceFeed: string;
};

function renderListingSol(cfg: RenderableListing) {
  return `asset: ${cfg.asset},
  assetSymbol: ${toSolidityString(cfg.assetSymbol)},
  priceFeed: ${cfg.priceFeed},
  enabledToBorrow: ${translateJsBoolToSol(cfg.enabledToBorrow)},
  flashloanable: ${translateJsBoolToSol(cfg.flashloanable)},
  ltv: ${translateJsPercentToSol(cfg.ltv)},
  liqThreshold: ${translateJsPercentToSol(cfg.liqThreshold)},
  liqBonus: ${translateJsPercentToSol(cfg.liqBonus)},
  reserveFactor: ${translateJsPercentToSol(cfg.reserveFactor)},
  supplyCap: ${translateJsNumberToSol(cfg.supplyCap)},
  borrowCap: ${translateJsNumberToSol(cfg.borrowCap)},
  liqProtocolFee: ${translateJsPercentToSol(cfg.liqProtocolFee)},
  rateStrategyParams: IAaveV3ConfigEngine.InterestRateInputData({
     optimalUsageRatio: ${translateJsPercentToSol(cfg.rateStrategyParams.optimalUtilizationRate)},
     baseVariableBorrowRate: ${translateJsPercentToSol(
       cfg.rateStrategyParams.baseVariableBorrowRate,
     )},
     variableRateSlope1: ${translateJsPercentToSol(cfg.rateStrategyParams.variableRateSlope1)},
     variableRateSlope2: ${translateJsPercentToSol(cfg.rateStrategyParams.variableRateSlope2)}
  })`;
}

function generateAssetListingSol(cfg: Listing) {
  return renderListingSol({
    ...cfg,
    asset: cfg.assetSymbol,
    priceFeed: `${cfg.assetSymbol}_PRICE_FEED`,
  });
}

function listingOverrides(cfgs: Listing[], fnName: string): string[] {
  for (const cfg of cfgs)
    if (cfg.onchainSymbol === undefined)
      throw new Error(`${cfg.assetSymbol}: the listing config has no onchainSymbol`);
  return [
    `function ${fnName}() internal pure override returns (ExpectedListing[] memory listings) {
      listings = new ExpectedListing[](${cfgs.length});

      ${cfgs
        .map(
          (cfg, ix) => `listings[${ix}] = ExpectedListing({
                 listing: IAaveV3ConfigEngine.Listing({
                   ${renderListingSol({
                     ...cfg,
                     assetSymbol: cfg.onchainSymbol,
                     asset: translateJsAddressToSol(cfg.asset),
                     priceFeed: translateJsAddressToSol(cfg.priceFeed),
                   })}
                 }),
                 decimals: ${cfg.decimals}
               });`,
        )
        .join('\n')}
    }`,
  ];
}

export const assetListing: FeatureModule<Listing[]> = {
  value: FEATURE.ASSET_LISTING,
  description: 'newListings (listing a new asset)',
  cli: Effect.fn('assetListing.cli')(function* ({market}) {
    const response: Listing[] = [];
    yield* Console.log(`Fetching information for Assets assets on ${market}`);
    let more: boolean = true;
    while (more) {
      response.push(yield* fetchListing(market));
      more = yield* Prompt.Confirm({message: 'Do you want to list another asset?', initial: false});
    }
    return response;
  }),
  build({market, cfg}) {
    const listingTests = cfg.map(
      (cfg) => `function test_dustBinHas${cfg.assetSymbol}Funds() public {
            ${testExecuteProposal(market)}
            address aTokenAddress = ${market}.POOL.getReserveAToken(proposal.${cfg.assetSymbol}());
            assertGe(IERC20(aTokenAddress).balanceOf(address(${market}.DUST_BIN)), 10 ** ${cfg.decimals});
          }\n`,
    );
    const response: CodeArtifact = {
      code: {
        constants: cfg.map((cfg) => {
          const chainId = CHAIN_TO_CHAIN_ID[getMarketChain(market)];
          let listingConstant = `// ${getExplorerLink(chainId, cfg.asset)}\n`;
          listingConstant += `address public constant ${cfg.assetSymbol} = ${translateJsAddressToSol(cfg.asset)};\n`;
          listingConstant += `uint256 public constant ${cfg.assetSymbol}_SEED_AMOUNT = 1e${cfg.decimals};\n`;
          if (isAddress(cfg.priceFeed)) {
            listingConstant += `// ${getExplorerLink(chainId, cfg.priceFeed)}\n`;
          }
          listingConstant += `address public constant ${cfg.assetSymbol}_PRICE_FEED = ${translateJsAddressToSol(cfg.priceFeed)};\n`;
          return listingConstant;
        }),
        execute: cfg.map(
          (cfg) =>
            `IERC20(${cfg.assetSymbol}).forceApprove(address(${market}.POOL), ${cfg.assetSymbol}_SEED_AMOUNT);
            ${market}.POOL.supply({asset: ${cfg.assetSymbol}, amount: ${cfg.assetSymbol}_SEED_AMOUNT, onBehalfOf: ${market}.DUST_BIN, referralCode: 0});\n`,
        ),
        fn: [
          `function newListings() public pure override returns (IAaveV3ConfigEngine.Listing[] memory) {
          IAaveV3ConfigEngine.Listing[] memory listings = new IAaveV3ConfigEngine.Listing[](${
            cfg.length
          });

          ${cfg
            .map(
              (cfg, ix) => `listings[${ix}] = IAaveV3ConfigEngine.Listing({
               ${generateAssetListingSol(cfg)}
             });`,
            )
            .join('\n')}

          return listings;
        }`,
        ],
      },
      test: {
        fn: [...listingTests, ...listingOverrides(cfg, '_expectedListings')],
      },
      aip: {
        specification: cfg.map((cfg) => {
          let listingTemplate = `The table below illustrates the configured risk parameters for **${cfg.assetSymbol}**\n\n`;
          listingTemplate += `| Parameter | Value |\n`;
          listingTemplate += `| --- | --: |\n`;
          listingTemplate += `| Borrowable | ${cfg.enabledToBorrow} |\n`;
          listingTemplate += `| Collateral Enabled | ${!!cfg.liqThreshold} |\n`;
          listingTemplate += `| Supply Cap (${cfg.assetSymbol}) | ${transformNumberToHumanReadable(
            cfg.supplyCap,
          )} |\n`;
          listingTemplate += `| Borrow Cap (${cfg.assetSymbol}) | ${transformNumberToHumanReadable(
            cfg.borrowCap,
          )} |\n`;
          listingTemplate += `| LTV | ${transformNumberToPercent(cfg.ltv)} |\n`;
          listingTemplate += `| LT | ${transformNumberToPercent(cfg.liqThreshold)} |\n`;
          listingTemplate += `| Liquidation Bonus	| ${transformNumberToPercent(cfg.liqBonus)} |\n`;
          listingTemplate += `| Liquidation Protocol Fee | ${transformNumberToPercent(
            cfg.liqProtocolFee,
          )} |\n`;
          listingTemplate += `| Reserve Factor | ${transformNumberToPercent(
            cfg.reserveFactor,
          )} |\n`;
          listingTemplate += `| Base Variable Borrow Rate	| ${transformNumberToPercent(
            cfg.rateStrategyParams.baseVariableBorrowRate,
          )} |\n`;
          listingTemplate += `| Variable Slope 1 | ${transformNumberToPercent(
            cfg.rateStrategyParams.variableRateSlope1,
          )} |\n`;
          listingTemplate += `| Variable Slope 2 | ${transformNumberToPercent(
            cfg.rateStrategyParams.variableRateSlope2,
          )} |\n`;
          listingTemplate += `| Uoptimal | ${transformNumberToPercent(
            cfg.rateStrategyParams.optimalUtilizationRate,
          )} |\n`;
          listingTemplate += `| Flashloanable	| ${cfg.flashloanable} |\n`;
          listingTemplate += `| Oracle | ${cfg.priceFeed} |\n`;
          return listingTemplate;
        }),
      },
    };
    return response;
  },
};

export const assetListingCustom: FeatureModule<ListingWithCustomImpl[]> = {
  value: FEATURE.ASSET_LISTING_CUSTOM,
  description: 'newListingsCustom (listing a new asset, with custom implementations)',
  cli: Effect.fn('assetListingCustom.cli')(function* ({market}) {
    const response: ListingWithCustomImpl[] = [];
    let more: boolean = true;
    while (more) {
      response.push({base: yield* fetchListing(market), implementations: yield* fetchCustomImpl()});
      more = yield* Prompt.Confirm({message: 'Do you want to list another asset?', initial: false});
    }
    return response;
  }),
  build({market, cfg}) {
    const listingTests = cfg.map(
      (cfg) => `function test_dustBinHas${cfg.base.assetSymbol}Funds() public {
            ${testExecuteProposal(market)}
            address aTokenAddress = ${market}.POOL.getReserveAToken(proposal.${cfg.base.assetSymbol}());
            assertGe(IERC20(aTokenAddress).balanceOf(${market}.DUST_BIN), 10 ** ${cfg.base.decimals});
          }`,
    );
    const response: CodeArtifact = {
      code: {
        constants: cfg.map((cfg) => {
          const chainId = CHAIN_TO_CHAIN_ID[getMarketChain(market)];
          let listingConstant = `// ${getExplorerLink(chainId, cfg.base.asset)}\n`;
          listingConstant += `address public constant ${cfg.base.assetSymbol} = ${translateJsAddressToSol(cfg.base.asset)};\n`;
          if (isAddress(cfg.base.priceFeed)) {
            listingConstant += `// ${getExplorerLink(chainId, cfg.base.priceFeed)}\n`;
          }
          listingConstant += `address public constant ${cfg.base.assetSymbol}_PRICE_FEED = ${translateJsAddressToSol(cfg.base.priceFeed)};\n`;
          return listingConstant;
        }),
        execute: cfg.map(
          (cfg) =>
            `IERC20(${cfg.base.assetSymbol}).forceApprove(address(${market}.POOL), 10 ** ${cfg.base.decimals});
            ${market}.POOL.supply({asset: ${cfg.base.assetSymbol}, amount: 10 ** ${cfg.base.decimals}, onBehalfOf: ${market}.DUST_BIN, referralCode: 0});`,
        ),
        fn: [
          `function newListingsCustom() public pure override returns (IAaveV3ConfigEngine.ListingWithCustomImpl[] memory) {
          IAaveV3ConfigEngine.ListingWithCustomImpl[] memory listings = new IAaveV3ConfigEngine.ListingWithCustomImpl[](${
            cfg.length
          });

          ${cfg
            .map(
              (cfg, ix) => `listings[${ix}] = IAaveV3ConfigEngine.ListingWithCustomImpl(
                IAaveV3ConfigEngine.Listing({
                  ${generateAssetListingSol(cfg.base)}
                }),
                IAaveV3ConfigEngine.TokenImplementations({
                  aToken: ${translateJsAddressToSol(cfg.implementations.aToken)},
                  vToken: ${translateJsAddressToSol(cfg.implementations.vToken)}
                })
             );`,
            )
            .join('\n')}

          return listings;
        }`,
        ],
      },
      test: {
        fn: [
          ...listingTests,
          ...listingOverrides(
            cfg.map((cfg) => cfg.base),
            '_expectedCustomListings',
          ),
        ],
      },
    };
    return response;
  },
};
