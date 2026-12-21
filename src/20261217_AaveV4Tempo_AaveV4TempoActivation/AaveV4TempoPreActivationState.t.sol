// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {IOwnable} from 'aave-address-book/common/IOwnable.sol';
import {IHub} from 'aave-address-book/AaveV4.sol';
import {IAccessManaged} from 'aave-v4/dependencies/openzeppelin/IAccessManaged.sol';
import {IOwnable2Step} from 'src/interfaces/IOwnable2Step.sol';

import {MiscTempo} from 'aave-address-book/MiscTempo.sol';
import {AaveV4TempoExpectedState} from './AaveV4TempoExpectedState.sol';
import {AaveV4Tempo_AaveV4TempoActivation_20261217} from './AaveV4Tempo_AaveV4TempoActivation_20261217.sol';

/**
 * @dev The Tempo market as the payload finds it, read from the fork with nothing executed on
 *      top: what the deployer's relinquish (last block 54423290) and the Security Council
 *      Safe setup batch (block 54478933) left, the risk steward before it is activated, the closed
 *      market, the configuration as deployed, and the payload not deployed yet.
 * forge-config: default.networks.network = "tempo"
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261217_AaveV4Tempo_AaveV4TempoActivation/AaveV4TempoPreActivationState.t.sol -vv
 */
