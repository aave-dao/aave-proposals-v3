// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import 'forge-std/Test.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IAccessControl} from 'openzeppelin-contracts/contracts/access/IAccessControl.sol';
import {IPool} from 'aave-address-book/AaveV3.sol';
import {AaveV3Ethereum, AaveV3EthereumAssets} from 'aave-address-book/AaveV3Ethereum.sol';
import {UmbrellaEthereum, UmbrellaEthereumAssets} from 'aave-address-book/UmbrellaEthereum.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {IUmbrella} from 'aave-address-book/common/IUmbrella.sol';
import {ISafe} from '../interfaces/ISafe.sol';
import {RsETHIncidentDeficitCoverageBase} from './RsETHIncidentDeficitCoverageBase.sol';
import {AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208} from './AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208.sol';
import {AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208} from './AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.sol';

/// @dev Stands in for the Safe code at the Recovery Guardian address, so tests can read the payloads' revert reasons.
contract DelegateCaller {
  function delegate(address target, bytes calldata data) external {
    (bool success, bytes memory result) = target.delegatecall(data);
    if (!success) {
      assembly {
        revert(add(result, 32), mload(result))
      }
    }
  }
}

/**
 * @dev Test for AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208 and AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261208_AaveV3Ethereum_RsETHIncidentDeficitCoverage/AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.t.sol -vv
 */
