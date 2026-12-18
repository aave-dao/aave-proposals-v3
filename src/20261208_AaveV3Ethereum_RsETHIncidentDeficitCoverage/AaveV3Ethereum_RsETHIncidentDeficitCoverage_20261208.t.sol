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
  uint256 internal constant FORK_BLOCK = 26584941;

  address internal constant RECOVERY_GUARDIAN = 0x53cb4BB8F61fa45405dC75F476FaDAd801e653D9;
  address internal constant WETH = AaveV3EthereumAssets.WETH_UNDERLYING;
  address internal constant A_WETH = AaveV3EthereumAssets.WETH_A_TOKEN;
  IPool internal constant POOL = AaveV3Ethereum.POOL;
  IUmbrella internal constant UMBRELLA = UmbrellaEthereum.UMBRELLA;

  // state at FORK_BLOCK
  uint256 internal constant WETH_DEFICIT = 52_964.453912595963038573e18;
  uint256 internal constant WETH_DEFICIT_OFFSET = 53_041.439525910725842244e18;
  uint256 internal constant NON_INCIDENT_WETH_DEFICIT_OFFSET = 77e18;
  // rsETH incident deficit covered by the payloads: the deficit offset above NON_INCIDENT_WETH_DEFICIT_OFFSET
  uint256 internal constant INCIDENT_WETH_DEFICIT = 52_964.439525910725842244e18;
  // deficit left after coverage, created by other liquidations at blocks 25095029 and 25814774
  uint256 internal constant NON_INCIDENT_WETH_DEFICIT = 0.014386685237196329e18;
  uint256 internal constant TRIAL_COVERAGE_AMOUNT = 1 ether;
  // each aToken transfer rounds against the sender, so the trial can cost the Safe 1 wei more than it covers
  uint256 internal constant ROUNDING_BUFFER = 1 gwei;

  uint8 internal constant DELEGATECALL = 1;
  uint256 internal constant SAFE_THRESHOLD_SLOT = 4;
  // Safe 1.4.1 storage layout: singleton, owner count, guard and fallback handler
  uint256 internal constant SAFE_SINGLETON_SLOT = 0;
  uint256 internal constant SAFE_OWNER_COUNT_SLOT = 3;
  bytes32 internal constant SAFE_GUARD_SLOT =
    0x4a204f620c8c5ccdca3fd54d003badd85ba500436a431f0cbda4f558c93c34c8;
  bytes32 internal constant SAFE_FALLBACK_HANDLER_SLOT =
    0x6c9a6c4a39284e37ed1cf53d337577d14212a4870fb976a4366c693b939918d5;

  AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208 internal trialPayload;
  AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208 internal payload;
  bytes32 internal coverageManagerRole;
  bytes32 internal defaultAdminRole;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), FORK_BLOCK);
    trialPayload = new AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208();
    payload = new AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208();
    coverageManagerRole = UMBRELLA.COVERAGE_MANAGER_ROLE();
    defaultAdminRole = UMBRELLA.DEFAULT_ADMIN_ROLE();
  }

  function test_constants() public view {
    assertEq(trialPayload.RECOVERY_GUARDIAN(), RECOVERY_GUARDIAN);
    assertEq(trialPayload.TRIAL_COVERAGE_AMOUNT(), TRIAL_COVERAGE_AMOUNT);
    assertEq(payload.RECOVERY_GUARDIAN(), RECOVERY_GUARDIAN);
    assertEq(payload.NON_INCIDENT_WETH_DEFICIT_OFFSET(), NON_INCIDENT_WETH_DEFICIT_OFFSET);
  }

  function test_stateBeforeExecution() public view {
    assertEq(POOL.getReserveDeficit(WETH), WETH_DEFICIT, 'weth deficit');
    assertEq(UMBRELLA.getDeficitOffset(WETH), WETH_DEFICIT_OFFSET, 'weth deficit offset');
    assertEq(
      WETH_DEFICIT_OFFSET - NON_INCIDENT_WETH_DEFICIT_OFFSET,
      INCIDENT_WETH_DEFICIT,
      'incident deficit'
    );
    assertEq(
      WETH_DEFICIT - INCIDENT_WETH_DEFICIT,
      NON_INCIDENT_WETH_DEFICIT,
      'non-incident deficit'
    );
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
    assertEq(IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN), 0, 'rg aWETH');
  }

  function test_trial() public {
    _fundAWeth(TRIAL_COVERAGE_AMOUNT);
    uint256 ethBefore = RECOVERY_GUARDIAN.balance;
    uint256 stkWethAssetsBefore = UmbrellaEthereumAssets.STK_WA_WETH_V1.totalAssets();

    vm.expectEmit(address(POOL));
    emit IPool.DeficitCovered(WETH, address(UMBRELLA), TRIAL_COVERAGE_AMOUNT);
    vm.expectEmit(address(UMBRELLA));
    emit IUmbrella.DeficitOffsetChanged(WETH, WETH_DEFICIT_OFFSET - TRIAL_COVERAGE_AMOUNT);
    vm.expectEmit(address(UMBRELLA));
    emit IUmbrella.DeficitOffsetCovered(WETH, TRIAL_COVERAGE_AMOUNT);
    assertTrue(_executeThroughSafe(address(trialPayload)), 'safe execution');

    assertEq(POOL.getReserveDeficit(WETH), WETH_DEFICIT - TRIAL_COVERAGE_AMOUNT, 'weth deficit');
    assertEq(
      UMBRELLA.getDeficitOffset(WETH),
      WETH_DEFICIT_OFFSET - TRIAL_COVERAGE_AMOUNT,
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
    _fundAWeth(INCIDENT_WETH_DEFICIT);
    uint256 aWethBefore = IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN);
    uint256 ethBefore = RECOVERY_GUARDIAN.balance;
    uint256 liquidityIndexBefore = POOL.getReserveNormalizedIncome(WETH);
    uint256 configurationBefore = POOL.getConfiguration(WETH).data;
    uint256 stkWethAssetsBefore = UmbrellaEthereumAssets.STK_WA_WETH_V1.totalAssets();

    vm.expectEmit(address(POOL));
    emit IPool.DeficitCovered(WETH, address(UMBRELLA), INCIDENT_WETH_DEFICIT);
    vm.expectEmit(address(UMBRELLA));
    emit IUmbrella.DeficitOffsetChanged(WETH, NON_INCIDENT_WETH_DEFICIT_OFFSET);
    vm.expectEmit(address(UMBRELLA));
    emit IUmbrella.DeficitOffsetCovered(WETH, INCIDENT_WETH_DEFICIT);
    assertTrue(_executeThroughSafe(address(payload)), 'safe execution');

    _assertFullyCovered();
    assertEq(
      UmbrellaEthereumAssets.STK_WA_WETH_V1.totalAssets(),
      stkWethAssetsBefore,
      'stkWETH assets'
    );
    assertApproxEqAbs(
      aWethBefore - IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN),
      INCIDENT_WETH_DEFICIT,
      1,
      'rg aWETH spent'
    );
    assertEq(RECOVERY_GUARDIAN.balance, ethBefore, 'rg eth');
    assertEq(IERC20(WETH).balanceOf(RECOVERY_GUARDIAN), 0, 'rg weth');
    assertEq(IERC20(A_WETH).balanceOf(address(UMBRELLA)), 0, 'umbrella aWETH');
    assertEq(POOL.getReserveNormalizedIncome(WETH), liquidityIndexBefore, 'liquidity index');
    assertEq(POOL.getConfiguration(WETH).data, configurationBefore, 'reserve configuration');
  }

  function test_trialThenExecute() public {
    _fundAWeth(INCIDENT_WETH_DEFICIT + ROUNDING_BUFFER);
    uint256 aWethBefore = IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN);

    assertTrue(_executeThroughSafe(address(trialPayload)), 'trial execution');

    vm.expectEmit(address(POOL));
    emit IPool.DeficitCovered(
      WETH,
      address(UMBRELLA),
      INCIDENT_WETH_DEFICIT - TRIAL_COVERAGE_AMOUNT
    );
    vm.expectEmit(address(UMBRELLA));
    emit IUmbrella.DeficitOffsetChanged(WETH, NON_INCIDENT_WETH_DEFICIT_OFFSET);
    vm.expectEmit(address(UMBRELLA));
    emit IUmbrella.DeficitOffsetCovered(WETH, INCIDENT_WETH_DEFICIT - TRIAL_COVERAGE_AMOUNT);
    assertTrue(_executeThroughSafe(address(payload)), 'full execution');

    _assertFullyCovered();
    assertApproxEqAbs(
      aWethBefore - IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN),
      INCIDENT_WETH_DEFICIT,
      2,
      'rg aWETH spent'
    );
  }

  function test_trialAfterExecute() public {
    _fundAWeth(INCIDENT_WETH_DEFICIT + TRIAL_COVERAGE_AMOUNT);
    assertTrue(_executeThroughSafe(address(payload)));

    assertFalse(_tryExecuteThroughSafe(address(trialPayload)), 'trial execution');
    _assertFullyCovered();
  }

  function test_execute_rolesAfterExecution() public {
    _fundAWeth(INCIDENT_WETH_DEFICIT);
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

  function test_otherReservesUntouched() public {
    address[4] memory reserves = [
      AaveV3EthereumAssets.USDC_UNDERLYING,
      AaveV3EthereumAssets.USDT_UNDERLYING,
      AaveV3EthereumAssets.GHO_UNDERLYING,
      AaveV3EthereumAssets.wstETH_UNDERLYING
    ];
    uint256[4] memory offsets;
    uint256[4] memory deficits;
    for (uint256 i; i < reserves.length; ++i) {
      offsets[i] = UMBRELLA.getDeficitOffset(reserves[i]);
      deficits[i] = POOL.getReserveDeficit(reserves[i]);
    }

    _fundAWeth(INCIDENT_WETH_DEFICIT + ROUNDING_BUFFER);
    assertTrue(_executeThroughSafe(address(trialPayload)));
    assertTrue(_executeThroughSafe(address(payload)));

    for (uint256 i; i < reserves.length; ++i) {
      assertEq(UMBRELLA.getDeficitOffset(reserves[i]), offsets[i], 'deficit offset');
      assertEq(POOL.getReserveDeficit(reserves[i]), deficits[i], 'reserve deficit');
    }
  }

  function testFuzz_trialThenExecute_keepsExcessAWeth(uint256 excess) public {
    excess = bound(excess, 0, 10_000 ether);
    _fundAWeth(INCIDENT_WETH_DEFICIT + ROUNDING_BUFFER + excess);

    assertTrue(_executeThroughSafe(address(trialPayload)));
    assertTrue(_executeThroughSafe(address(payload)));

    assertApproxEqAbs(
      IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN),
      ROUNDING_BUFFER + excess,
      3,
      'rg aWETH'
    );
    _assertFullyCovered();
  }

  function testFuzz_execute_keepsExcessAWeth(uint256 excess) public {
    excess = bound(excess, 0, 10_000 ether);
    _fundAWeth(INCIDENT_WETH_DEFICIT + excess);

    assertTrue(_executeThroughSafe(address(payload)));

    assertApproxEqAbs(IERC20(A_WETH).balanceOf(RECOVERY_GUARDIAN), excess, 2, 'rg aWETH');
    _assertFullyCovered();
  }

  function test_keepsSafeStorage() public {
    _fundAWeth(INCIDENT_WETH_DEFICIT + ROUNDING_BUFFER);
    _setSafeThresholdToOne();
    ISafe safe = ISafe(RECOVERY_GUARDIAN);
    address[] memory ownersBefore = safe.getOwners();
    uint256 nonceBefore = safe.nonce();
    bytes32[5] memory slotsBefore = _safeSlots();

    assertTrue(_execTransaction(address(trialPayload)));
    assertTrue(_execTransaction(address(payload)));

    assertEq(safe.getOwners(), ownersBefore, 'owners');
    assertEq(safe.nonce(), nonceBefore + 2, 'nonce');
    bytes32[5] memory slotsAfter = _safeSlots();
    for (uint256 i; i < slotsBefore.length; ++i) {
      assertEq(slotsAfter[i], slotsBefore[i], 'safe slot');
    }
  }

  function test_wethMarketUsableAfterwards() public {
    _fundAWeth(INCIDENT_WETH_DEFICIT + ROUNDING_BUFFER);
    assertTrue(_executeThroughSafe(address(trialPayload)));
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

    assertApproxEqAbs(IERC20(WETH).balanceOf(user), amount + 1 ether, 2, 'user weth');
    assertEq(POOL.getReserveDeficit(WETH), NON_INCIDENT_WETH_DEFICIT, 'weth deficit');
  }

  function test_revert_trial_directCall() public {
    vm.expectRevert(
      AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208.OnlyRecoveryGuardian.selector
    );
    trialPayload.execute();
  }

  function test_revert_execute_directCall() public {
    vm.expectRevert(
      AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.OnlyRecoveryGuardian.selector
    );
    payload.execute();
  }

  function test_revert_trial_notEnoughAWeth() public {
    _fundAWeth(TRIAL_COVERAGE_AMOUNT - 1 gwei);

    assertFalse(_tryExecuteThroughSafe(address(trialPayload)), 'safe execution');

    _assertNothingCovered();
  }

  function test_revert_execute_notEnoughAWeth() public {
    _fundAWeth(INCIDENT_WETH_DEFICIT - 1 gwei);

    assertFalse(_tryExecuteThroughSafe(address(payload)), 'safe execution');

    _assertNothingCovered();
  }

  function test_revert_execute_notEnoughAWethAfterTrial() public {
    _fundAWeth(INCIDENT_WETH_DEFICIT - 1 gwei);
    assertTrue(_executeThroughSafe(address(trialPayload)), 'trial execution');

    assertFalse(_tryExecuteThroughSafe(address(payload)), 'full execution');

    assertEq(POOL.getReserveDeficit(WETH), WETH_DEFICIT - TRIAL_COVERAGE_AMOUNT, 'weth deficit');
    assertTrue(UMBRELLA.hasRole(defaultAdminRole, RECOVERY_GUARDIAN), 'rg admin');
  }

  function test_revert_ethAndWethNotUsed() public {
    vm.deal(RECOVERY_GUARDIAN, WETH_DEFICIT * 2);
    deal(WETH, RECOVERY_GUARDIAN, WETH_DEFICIT * 2);

    assertFalse(_tryExecuteThroughSafe(address(trialPayload)), 'trial execution');
    assertFalse(_tryExecuteThroughSafe(address(payload)), 'full execution');

    _assertNothingCovered();
    assertEq(RECOVERY_GUARDIAN.balance, WETH_DEFICIT * 2, 'rg eth');
    assertEq(IERC20(WETH).balanceOf(RECOVERY_GUARDIAN), WETH_DEFICIT * 2, 'rg weth');
  }

  function test_revert_execute_noDeficitToCover() public {
    _fundAWeth(WETH_DEFICIT * 2);
    assertTrue(_executeThroughSafe(address(payload)));

    _etchDelegateCaller();
    vm.expectRevert(AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.NoDeficitToCover.selector);
    DelegateCaller(RECOVERY_GUARDIAN).delegate(
      address(payload),
      abi.encodeCall(payload.execute, ())
    );
  }

  function test_revert_execute_secondSafeExecution() public {
    _fundAWeth(WETH_DEFICIT * 2);
    assertTrue(_executeThroughSafe(address(payload)));

    assertFalse(_tryExecuteThroughSafe(address(payload)), 'second safe execution');
  }

  function test_revert_umbrellaAdminRevoked() public {
    _fundAWeth(INCIDENT_WETH_DEFICIT);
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

  function _assertFullyCovered() internal view {
    assertEq(POOL.getReserveDeficit(WETH), NON_INCIDENT_WETH_DEFICIT, 'weth deficit');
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
    assertEq(POOL.getReserveDeficit(WETH), WETH_DEFICIT, 'weth deficit');
    assertEq(UMBRELLA.getDeficitOffset(WETH), WETH_DEFICIT_OFFSET, 'deficit offset');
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

  function _safeSlots() internal view returns (bytes32[5] memory slots) {
    slots[0] = vm.load(RECOVERY_GUARDIAN, bytes32(SAFE_SINGLETON_SLOT));
    slots[1] = vm.load(RECOVERY_GUARDIAN, bytes32(SAFE_OWNER_COUNT_SLOT));
    slots[2] = vm.load(RECOVERY_GUARDIAN, bytes32(SAFE_THRESHOLD_SLOT));
    slots[3] = vm.load(RECOVERY_GUARDIAN, SAFE_GUARD_SLOT);
    slots[4] = vm.load(RECOVERY_GUARDIAN, SAFE_FALLBACK_HANDLER_SLOT);
  }
}