contract AaveV4TempoPreActivationState_Test is AaveV4TempoExpectedState {
  address internal constant GOVERNANCE_EXECUTOR_LVL_1 = 0x502fDdcC5586cf94BD0D313798f2006984D53DAF;
  address internal constant PAYLOADS_CONTROLLER = 0x63B16946b47B0B76d0819CaF05CDA3824ad4D98f;

  address internal bob = makeAddr('bob');

  /// @dev The fork alone, so every read is the state the chain is in.
  function setUp() public override {
    vm.createSelectFork(vm.rpcUrl('tempo'), FORK_BLOCK);
  }

  function test_handover_accessManagerRoleMembers() public view {
    _assertAccessManagerRoleMembers({stewardGranted: false});
  }

  function test_handover_deployerAndGovernanceHoldNoAccessManagerRole() public view {
    address[3] memory accounts = _deployerAndGovernance();
    uint64[10] memory roles = _allRoles();
    for (uint256 i; i < accounts.length; ++i) {
      for (uint256 j; j < roles.length; ++j) {
        assertFalse(
          _hasRole(roles[j], accounts[i]),
          string.concat(vm.toString(accounts[i]), ' holds role ', vm.toString(roles[j]))
        );
      }
    }
  }

  /// @dev The deployer still owns the risk steward, which the payload takes over for the Executor.
  function test_handover_deployerAndGovernanceOwnNothing() public view {
    address[3] memory accounts = _deployerAndGovernance();
    address[4] memory admins = _proxyAdmins();
    address[5] memory ownables = _twoStepOwnables();
    for (uint256 i; i < accounts.length; ++i) {
      address account = accounts[i];
      for (uint256 j; j < admins.length; ++j) {
        assertNotEq(IOwnable(admins[j]).owner(), account, 'owns a proxy admin');
      }
      for (uint256 j; j < ownables.length; ++j) {
        assertNotEq(IOwnable2Step(ownables[j]).owner(), account, 'owns a contract');
        assertNotEq(IOwnable2Step(ownables[j]).pendingOwner(), account, 'pending owner');
      }
      assertNotEq(IOwnable(EXECUTOR).owner(), account, 'owns the Executor');
      assertNotEq(
        IOwnable(address(MiscTempo.POOL_ADDRESSES_PROVIDER)).owner(),
        account,
        'owns the addresses provider'
      );
      assertNotEq(RISK_STEWARD.pendingOwner(), account, 'pending owner of the steward');
      if (account != DEPLOYER) assertNotEq(RISK_STEWARD.owner(), account, 'owns the steward');
    }
  }

  function test_handover_accessManagerIsAuthorityOfCoreContracts() public view {
    _assertAccessManagerIsAuthorityOfCoreContracts();
  }

  function test_handover_proxyAdminsOwnedBySecurityCouncil() public view {
    _assertProxyAdminsOwnedBySecurityCouncil();
  }

  function test_safeRound1_ownershipsAcceptedBySecurityCouncil() public view {
    _assertTwoStepOwnablesAndExecutorOwnedBySecurityCouncil();
  }

  function test_safeRound1_aclManagerRoles() public view {
    _assertAclManagerRoles({stewardIsRiskAdmin: false});
    assertEq(MiscTempo.POOL_ADDRESSES_PROVIDER.getACLAdmin(), MiscTempo.ACL_ADMIN, 'ACL admin');
    _assertAclRoles({account: GOVERNANCE_EXECUTOR_LVL_1, defaultAdmin: false, riskAdmin: false});
    _assertAclRoles({account: PAYLOADS_CONTROLLER, defaultAdmin: false, riskAdmin: false});
  }

  function test_safes() public view {
    _assertSafes();
  }

  function test_riskSteward_ownedByDeployerWithExecutorPending() public view {
    assertEq(RISK_STEWARD.owner(), DEPLOYER, 'owner');
    assertEq(RISK_STEWARD.pendingOwner(), EXECUTOR, 'pending owner');
  }

  function test_riskSteward_councilAndConfig() public view {
    _assertRiskStewardCouncilAndConfig();
  }

  function test_riskSteward_holdsNoAccessManagerRole() public view {
    uint64[10] memory roles = _allRoles();
    for (uint256 i; i < roles.length; ++i) {
      assertFalse(
        _hasRole(roles[i], address(RISK_STEWARD)),
        string.concat('steward holds role ', vm.toString(roles[i]))
      );
    }
  }

  /// @dev The steward forwards the update to the HubConfigurator, on which it has no role yet. The
  /// caps are twice the current ones, which its bounds allow.
  function test_riskSteward_riskCouncilCannotUpdateCaps() public {
    vm.expectRevert(
      abi.encodeWithSelector(
        IAccessManaged.AccessManagedUnauthorized.selector,
        address(RISK_STEWARD)
      ),
      address(HUB_CONFIGURATOR)
    );
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(_capsUpdate({addCap: 50_000_000, drawCap: 45_000_000}));
  }

  function test_marketClosed_everyPairHaltedAndActive() public view {
    _assertHalted({tokenizationPair: true, otherPairs: true});
  }

  function test_marketClosed_supplyReverts() public {
    _expectSupplyHalted({underlying: CBBTC, reserveId: CBBTC_ID});
    _expectSupplyHalted({underlying: OUSD, reserveId: OUSD_ID});
  }

  function test_marketClosed_borrowReverts() public {
    vm.expectRevert(IHub.SpokeHalted.selector, address(HUB));
    vm.prank(bob);
    SPOKE.borrow({reserveId: OUSD_ID, amount: 100e6, onBehalfOf: bob});
  }

  function test_marketClosed_tokenizationSpokeDepositReverts() public {
    deal2({asset: OUSD, user: bob, amount: 100e6});
    vm.startPrank(bob);
    IERC20(OUSD).approve(address(TOKENIZATION_SPOKE), 100e6);
    vm.expectRevert(IHub.SpokeHalted.selector, address(HUB));
    TOKENIZATION_SPOKE.deposit({assets: 100e6, receiver: bob});
    vm.stopPrank();
    assertEq(TOKENIZATION_SPOKE.maxDeposit(bob), 0, 'max deposit');
  }

  function test_configuration_proxyImplementations() public view {
    _assertProxyImplementations();
  }

  function test_configuration_hubAssets() public view {
    _assertHubAssets();
  }

  function test_configuration_spokeCapsAndRiskPremiumThresholds() public view {
    _assertSpokeCapsAndRiskPremiumThresholds({otherPairsHalted: true});
  }

  function test_configuration_reserves() public view {
    _assertReserves();
  }

  function test_configuration_liquidationConfig() public view {
    _assertLiquidationConfig();
  }

  function test_configuration_priceSources() public view {
    _assertPriceSources();
  }

  function test_configuration_spokeAndOracleWiring() public view {
    _assertSpokeAndOracleWiring();
  }

  function test_configuration_positionManagersRegisteredOnMainSpoke() public view {
    _assertPositionManagersRegisteredOnMainSpoke();
  }

  function test_configuration_tokenizationSpoke() public view {
    _assertTokenizationSpoke();
  }

  /// @dev The Security Council Safe must not send the activation before the payload is deployed.
  /// The address only matches while the test profile compiles the payload to the creation code of
  /// the deploy profile.
  function test_deployedPayloadIsTheCompiledOne() public view {
    address predicted = GovV3Helpers.predictDeterministicAddress(
      type(AaveV4Tempo_AaveV4TempoActivation_20261217).creationCode
    );
    assertEq(predicted, DEPLOYED_PAYLOAD, 'payload address');
    assertEq(
      keccak256(DEPLOYED_PAYLOAD.code),
      keccak256(type(AaveV4Tempo_AaveV4TempoActivation_20261217).runtimeCode),
      'payload code'
    );
  }

  function _deployerAndGovernance() internal pure returns (address[3] memory) {
    return [DEPLOYER, GOVERNANCE_EXECUTOR_LVL_1, PAYLOADS_CONTROLLER];
  }

  function _expectSupplyHalted(address underlying, uint256 reserveId) internal {
    deal2({asset: underlying, user: bob, amount: 1e6});
    vm.startPrank(bob);
    IERC20(underlying).approve(address(SPOKE), 1e6);
    vm.expectRevert(IHub.SpokeHalted.selector, address(HUB));
    SPOKE.supply({reserveId: reserveId, amount: 1e6, onBehalfOf: bob});
    vm.stopPrank();
  }
}