contract AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208_Test is Test {
  address internal constant RECOVERY_GUARDIAN = 0x53cb4BB8F61fa45405dC75F476FaDAd801e653D9;
  address internal constant WETH = AaveV3EthereumAssets.WETH_UNDERLYING;
  address internal constant A_WETH = AaveV3EthereumAssets.WETH_A_TOKEN;
  IPool internal constant POOL = AaveV3Ethereum.POOL;
  IUmbrella internal constant UMBRELLA = UmbrellaEthereum.UMBRELLA;

  uint256 internal constant NON_INCIDENT_WETH_DEFICIT_OFFSET = 77e18;
  // block of the rsETH liquidation AIP execution
  uint256 internal constant LIQUIDATION_AIP_BLOCK = 25037701;
  // block before the execution of both payloads, used once the full coverage payload is executed
  uint256 internal constant BLOCK_BEFORE_EXECUTION = 26734946;
  // amount added to the WETH deficit offset by the rsETH liquidation AIP
  uint256 internal constant WETH_DEFICIT_OFFSET_INCREASE = 52_964.439525910725842244e18;
  // WETH deficit created by the rsETH liquidation AIP, before any coverage
  uint256 internal constant INITIAL_INCIDENT_WETH_DEFICIT = 52_964.439525686295996779e18;
  uint256 internal constant WETH_DEFICIT_OFFSET_AFTER_COVERAGE =
    NON_INCIDENT_WETH_DEFICIT_OFFSET + WETH_DEFICIT_OFFSET_INCREASE - INITIAL_INCIDENT_WETH_DEFICIT;
  uint256 internal constant TRIAL_COVERAGE_AMOUNT = 0.1 ether;
  uint256 internal constant COVERAGE_AMOUNT = INITIAL_INCIDENT_WETH_DEFICIT - TRIAL_COVERAGE_AMOUNT;
  // each aToken transfer rounds against the sender, so the trial can cost the Safe 1 wei more than it covers
  uint256 internal constant ROUNDING_BUFFER = 1 gwei;

  uint8 internal constant DELEGATECALL = 1;
  // Safe 1.4.1 storage layout
  uint256 internal constant SAFE_THRESHOLD_SLOT = 4;
  uint256 internal constant SAFE_NONCE_SLOT = 5;

  AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208 internal trialPayload;
  AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208 internal payload;
  bytes32 internal coverageManagerRole;
  bytes32 internal defaultAdminRole;

  // state at the latest block, or at BLOCK_BEFORE_EXECUTION once the full coverage payload is executed
  uint256 internal wethDeficit;
  uint256 internal wethDeficitOffset;
  // rsETH incident deficit left to cover by the payloads: the deficit offset above WETH_DEFICIT_OFFSET_AFTER_COVERAGE
  uint256 internal incidentWethDeficit;
  // deficit created by other liquidations, left after coverage
  uint256 internal nonIncidentWethDeficit;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'));
    coverageManagerRole = UMBRELLA.COVERAGE_MANAGER_ROLE();
    defaultAdminRole = UMBRELLA.DEFAULT_ADMIN_ROLE();
    if (_isCoverageExecuted()) {
      vm.createSelectFork(vm.rpcUrl('mainnet'), BLOCK_BEFORE_EXECUTION);
    }
    trialPayload = new AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208();
    payload = new AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208();

    wethDeficit = POOL.getReserveDeficit(WETH);
    wethDeficitOffset = UMBRELLA.getDeficitOffset(WETH);
    incidentWethDeficit = wethDeficitOffset - WETH_DEFICIT_OFFSET_AFTER_COVERAGE;
    nonIncidentWethDeficit = wethDeficit - incidentWethDeficit;

    // start without the aWETH the Safe may already hold, so each test controls the funded amount
    uint256 aWethBalance = IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN);
    vm.prank(RECOVERY_GUARDIAN);
    IERC20(A_WETH).transfer(makeAddr('aWethReceiver'), aWethBalance);
  }

  function test_constants() public view {
    assertEq(trialPayload.RECOVERY_GUARDIAN(), RECOVERY_GUARDIAN);
    assertEq(trialPayload.TRIAL_COVERAGE_AMOUNT(), TRIAL_COVERAGE_AMOUNT);
    assertEq(
      trialPayload.WETH_DEFICIT_OFFSET(),
      NON_INCIDENT_WETH_DEFICIT_OFFSET + WETH_DEFICIT_OFFSET_INCREASE
    );
    assertEq(
      trialPayload.WETH_DEFICIT_OFFSET_AFTER_TRIAL(),
      NON_INCIDENT_WETH_DEFICIT_OFFSET + WETH_DEFICIT_OFFSET_INCREASE - TRIAL_COVERAGE_AMOUNT
    );
    assertEq(payload.RECOVERY_GUARDIAN(), RECOVERY_GUARDIAN);
    assertEq(payload.INCIDENT_WETH_DEFICIT(), INITIAL_INCIDENT_WETH_DEFICIT);
    assertEq(payload.TRIAL_COVERAGE_AMOUNT(), trialPayload.TRIAL_COVERAGE_AMOUNT());
    assertEq(payload.COVERAGE_AMOUNT(), COVERAGE_AMOUNT);
    assertEq(payload.WETH_DEFICIT_OFFSET_AFTER_COVERAGE(), WETH_DEFICIT_OFFSET_AFTER_COVERAGE);
    assertEq(payload.NON_INCIDENT_WETH_DEFICIT_OFFSET(), NON_INCIDENT_WETH_DEFICIT_OFFSET);
  }

  function test_liquidationAipAmounts() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), LIQUIDATION_AIP_BLOCK - 1);
    assertEq(POOL.getReserveDeficit(WETH), 0, 'deficit before');
    assertEq(UMBRELLA.getDeficitOffset(WETH), NON_INCIDENT_WETH_DEFICIT_OFFSET, 'offset before');

    vm.createSelectFork(vm.rpcUrl('mainnet'), LIQUIDATION_AIP_BLOCK);
    assertEq(POOL.getReserveDeficit(WETH), INITIAL_INCIDENT_WETH_DEFICIT, 'deficit after');
    assertEq(
      UMBRELLA.getDeficitOffset(WETH),
      NON_INCIDENT_WETH_DEFICIT_OFFSET + WETH_DEFICIT_OFFSET_INCREASE,
      'offset after'
    );
  }

  function test_stateBeforeExecution() public view {
    // the trial payload may already be executed at the latest block
    assertApproxEqAbs(
      incidentWethDeficit,
      INITIAL_INCIDENT_WETH_DEFICIT,
      TRIAL_COVERAGE_AMOUNT,
      'incident deficit'
    );
    assertLe(nonIncidentWethDeficit, NON_INCIDENT_WETH_DEFICIT_OFFSET, 'non-incident deficit');
    assertEq(UMBRELLA.getPendingDeficit(WETH), 0, 'weth pending deficit');
    (bool slashable, ) = UMBRELLA.isReserveSlashable(WETH);
    assertFalse(slashable, 'weth slashable');

    assertTrue(UMBRELLA.hasRole(defaultAdminRole, RECOVERY_GUARDIAN), 'rg admin');
    assertFalse(UMBRELLA.hasRole(coverageManagerRole, RECOVERY_GUARDIAN), 'rg coverage manager');
    assertTrue(
      UMBRELLA.hasRole(defaultAdminRole, GovernanceV3Ethereum.EXECUTOR_LVL_1),
      'executor admin'
    );
    assertEq(UMBRELLA.getRoleAdmin(coverageManagerRole), defaultAdminRole, 'role admin');
    assertEq(IERC20(A_WETH).allowance(RECOVERY_GUARDIAN, address(UMBRELLA)), 0, 'aWETH allowance');
  }

  /// @dev Checks the state left by the execution of both payloads on mainnet, without executing them here.
  function test_stateAfterExecution() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'));
    vm.skip(!_isCoverageExecuted());

    assertEq(UMBRELLA.getDeficitOffset(WETH), NON_INCIDENT_WETH_DEFICIT_OFFSET, 'deficit offset');
    assertLe(POOL.getReserveDeficit(WETH), NON_INCIDENT_WETH_DEFICIT_OFFSET, 'weth deficit');
    assertEq(UMBRELLA.getPendingDeficit(WETH), 0, 'pending deficit');
    (bool slashable, ) = UMBRELLA.isReserveSlashable(WETH);
    assertFalse(slashable, 'slashable');

    assertFalse(UMBRELLA.hasRole(coverageManagerRole, RECOVERY_GUARDIAN), 'rg coverage manager');
    assertTrue(
      UMBRELLA.hasRole(defaultAdminRole, GovernanceV3Ethereum.EXECUTOR_LVL_1),
      'executor admin'
    );
    assertEq(IERC20(A_WETH).allowance(RECOVERY_GUARDIAN, address(UMBRELLA)), 0, 'aWETH allowance');
  }

  function test_trial() public {
    vm.skip(_isTrialExecuted());
    _fundAWeth(TRIAL_COVERAGE_AMOUNT);
    uint256 ethBefore = RECOVERY_GUARDIAN.balance;
    uint256 stkWethAssetsBefore = UmbrellaEthereumAssets.STK_WA_WETH_V1.totalAssets();

    vm.expectEmit(address(POOL));
    emit IPool.DeficitCovered(WETH, address(UMBRELLA), TRIAL_COVERAGE_AMOUNT);
    vm.expectEmit(address(UMBRELLA));
    emit IUmbrella.DeficitOffsetChanged(WETH, wethDeficitOffset - TRIAL_COVERAGE_AMOUNT);
    vm.expectEmit(address(UMBRELLA));
    emit IUmbrella.DeficitOffsetCovered(WETH, TRIAL_COVERAGE_AMOUNT);
    assertTrue(_executeThroughSafe(address(trialPayload)), 'safe execution');

    assertEq(POOL.getReserveDeficit(WETH), wethDeficit - TRIAL_COVERAGE_AMOUNT, 'weth deficit');
    assertEq(
      UMBRELLA.getDeficitOffset(WETH),
      wethDeficitOffset - TRIAL_COVERAGE_AMOUNT,
      'deficit offset'
    );
    assertEq(UMBRELLA.getPendingDeficit(WETH), 0, 'pending deficit');
    (bool slashable, ) = UMBRELLA.isReserveSlashable(WETH);
    assertFalse(slashable, 'slashable');
    assertEq(
      UmbrellaEthereumAssets.STK_WA_WETH_V1.totalAssets(),
      stkWethAssetsBefore,
      'stkWETH assets'
    );

    assertTrue(UMBRELLA.hasRole(defaultAdminRole, RECOVERY_GUARDIAN), 'rg admin');
    assertFalse(UMBRELLA.hasRole(coverageManagerRole, RECOVERY_GUARDIAN), 'rg coverage manager');
    assertLe(IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN), 1, 'rg aWETH');
    assertEq(IERC20(A_WETH).allowance(RECOVERY_GUARDIAN, address(UMBRELLA)), 0, 'aWETH allowance');
    assertEq(RECOVERY_GUARDIAN.balance, ethBefore, 'rg eth');
  }

  function test_execute() public {
    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER);
    uint256 aWethBeforeTrial = IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN);
    _executeTrial();
    uint256 aWethBefore = IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN);
    uint256 ethBefore = RECOVERY_GUARDIAN.balance;
    uint256 wethBefore = IERC20(WETH).balanceOf(RECOVERY_GUARDIAN);
    uint256 liquidityIndexBefore = POOL.getReserveNormalizedIncome(WETH);
    uint256 configurationBefore = POOL.getConfiguration(WETH).data;
    uint256 stkWethAssetsBefore = UmbrellaEthereumAssets.STK_WA_WETH_V1.totalAssets();

    vm.expectEmit(address(POOL));
    emit IPool.DeficitCovered(WETH, address(UMBRELLA), COVERAGE_AMOUNT);
    vm.expectEmit(address(UMBRELLA));
    emit IUmbrella.DeficitOffsetChanged(WETH, WETH_DEFICIT_OFFSET_AFTER_COVERAGE);
    vm.expectEmit(address(UMBRELLA));
    emit IUmbrella.DeficitOffsetCovered(WETH, COVERAGE_AMOUNT);
    vm.expectEmit(address(UMBRELLA));
    emit IUmbrella.DeficitOffsetChanged(WETH, NON_INCIDENT_WETH_DEFICIT_OFFSET);
    assertTrue(_executeThroughSafe(address(payload)), 'safe execution');

    _assertFullyCovered();
    assertEq(
      UmbrellaEthereumAssets.STK_WA_WETH_V1.totalAssets(),
      stkWethAssetsBefore,
      'stkWETH assets'
    );
    assertApproxEqAbs(
      aWethBefore - IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN),
      COVERAGE_AMOUNT,
      1,
      'rg aWETH spent'
    );
    assertApproxEqAbs(
      aWethBeforeTrial - IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN),
      incidentWethDeficit,
      3,
      'rg total aWETH spent'
    );
    assertEq(RECOVERY_GUARDIAN.balance, ethBefore, 'rg eth');
    assertEq(IERC20(WETH).balanceOf(RECOVERY_GUARDIAN), wethBefore, 'rg weth');
    assertEq(IERC20(A_WETH).balanceOf(address(UMBRELLA)), 0, 'umbrella aWETH');
    assertEq(POOL.getReserveNormalizedIncome(WETH), liquidityIndexBefore, 'liquidity index');
    assertEq(POOL.getConfiguration(WETH).data, configurationBefore, 'reserve configuration');
  }

  function test_trialThenExecute_keepsNonIncidentDeficit() public {
    address[] memory reserves = POOL.getReservesList();
    uint256[] memory deficits = new uint256[](reserves.length);
    uint256[] memory offsets = new uint256[](reserves.length);
    uint256[] memory pendingDeficits = new uint256[](reserves.length);
    for (uint256 i; i < reserves.length; ++i) {
      deficits[i] = POOL.getReserveDeficit(reserves[i]);
      offsets[i] = UMBRELLA.getDeficitOffset(reserves[i]);
      pendingDeficits[i] = UMBRELLA.getPendingDeficit(reserves[i]);
    }

    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER);
    _executeTrial();
    assertTrue(_executeThroughSafe(address(payload)), 'full execution');

    for (uint256 i; i < reserves.length; ++i) {
      // only the incident part of the WETH deficit is covered
      uint256 covered = reserves[i] == WETH ? incidentWethDeficit : 0;
      assertEq(POOL.getReserveDeficit(reserves[i]), deficits[i] - covered, 'reserve deficit');
      assertEq(
        UMBRELLA.getDeficitOffset(reserves[i]),
        reserves[i] == WETH ? NON_INCIDENT_WETH_DEFICIT_OFFSET : offsets[i],
        'deficit offset'
      );
      assertEq(UMBRELLA.getPendingDeficit(reserves[i]), pendingDeficits[i], 'pending deficit');
    }
  }

  function test_revert_trial_afterExecute() public {
    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER + TRIAL_COVERAGE_AMOUNT);
    _executeTrial();
    assertTrue(_executeThroughSafe(address(payload)));

    assertFalse(_tryExecuteThroughSafe(address(trialPayload)), 'trial execution');
    _assertFullyCovered();
  }

  function test_execute_rolesAfterExecution() public {
    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER);
    _executeTrial();
    assertTrue(_executeThroughSafe(address(payload)));

    assertFalse(UMBRELLA.hasRole(defaultAdminRole, RECOVERY_GUARDIAN), 'rg admin');
    assertFalse(UMBRELLA.hasRole(coverageManagerRole, RECOVERY_GUARDIAN), 'rg coverage manager');
    assertTrue(
      UMBRELLA.hasRole(defaultAdminRole, GovernanceV3Ethereum.EXECUTOR_LVL_1),
      'executor admin'
    );
    assertTrue(
      UMBRELLA.hasRole(coverageManagerRole, GovernanceV3Ethereum.EXECUTOR_LVL_1),
      'executor coverage manager'
    );
    assertTrue(
      UMBRELLA.hasRole(coverageManagerRole, UmbrellaEthereum.DEFICIT_OFFSET_CLINIC_STEWARD),
      'clinic steward coverage manager'
    );
  }

  function testFuzz_trialThenExecute_keepsExcessAWeth(uint256 excess) public {
    excess = bound(excess, 0, 10_000 ether);
    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER + excess);

    _executeTrial();
    assertTrue(_executeThroughSafe(address(payload)));

    assertApproxEqAbs(
      IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN),
      ROUNDING_BUFFER + excess,
      3,
      'rg aWETH'
    );
    _assertFullyCovered();
  }

  function test_keepsSafeStorage() public {
    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER);
    _executeTrial();
    _setSafeThresholdToOne();
    uint256 nonceBefore = ISafe(RECOVERY_GUARDIAN).nonce();

    vm.record();
    assertTrue(_execTransaction(address(payload)));
    (, bytes32[] memory writes) = vm.accesses(RECOVERY_GUARDIAN);

    assertEq(writes.length, 1, 'safe writes');
    assertEq(writes[0], bytes32(SAFE_NONCE_SLOT), 'safe nonce slot');
    assertEq(ISafe(RECOVERY_GUARDIAN).nonce(), nonceBefore + 1, 'nonce');
  }

  function test_wethMarketUsableAfterwards() public {
    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER);
    _executeTrial();
    assertTrue(_executeThroughSafe(address(payload)));

    address user = makeAddr('user');
    uint256 amount = 100 ether;
    deal(WETH, user, amount + 1 ether);
    vm.startPrank(user);
    IERC20(WETH).approve(address(POOL), amount);
    POOL.supply(WETH, amount, user, 0);
    POOL.borrow(WETH, amount / 2, 2, 0, user);
    IERC20(WETH).approve(address(POOL), type(uint256).max);
    POOL.repay(WETH, type(uint256).max, 2, user);
    POOL.withdraw(WETH, type(uint256).max, user);
    vm.stopPrank();

    // supply and borrow can each round up to 2 wei against the user, depending on the reserve indexes
    assertApproxEqAbs(IERC20(WETH).balanceOf(user), amount + 1 ether, 4, 'user weth');
    assertEq(POOL.getReserveDeficit(WETH), nonIncidentWethDeficit, 'weth deficit');
  }

  function test_revert_trial_directCall() public {
    vm.expectRevert(RsETHIncidentDeficitCoverageBase.OnlyRecoveryGuardian.selector);
    trialPayload.execute();
  }

  function test_revert_execute_directCall() public {
    vm.expectRevert(RsETHIncidentDeficitCoverageBase.OnlyRecoveryGuardian.selector);
    payload.execute();
  }

  function test_revert_trial_notEnoughAWeth() public {
    _fundAWeth(TRIAL_COVERAGE_AMOUNT - 1 gwei);

    assertFalse(_tryExecuteThroughSafe(address(trialPayload)), 'safe execution');

    _assertNothingCovered();
  }

  function test_revert_execute_notEnoughAWeth() public {
    _fundAWeth(incidentWethDeficit - 1 gwei);
    _executeTrial();
    uint256 deficitBefore = POOL.getReserveDeficit(WETH);

    assertFalse(_tryExecuteThroughSafe(address(payload)), 'full execution');

    assertEq(POOL.getReserveDeficit(WETH), deficitBefore, 'weth deficit');
    assertTrue(UMBRELLA.hasRole(defaultAdminRole, RECOVERY_GUARDIAN), 'rg admin');
  }

  function test_revert_trial_secondExecution() public {
    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER);
    _executeTrial();

    _expectExecuteRevert(
      address(trialPayload),
      AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208.UnexpectedDeficitOffset.selector
    );
  }

  function test_revert_execute_withoutTrial() public {
    vm.skip(_isTrialExecuted());
    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER);

    _expectExecuteRevert(
      address(payload),
      AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.DeficitNotFullyCovered.selector
    );
  }

  function test_revert_execute_lessDeficitThanExpected() public {
    _fundAWeth(incidentWethDeficit * 2);
    _executeTrial();
    // another coverage manager covers the non-incident deficit and part of the incident deficit, Umbrella then caps the
    // amount to cover
    uint256 covered = nonIncidentWethDeficit + 0.1 ether;
    vm.prank(RECOVERY_GUARDIAN);
    IERC20(A_WETH).transfer(GovernanceV3Ethereum.EXECUTOR_LVL_1, covered + ROUNDING_BUFFER);
    vm.startPrank(GovernanceV3Ethereum.EXECUTOR_LVL_1);
    IERC20(A_WETH).approve(address(UMBRELLA), covered);
    UMBRELLA.coverDeficitOffset(WETH, covered);
    vm.stopPrank();

    _expectExecuteRevert(
      address(payload),
      RsETHIncidentDeficitCoverageBase.UnexpectedDeficitCovered.selector
    );
  }

  function test_revert_trial_deficitOffsetRaised() public {
    vm.skip(_isTrialExecuted());
    _fundAWeth(TRIAL_COVERAGE_AMOUNT + ROUNDING_BUFFER);
    vm.prank(GovernanceV3Ethereum.EXECUTOR_LVL_1);
    UMBRELLA.setDeficitOffset(WETH, wethDeficitOffset + 1);

    _expectExecuteRevert(
      address(trialPayload),
      AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208.UnexpectedDeficitOffset.selector
    );
  }

  function test_revert_execute_deficitOffsetRaised() public {
    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER);
    _executeTrial();
    uint256 deficitOffset = UMBRELLA.getDeficitOffset(WETH);
    vm.prank(GovernanceV3Ethereum.EXECUTOR_LVL_1);
    UMBRELLA.setDeficitOffset(WETH, deficitOffset + 1);

    _expectExecuteRevert(
      address(payload),
      AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.DeficitNotFullyCovered.selector
    );
  }

  function test_revert_execute_deficitOffsetLowered() public {
    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER);
    _executeTrial();
    uint256 deficitOffset = UMBRELLA.getDeficitOffset(WETH);
    vm.prank(GovernanceV3Ethereum.EXECUTOR_LVL_1);
    UMBRELLA.setDeficitOffset(WETH, deficitOffset - 1);

    _expectExecuteRevert(
      address(payload),
      AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.DeficitNotFullyCovered.selector
    );
  }

  function testFuzz_execute_newDeficitBelowOffset(uint256 amount) public {
    amount = bound(amount, 0.01 ether, NON_INCIDENT_WETH_DEFICIT_OFFSET - nonIncidentWethDeficit);
    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER);
    _executeTrial();
    nonIncidentWethDeficit += _createWethDeficit(amount);

    assertTrue(_executeThroughSafe(address(payload)), 'safe execution');

    _assertFullyCovered();
  }

  function test_revert_execute_newDeficitAboveOffset() public {
    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER);
    _executeTrial();
    _createWethDeficit(NON_INCIDENT_WETH_DEFICIT_OFFSET + 1 ether);

    _expectExecuteRevert(address(payload), IUmbrella.TooMuchDeficitOffsetReduction.selector);
  }

  /// @dev Slashing only makes pending the deficit above the current deficit offset, so the deficit offset cannot be lowered.
  function test_revert_execute_newDeficitAboveOffset_slashed() public {
    _fundAWeth(incidentWethDeficit + ROUNDING_BUFFER);
    _executeTrial();
    _createWethDeficit(NON_INCIDENT_WETH_DEFICIT_OFFSET + 1 ether);
    UMBRELLA.slash(WETH);
    assertEq(
      UMBRELLA.getPendingDeficit(WETH) + UMBRELLA.getDeficitOffset(WETH),
      POOL.getReserveDeficit(WETH),
      'pending deficit'
    );

    _expectExecuteRevert(address(payload), IUmbrella.TooMuchDeficitOffsetReduction.selector);
  }

  function test_revert_ethAndWethNotUsed() public {
    vm.deal(RECOVERY_GUARDIAN, wethDeficit * 2);
    deal(WETH, RECOVERY_GUARDIAN, wethDeficit * 2);

    assertFalse(_tryExecuteThroughSafe(address(trialPayload)), 'trial execution');
    _assertNothingCovered();

    _fundAWeth(TRIAL_COVERAGE_AMOUNT + ROUNDING_BUFFER);
    _executeTrial();
    uint256 deficitBefore = POOL.getReserveDeficit(WETH);
    assertFalse(_tryExecuteThroughSafe(address(payload)), 'full execution');

    assertEq(POOL.getReserveDeficit(WETH), deficitBefore, 'weth deficit');
    assertEq(RECOVERY_GUARDIAN.balance, wethDeficit * 2, 'rg eth');
    assertEq(IERC20(WETH).balanceOf(RECOVERY_GUARDIAN), wethDeficit * 2, 'rg weth');
  }

  function test_revert_execute_secondSafeExecution() public {
    _fundAWeth(wethDeficit * 2);
    _executeTrial();
    assertTrue(_executeThroughSafe(address(payload)));

    assertFalse(_tryExecuteThroughSafe(address(payload)), 'second safe execution');
  }

  function test_revert_umbrellaAdminRevoked() public {
    _fundAWeth(incidentWethDeficit);
    vm.prank(GovernanceV3Ethereum.EXECUTOR_LVL_1);
    UMBRELLA.revokeRole(defaultAdminRole, RECOVERY_GUARDIAN);
    bytes memory expectedError = abi.encodeWithSelector(
      IAccessControl.AccessControlUnauthorizedAccount.selector,
      RECOVERY_GUARDIAN,
      defaultAdminRole
    );

    _etchDelegateCaller();
    vm.expectRevert(expectedError);
    DelegateCaller(RECOVERY_GUARDIAN).delegate(
      address(trialPayload),
      abi.encodeCall(trialPayload.execute, ())
    );
    vm.expectRevert(expectedError);
    DelegateCaller(RECOVERY_GUARDIAN).delegate(
      address(payload),
      abi.encodeCall(payload.execute, ())
    );
  }

  /// @dev Transfers aWETH to the Recovery Guardian, as it will be funded before execution.
  function _fundAWeth(uint256 amount) internal {
    address funder = makeAddr('funder');
    deal(WETH, funder, amount + 1 ether);
    vm.startPrank(funder);
    IERC20(WETH).approve(address(POOL), amount + 1 ether);
    POOL.supply(WETH, amount + 1 ether, funder, 0);
    IERC20(A_WETH).transfer(RECOVERY_GUARDIAN, amount);
    vm.stopPrank();
  }

  /// @dev Creates close to `amount` of WETH deficit, by liquidating a position whose collateral lost its value.
  function _createWethDeficit(uint256 amount) internal returns (uint256) {
    address borrower = makeAddr('borrower');
    address liquidator = makeAddr('liquidator');
    address wbtc = AaveV3EthereumAssets.WBTC_UNDERLYING;
    address oracle = address(AaveV3Ethereum.ORACLE);
    uint256 deficitBefore = POOL.getReserveDeficit(WETH);

    uint256 collateral = 10e8;
    deal(wbtc, borrower, collateral);
    vm.startPrank(borrower);
    IERC20(wbtc).approve(address(POOL), collateral);
    POOL.supply(wbtc, collateral, borrower, 0);
    POOL.borrow(WETH, amount, 2, 0, borrower);
    vm.stopPrank();

    vm.mockCall(oracle, abi.encodeCall(AaveV3Ethereum.ORACLE.getAssetPrice, (wbtc)), abi.encode(1));
    deal(WETH, liquidator, amount);
    vm.startPrank(liquidator);
    IERC20(WETH).approve(address(POOL), amount);
    POOL.liquidationCall(wbtc, WETH, borrower, amount, false);
    vm.stopPrank();
    vm.clearMockedCalls();

    uint256 newDeficit = POOL.getReserveDeficit(WETH) - deficitBefore;
    assertApproxEqRel(newDeficit, amount, 0.01e18, 'new deficit');
    return newDeficit;
  }

  /// @dev Executes the trial payload, unless it is already executed at the latest block.
  function _executeTrial() internal {
    if (!_isTrialExecuted()) {
      assertTrue(_executeThroughSafe(address(trialPayload)), 'trial execution');
    }
  }

  function _isTrialExecuted() internal view returns (bool) {
    return incidentWethDeficit == COVERAGE_AMOUNT;
  }

  /// @dev The full coverage payload gives up the Recovery Guardian's Umbrella `DEFAULT_ADMIN_ROLE`.
  function _isCoverageExecuted() internal view returns (bool) {
    return !UMBRELLA.hasRole(defaultAdminRole, RECOVERY_GUARDIAN);
  }

  function _expectExecuteRevert(address target, bytes4 expectedError) internal {
    _etchDelegateCaller();
    vm.expectRevert(expectedError);
    DelegateCaller(RECOVERY_GUARDIAN).delegate(target, abi.encodeCall(payload.execute, ()));
  }

  function _assertFullyCovered() internal view {
    assertEq(POOL.getReserveDeficit(WETH), nonIncidentWethDeficit, 'weth deficit');
    assertEq(UMBRELLA.getDeficitOffset(WETH), NON_INCIDENT_WETH_DEFICIT_OFFSET, 'deficit offset');
    assertEq(UMBRELLA.getPendingDeficit(WETH), 0, 'pending deficit');
    (bool slashable, uint256 slashableAmount) = UMBRELLA.isReserveSlashable(WETH);
    assertFalse(slashable, 'slashable');
    assertEq(slashableAmount, 0, 'slashable amount');
    assertFalse(UMBRELLA.hasRole(defaultAdminRole, RECOVERY_GUARDIAN), 'rg admin');
    assertFalse(UMBRELLA.hasRole(coverageManagerRole, RECOVERY_GUARDIAN), 'rg coverage manager');
    assertEq(IERC20(A_WETH).allowance(RECOVERY_GUARDIAN, address(UMBRELLA)), 0, 'aWETH allowance');
  }

  function _assertNothingCovered() internal view {
    assertEq(POOL.getReserveDeficit(WETH), wethDeficit, 'weth deficit');
    assertEq(UMBRELLA.getDeficitOffset(WETH), wethDeficitOffset, 'deficit offset');
    assertTrue(UMBRELLA.hasRole(defaultAdminRole, RECOVERY_GUARDIAN), 'rg admin');
    assertFalse(UMBRELLA.hasRole(coverageManagerRole, RECOVERY_GUARDIAN), 'rg coverage manager');
  }

  function _executeThroughSafe(address target) internal returns (bool) {
    _setSafeThresholdToOne();
    return _execTransaction(target);
  }

  /// @dev The Safe reverts with GS013 when the delegatecall fails and no safeTxGas/gasPrice is set.
  function _tryExecuteThroughSafe(address target) internal returns (bool) {
    _setSafeThresholdToOne();
    try this.execTransactionExternal(target) returns (bool success) {
      return success;
    } catch {
      return false;
    }
  }

  function execTransactionExternal(address target) external returns (bool) {
    return _execTransaction(target);
  }

  /// @dev Signs with a pre-validated signature (v = 1) of the first owner, which the Safe accepts when that owner sends the transaction.
  function _execTransaction(address target) internal returns (bool) {
    address owner = ISafe(RECOVERY_GUARDIAN).getOwners()[0];
    bytes memory signature = abi.encodePacked(
      bytes32(uint256(uint160(owner))),
      bytes32(0),
      uint8(1)
    );
    vm.prank(owner);
    return
      ISafe(RECOVERY_GUARDIAN).execTransaction(
        target,
        0,
        abi.encodeCall(payload.execute, ()),
        DELEGATECALL,
        0,
        0,
        0,
        address(0),
        payable(address(0)),
        signature
      );
  }

  function _setSafeThresholdToOne() internal {
    vm.store(RECOVERY_GUARDIAN, bytes32(SAFE_THRESHOLD_SLOT), bytes32(uint256(1)));
  }

  function _etchDelegateCaller() internal {
    vm.etch(RECOVERY_GUARDIAN, address(new DelegateCaller()).code);
  }
}
