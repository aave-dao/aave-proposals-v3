// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {AaveV3PayloadEthereum} from 'aave-helpers/src/v3-config-engine/AaveV3PayloadEthereum.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {SafeERC20} from 'openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol';

/**
 * @title Onboard USAT to Aave V3 Core Instance and Aave V4 Core Hub on Ethereum
 * @author Aave Labs
 * - Snapshot: https://snapshot.org/#/s:aavedao.eth/proposal/0x025fab1017e6da146fd56affe33737bd6b8476c9ace78466090156c8ea09f7ab
 * - Discussion: https://governance.aave.com/t/arfc-onboard-usat-to-aave-v3-core-instance-and-aave-v4-core-hub-on-ethereum/25817
 */
contract AaveV3Ethereum_OnboardUSATToV3CoreAndV4CoreHub_20261203 is AaveV3PayloadEthereum {
  using SafeERC20 for IERC20;

  // https://etherscan.io/address/0x07041776f5007ACa2A54844F50503a18A72A8b68
  address public constant USAT = 0x07041776f5007ACa2A54844F50503a18A72A8b68;
  uint256 public constant USAT_SEED_AMOUNT = 100e6;
  // https://etherscan.io/address/0x88025072A7dB6Db5e54E46d43850bb44CA93D6C0
  address public constant USAT_PRICE_FEED = AaveV3EthereumAssets.USDtb_ORACLE;

  function _postExecute() internal override {
    IERC20(USAT).forceApprove(address(AaveV3Ethereum.POOL), USAT_SEED_AMOUNT);
    AaveV3Ethereum.POOL.supply({
      asset: USAT,
      amount: USAT_SEED_AMOUNT,
      onBehalfOf: AaveV3Ethereum.DUST_BIN,
      referralCode: 0
    });
  }

  function newListings() public pure override returns (IAaveV3ConfigEngine.Listing[] memory) {
    IAaveV3ConfigEngine.Listing[] memory listings = new IAaveV3ConfigEngine.Listing[](1);

    listings[0] = IAaveV3ConfigEngine.Listing({
      asset: USAT,
      assetSymbol: 'USAT',
      priceFeed: USAT_PRICE_FEED,
      enabledToBorrow: EngineFlags.ENABLED,
      flashloanable: EngineFlags.DISABLED,
      ltv: 0,
      liqThreshold: 0,
      liqBonus: 0,
      reserveFactor: 10_00,
      supplyCap: 20_000_000,
      borrowCap: 18_000_000,
      liqProtocolFee: 0,
      rateStrategyParams: IAaveV3ConfigEngine.InterestRateInputData({
        optimalUsageRatio: 90_00,
        baseVariableBorrowRate: 0,
        variableRateSlope1: 4_40,
        variableRateSlope2: 20_00
      })
    });

    return listings;
  }
}
