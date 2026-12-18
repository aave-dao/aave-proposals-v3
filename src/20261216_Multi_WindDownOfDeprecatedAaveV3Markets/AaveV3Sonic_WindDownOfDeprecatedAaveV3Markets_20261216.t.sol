// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Sonic, AaveV3SonicAssets} from 'aave-address-book/AaveV3Sonic.sol';
import {GovernanceV3Sonic} from 'aave-address-book/GovernanceV3Sonic.sol';
import {EngineFlags} from 'aave-v3-origin/contracts/extensions/v3-config-engine/EngineFlags.sol';
import {IAaveV3ConfigEngine} from 'aave-v3-origin/contracts/extensions/v3-config-engine/IAaveV3ConfigEngine.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {WindDownTestBase} from './WindDownTestBase.sol';
import {AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216} from './AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216.sol';

/**
 * @dev Test for AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261216_Multi_WindDownOfDeprecatedAaveV3Markets/AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216.t.sol -vv
 */
contract AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216_Test is
  ProtocolV3TestBase,
  WindDownTestBase
{
  AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('sonic'), 84178350);
    proposal = new AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3Sonic_WindDownOfDeprecatedAaveV3Markets_20261216',
      AaveV3Sonic.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](4);
    updatedAssets[0] = AaveV3SonicAssets.WETH_UNDERLYING;
    updatedAssets[1] = AaveV3SonicAssets.USDC_UNDERLYING;
    updatedAssets[2] = AaveV3SonicAssets.wS_UNDERLYING;
    updatedAssets[3] = AaveV3SonicAssets.stS_UNDERLYING;
    reserveConfigChangesTest(AaveV3Sonic.POOL, address(proposal), updatedAssets);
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
      asset: AaveV3SonicAssets.WETH_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[1] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3SonicAssets.USDC_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[2] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3SonicAssets.wS_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    borrowUpdates[3] = IAaveV3ConfigEngine.BorrowUpdate({
      asset: AaveV3SonicAssets.stS_UNDERLYING,
      enabledToBorrow: EngineFlags.KEEP_CURRENT,
      flashloanable: EngineFlags.KEEP_CURRENT,
      reserveFactor: 100_00
    });
    return borrowUpdates;
  }

  function test_windDown() public {
    Reserve[] memory reserves = new Reserve[](4);
    reserves[0] = Reserve({
      asset: AaveV3SonicAssets.WETH_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 800,
      sourceBefore: AaveV3SonicAssets.WETH_ORACLE,
      sourceAfter: address(0),
      fixedPrice: 0,
      freezes: false
    });
    reserves[1] = Reserve({
      asset: AaveV3SonicAssets.USDC_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: true,
      baseRateBefore: 500,
      slope2Before: 1_000,
      sourceBefore: AaveV3SonicAssets.USDC_ORACLE,
      sourceAfter: address(0),
      fixedPrice: 0,
      freezes: false
    });
    reserves[2] = Reserve({
      asset: AaveV3SonicAssets.wS_UNDERLYING,
      reserveFactorBefore: 9_900,
      ratesChange: false,
      baseRateBefore: 0,
      slope2Before: 0,
      sourceBefore: AaveV3SonicAssets.wS_ORACLE,
      sourceAfter: address(0),
      fixedPrice: 0,
      freezes: false
    });
    reserves[3] = Reserve({
      asset: AaveV3SonicAssets.stS_UNDERLYING,
      reserveFactorBefore: 1_000,
      ratesChange: false,
      baseRateBefore: 0,
      slope2Before: 0,
      sourceBefore: AaveV3SonicAssets.stS_ORACLE,
      sourceAfter: address(0),
      fixedPrice: 0,
      freezes: false
    });
    _checkWindDown(
      AaveV3Sonic.POOL,
      AaveV3Sonic.POOL_ADDRESSES_PROVIDER,
      AaveV3Sonic.AAVE_PROTOCOL_DATA_PROVIDER,
      address(proposal),
      GovernanceV3Sonic.EXECUTOR_LVL_1,
      reserves,
      address(0),
      false
    );
  }

  /// @dev Holds debt and collateral at the fork block
  address internal constant BORROWER = 0x8Df967d6dCc41e1bf7f3F56204CeCA6f96001657;

  /// @dev After execution, with its price sources stay, so no feed is retired, a current borrower repays and withdraws
  function test_borrowerExits() public {
    _executeAndRetireFeeds(
      AaveV3Sonic.POOL,
      AaveV3Sonic.POOL_ADDRESSES_PROVIDER,
      address(proposal),
      0
    );
    _checkBorrowerExits(AaveV3Sonic.POOL, AaveV3Sonic.AAVE_PROTOCOL_DATA_PROVIDER, BORROWER);
  }

  /// @dev After execution, with its price sources stay, so no feed is retired, the borrower can be liquidated once undercollateralized
  function test_liquidation() public {
    _executeAndRetireFeeds(
      AaveV3Sonic.POOL,
      AaveV3Sonic.POOL_ADDRESSES_PROVIDER,
      address(proposal),
      0
    );
    _checkLiquidation(
      AaveV3Sonic.POOL,
      AaveV3Sonic.POOL_ADDRESSES_PROVIDER,
      AaveV3Sonic.AAVE_PROTOCOL_DATA_PROVIDER,
      BORROWER
    );
  }
}
