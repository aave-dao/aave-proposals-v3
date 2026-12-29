// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3EthereumEtherFi, AaveV3EthereumEtherFiAssets} from 'aave-address-book/AaveV3EthereumEtherFi.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {WindDownTestBase} from './WindDownTestBase.sol';
import {AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216} from './AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216.sol';

/**
 * @dev Test for AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol -vv
 */
contract AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216_Test is
  ProtocolV3TestBase,
  WindDownTestBase
{
  AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26641961);
    proposal = new AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3EthereumEtherFi_WindDownOfDeprecatedAaveV3Markets_20261216',
      AaveV3EthereumEtherFi.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](4);
    updatedAssets[0] = AaveV3EthereumEtherFiAssets.FRAX_UNDERLYING;
    updatedAssets[1] = AaveV3EthereumEtherFiAssets.PYUSD_UNDERLYING;
    updatedAssets[2] = AaveV3EthereumEtherFiAssets.USDC_UNDERLYING;
    updatedAssets[3] = AaveV3EthereumEtherFiAssets.weETH_UNDERLYING;
    reserveConfigChangesTest(AaveV3EthereumEtherFi.POOL, address(proposal), updatedAssets);
  }

  function _expectedBorrowChanges()
    internal
    pure
    override
    returns (IAaveV3ConfigEngine.BorrowUpdate[] memory)
  {
    IAaveV3ConfigEngine.BorrowUpdate[] memory borrowUpdates;
    borrowUpdates = new IAaveV3ConfigEngine.BorrowUpdate[](4);

    borrowUpdates[0] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3EthereumEtherFiAssets.FRAX_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[1] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3EthereumEtherFiAssets.PYUSD_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[2] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3EthereumEtherFiAssets.USDC_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[3] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3EthereumEtherFiAssets.weETH_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    return borrowUpdates;
  }

  function _expectedFreezeChanges()
    internal
    pure
    override
    returns (address[] memory assets, bool[] memory frozen)
  {
    assets = new address[](3);
    frozen = new bool[](3);

    assets[0] = AaveV3EthereumEtherFiAssets.PYUSD_UNDERLYING;
    frozen[0] = true;
    assets[1] = AaveV3EthereumEtherFiAssets.USDC_UNDERLYING;
    frozen[1] = true;
    assets[2] = AaveV3EthereumEtherFiAssets.weETH_UNDERLYING;
    frozen[2] = true;
  }

  function test_windDown() public {
    Reserve[] memory reserves = new Reserve[](4);
    reserves[0] = Reserve({
      asset: AaveV3EthereumEtherFiAssets.weETH_UNDERLYING,
      reserveFactorBefore: 4_500,
      ratesChange: false,
      baseRateBefore: 0,
      slope2Before: 0,
      sourceBefore: AaveV3EthereumEtherFiAssets.weETH_ORACLE,
      sourceAfter: address(0),
      fixedPrice: 0,
      freezes: true
    });
    reserves[1] = Reserve({
      asset: AaveV3EthereumEtherFiAssets.USDC_UNDERLYING,
      reserveFactorBefore: 1_000,
      ratesChange: false,
      baseRateBefore: 0,
      slope2Before: 0,
      sourceBefore: AaveV3EthereumEtherFiAssets.USDC_ORACLE,
      sourceAfter: address(0),
      fixedPrice: 0,
      freezes: true
    });
    reserves[2] = Reserve({
      asset: AaveV3EthereumEtherFiAssets.PYUSD_UNDERLYING,
      reserveFactorBefore: 2_000,
      ratesChange: false,
      baseRateBefore: 0,
      slope2Before: 0,
      sourceBefore: AaveV3EthereumEtherFiAssets.PYUSD_ORACLE,
      sourceAfter: address(0),
      fixedPrice: 0,
      freezes: true
    });
    reserves[3] = Reserve({
      asset: AaveV3EthereumEtherFiAssets.FRAX_UNDERLYING,
      reserveFactorBefore: 2_000,
      ratesChange: false,
      baseRateBefore: 0,
      slope2Before: 0,
      sourceBefore: AaveV3EthereumEtherFiAssets.FRAX_ORACLE,
      sourceAfter: address(0),
      fixedPrice: 0,
      freezes: false
    });
    _checkWindDown(
      AaveV3EthereumEtherFi.POOL,
      AaveV3EthereumEtherFi.POOL_ADDRESSES_PROVIDER,
      AaveV3EthereumEtherFi.AAVE_PROTOCOL_DATA_PROVIDER,
      address(proposal),
      GovernanceV3Ethereum.EXECUTOR_LVL_1,
      reserves,
      address(0),
      false
    );
  }

  /// @dev Holds debt and collateral at the fork block
  address internal constant BORROWER = 0x07132F1829F05925f80da33aFb21b3D3AF4A0a16;

  /// @dev After execution, with its price sources stay, so no feed is retired, a current borrower repays and withdraws
  function test_borrowerExits() public {
    _executeAndRetireFeeds(
      AaveV3EthereumEtherFi.POOL,
      AaveV3EthereumEtherFi.POOL_ADDRESSES_PROVIDER,
      address(proposal),
      0
    );
    _checkBorrowerExits(
      AaveV3EthereumEtherFi.POOL,
      AaveV3EthereumEtherFi.AAVE_PROTOCOL_DATA_PROVIDER,
      BORROWER
    );
  }

  /// @dev After execution, with its price sources stay, so no feed is retired, the borrower can be liquidated once undercollateralized
  function test_liquidation() public {
    _executeAndRetireFeeds(
      AaveV3EthereumEtherFi.POOL,
      AaveV3EthereumEtherFi.POOL_ADDRESSES_PROVIDER,
      address(proposal),
      0
    );
    _checkLiquidation(
      AaveV3EthereumEtherFi.POOL,
      AaveV3EthereumEtherFi.POOL_ADDRESSES_PROVIDER,
      AaveV3EthereumEtherFi.AAVE_PROTOCOL_DATA_PROVIDER,
      BORROWER
    );
  }
}
