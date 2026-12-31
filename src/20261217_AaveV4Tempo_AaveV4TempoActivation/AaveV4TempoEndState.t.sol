// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IOwnable} from 'aave-address-book/common/IOwnable.sol';
import {RiskStewardV4Config} from 'src/helpers/risk-stewards/RiskStewardV4Config.sol';
import {IOwnable2Step} from 'src/interfaces/IOwnable2Step.sol';

import {AaveV4TempoExpectedState} from './AaveV4TempoExpectedState.sol';

/**
 * @dev The Tempo market once the payload has run: roles, owners, the risk steward and every
 *      parameter of the Core Hub, the Main Spoke and the OUSD TokenizationSpoke, against the values
 *      of AaveV4TempoActivation.md. The OUSD TokenizationSpoke is still halted.
 * forge-config: default.networks.network = "tempo"
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261217_AaveV4Tempo_AaveV4TempoActivation/AaveV4TempoEndState.t.sol -vv
 */
contract AaveV4TempoEndState_Test is AaveV4TempoExpectedState {
  function setUp() public override {
    super.setUp();
    _executeThroughSecurityCouncil(address(proposal));
  }

  function test_onlyTokenizationSpokePairHalted() public view {
    _assertHalted({tokenizationPair: true, otherPairs: false});
  }

  function test_accessManagerRoleMembers() public view {
    _assertAccessManagerRoleMembers({stewardGranted: true});
  }

  function test_accessManagerIsAuthorityOfCoreContracts() public view {
    _assertAccessManagerIsAuthorityOfCoreContracts();
  }

  function test_proxyAdminsOwnedBySecurityCouncil() public view {
    _assertProxyAdminsOwnedBySecurityCouncil();
  }

  function test_proxyImplementations() public view {
    _assertProxyImplementations();
  }

  function test_treasurySpokeGatewayAndPositionManagersOwnedBySecurityCouncil() public view {
    _assertTwoStepOwnablesAndExecutorOwnedBySecurityCouncil();
  }

  function test_riskSteward() public view {
    assertEq(RISK_STEWARD.owner(), EXECUTOR, 'owner');
    assertEq(RISK_STEWARD.pendingOwner(), address(0), 'pending owner');
    _assertRiskStewardCouncilAndConfig();
    assertEq(
      abi.encode(RISK_STEWARD.getConfig()),
      abi.encode(RiskStewardV4Config.defaultConfig(HUB_CONFIGURATOR, SPOKE_CONFIGURATOR)),
      'config'
    );
  }

  function test_aclManagerRoles() public view {
    _assertAclManagerRoles({stewardIsRiskAdmin: true});
  }

  function test_deployerHoldsNothing() public view {
    uint64[10] memory roles = _allRoles();
    for (uint256 i; i < roles.length; ++i) {
      assertFalse(_hasRole(roles[i], DEPLOYER), 'deployer holds a role');
    }
    address[4] memory admins = _proxyAdmins();
    for (uint256 i; i < admins.length; ++i) {
      assertNotEq(IOwnable(admins[i]).owner(), DEPLOYER, 'deployer owns a proxy admin');
    }
    address[5] memory ownables = _twoStepOwnables();
    for (uint256 i; i < ownables.length; ++i) {
      assertNotEq(IOwnable2Step(ownables[i]).owner(), DEPLOYER, 'deployer owns a contract');
      assertNotEq(IOwnable2Step(ownables[i]).pendingOwner(), DEPLOYER, 'deployer pending owner');
    }
    assertNotEq(RISK_STEWARD.owner(), DEPLOYER, 'deployer owns the steward');
    assertNotEq(RISK_STEWARD.pendingOwner(), DEPLOYER, 'deployer pending owner of the steward');
  }

  function test_safes() public view {
    _assertSafes();
  }

  function test_hubAssets() public view {
    _assertHubAssets();
  }

  function test_spokeCapsAndRiskPremiumThresholds() public view {
    _assertSpokeCapsAndRiskPremiumThresholds({otherPairsHalted: false});
  }

  function test_reserves() public view {
    _assertReserves();
  }

  function test_liquidationConfig() public view {
    _assertLiquidationConfig();
  }

  function test_priceSources() public view {
    _assertPriceSources();
  }

  function test_spokeAndOracleWiring() public view {
    _assertSpokeAndOracleWiring();
  }

  function test_positionManagersRegisteredOnMainSpoke() public view {
    _assertPositionManagersRegisteredOnMainSpoke();
  }

  function test_tokenizationSpoke() public view {
    _assertTokenizationSpoke();
  }
}
