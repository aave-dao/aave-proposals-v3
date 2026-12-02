// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {AaveV3Plasma, AaveV3PlasmaAssets} from 'aave-address-book/AaveV3Plasma.sol';
import {MiscPlasma} from 'aave-address-book/MiscPlasma.sol';
import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {DataTypes} from 'aave-v3-origin/contracts/protocol/libraries/types/DataTypes.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3Plasma_AssetListingPendlePTsUSDe28JAN2027Plasma_20261022} from './AaveV3Plasma_AssetListingPendlePTsUSDe28JAN2027Plasma_20261022.sol';
import {AaveV3Plasma_PTRiskOraclePTsUSDe28JAN2027Plasma_20261022} from './AaveV3Plasma_PTRiskOraclePTsUSDe28JAN2027Plasma_20261022.sol';
import {AgentHubConfigs} from '../helpers/agent-hub/Configs.sol';
import {IAgentConfigurator} from '../interfaces/IAgentConfigurator.sol';
import {IAgentHub} from '../interfaces/IAgentHub.sol';
import {IPendlePriceCapAdapter} from '../interfaces/IPendlePriceCapAdapter.sol';
import {IRangeValidationModule} from '../interfaces/IRangeValidationModule.sol';
import {IRiskOracle} from '../interfaces/IRiskOracle.sol';
import {PercentageMath} from 'aave-v3-origin/contracts/protocol/libraries/math/PercentageMath.sol';

/**
 * @dev Test for AaveV3Plasma_PTRiskOraclePTsUSDe28JAN2027Plasma_20261022, executed after the listing payload
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261022_AaveV3Plasma_AssetListingPendlePTsUSDe28JAN2027Plasma/AaveV3Plasma_PTRiskOraclePTsUSDe28JAN2027Plasma_20261022.t.sol -vv
 */
contract AaveV3Plasma_PTRiskOraclePTsUSDe28JAN2027Plasma_20261022_Test is ProtocolV3TestBase {
  uint8 internal constant EXPECTED_EMODE_ID = 27;
  // AIP md, PT token row
  address internal constant EXPECTED_PT = 0x257561233419039BeC3a28be717d14B4f490883D;
  // AIP md, PT Risk Oracle section: 100 bps per discount rate injection, 2 day minimum delay
  uint120 internal constant EXPECTED_DISCOUNT_RANGE = 1e16;
  uint256 internal constant EXPECTED_DISCOUNT_MIN_DELAY = 2 days;
  // AIP md, PT Risk Oracle section: 50 bps per eMode LTV, LT and LB injection, 3 day minimum delay
  uint120 internal constant EXPECTED_EMODE_RANGE_BPS = 50;
  uint256 internal constant EXPECTED_EMODE_MIN_DELAY = 3 days;

  AaveV3Plasma_AssetListingPendlePTsUSDe28JAN2027Plasma_20261022 internal listing;
  AaveV3Plasma_PTRiskOraclePTsUSDe28JAN2027Plasma_20261022 internal proposal;
  IAgentHub internal hub = IAgentHub(MiscPlasma.AGENT_HUB);

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('plasma'), 37634563);
    listing = new AaveV3Plasma_AssetListingPendlePTsUSDe28JAN2027Plasma_20261022();
    proposal = new AaveV3Plasma_PTRiskOraclePTsUSDe28JAN2027Plasma_20261022();
  }

  /// forge-config: default.isolate = true
  function test_defaultProposalExecution() public {
    GovV3Helpers.executePayload(vm, address(listing));
    defaultTest(
      'AaveV3Plasma_PTRiskOraclePTsUSDe28JAN2027Plasma_20261022',
      AaveV3Plasma.POOL,
      address(proposal)
    );
  }

  function test_constantsMatchTheListing() public view {
    assertEq(proposal.PT_sUSDE_28JAN2027(), EXPECTED_PT, 'risk oracle payload market');
    assertEq(listing.PT_sUSDE_28JAN2027(), EXPECTED_PT, 'listing payload market');
    assertEq(proposal.EMODE_LABEL(), listing.EMODE_LABEL());
  }

  /// @dev The eMode only exists once the listing payload has run, so the order of actions matters.
  function test_eModeNotFoundBeforeTheListing() public {
    vm.expectRevert(
      AaveV3Plasma_PTRiskOraclePTsUSDe28JAN2027Plasma_20261022.EModeNotFound.selector
    );
    proposal.eModeId();
  }

  function test_agentsAllowTheNewMarkets() public {
    address[] memory discountBefore = hub.getAllowedMarkets(proposal.DISCOUNT_RATE_AGENT_ID());
    address[] memory eModeBefore = hub.getAllowedMarkets(proposal.EMODE_AGENT_ID());

    _executeBoth();

    assertEq(proposal.eModeId(), EXPECTED_EMODE_ID, 'eMode id');
    _assertMarketsDiff(
      'discount',
      discountBefore,
      hub.getAllowedMarkets(proposal.DISCOUNT_RATE_AGENT_ID()),
      EXPECTED_PT,
      AaveV3PlasmaAssets.PT_sUSDE_22OCT2026_UNDERLYING
    );
    _assertMarketsDiff(
      'eMode',
      eModeBefore,
      hub.getAllowedMarkets(proposal.EMODE_AGENT_ID()),
      address(uint160(EXPECTED_EMODE_ID)),
      address(0)
    );
  }

  function test_agentsStayWired() public {
    _executeBoth();

    assertEq(
      hub.getAgentAddress(proposal.DISCOUNT_RATE_AGENT_ID()),
      MiscPlasma.LLAMARISK_PT_DISCOUNT_RATE_AGENT
    );
    assertEq(hub.getAgentAddress(proposal.EMODE_AGENT_ID()), MiscPlasma.LLAMARISK_PT_EMODE_AGENT);
    assertTrue(hub.isAgentEnabled(proposal.DISCOUNT_RATE_AGENT_ID()));
    assertTrue(hub.isAgentEnabled(proposal.EMODE_AGENT_ID()));
    assertEq(
      hub.getRiskOracle(proposal.DISCOUNT_RATE_AGENT_ID()),
      MiscPlasma.LLAMARISK_RISK_ORACLE
    );
    assertEq(hub.getRiskOracle(proposal.EMODE_AGENT_ID()), MiscPlasma.LLAMARISK_RISK_ORACLE);
    assertTrue(AaveV3Plasma.ACL_MANAGER.isRiskAdmin(MiscPlasma.LLAMARISK_PT_DISCOUNT_RATE_AGENT));
    assertTrue(AaveV3Plasma.ACL_MANAGER.isRiskAdmin(MiscPlasma.LLAMARISK_PT_EMODE_AGENT));

    uint256 discountId = proposal.DISCOUNT_RATE_AGENT_ID();
    uint256 eModeAgentId = proposal.EMODE_AGENT_ID();
    assertEq(hub.getMinimumDelay(discountId), EXPECTED_DISCOUNT_MIN_DELAY);
    assertEq(hub.getMinimumDelay(eModeAgentId), EXPECTED_EMODE_MIN_DELAY);
    _assertAbsoluteRange(discountId, AgentHubConfigs.DISCOUNT_UPDATE_TYPE, EXPECTED_DISCOUNT_RANGE);
    _assertAbsoluteRange(eModeAgentId, 'EModeLTV', EXPECTED_EMODE_RANGE_BPS);
    _assertAbsoluteRange(eModeAgentId, 'EModeLiquidationThreshold', EXPECTED_EMODE_RANGE_BPS);
    _assertAbsoluteRange(eModeAgentId, 'EModeLiquidationBonus', EXPECTED_EMODE_RANGE_BPS);
  }

  function test_e2eAgentsInjectForTheNewMarkets() public {
    _executeBoth();

    IPendlePriceCapAdapter adapter = IPendlePriceCapAdapter(
      AaveV3Plasma.ORACLE.getSourceOfAsset(EXPECTED_PT)
    );
    uint256 newDiscountRate = adapter.discountRatePerYear() +
      AgentHubConfigs.DISCOUNT_RANGE_ABS /
      2;

    address eModeMarket = address(uint160(EXPECTED_EMODE_ID));
    DataTypes.CollateralConfig memory before = AaveV3Plasma.POOL.getEModeCategoryCollateralConfig(
      EXPECTED_EMODE_ID
    );
    uint256 newLtv = before.ltv - 10;
    uint256 newLt = before.liquidationThreshold - 10;
    uint256 newLb = before.liquidationBonus - PercentageMath.PERCENTAGE_FACTOR - 10;

    _publish(AgentHubConfigs.DISCOUNT_UPDATE_TYPE, EXPECTED_PT, abi.encodePacked(newDiscountRate));
    _publish(AgentHubConfigs.EMODE_UPDATE_TYPE, eModeMarket, abi.encode(newLtv, newLt, newLb));

    uint256[] memory agentIds = new uint256[](2);
    agentIds[0] = proposal.DISCOUNT_RATE_AGENT_ID();
    agentIds[1] = proposal.EMODE_AGENT_ID();
    (bool shouldExecute, IAgentHub.ActionData[] memory actions) = hub.check(agentIds);
    assertTrue(shouldExecute);
    assertEq(actions.length, 2);
    assertEq(actions[0].markets[0], EXPECTED_PT);
    assertEq(actions[1].markets[0], eModeMarket);

    hub.execute(actions);

    assertEq(adapter.discountRatePerYear(), newDiscountRate, 'discount rate');
    DataTypes.CollateralConfig memory afterConfig = AaveV3Plasma
      .POOL
      .getEModeCategoryCollateralConfig(EXPECTED_EMODE_ID);
    assertEq(afterConfig.ltv, newLtv, 'ltv');
    assertEq(afterConfig.liquidationThreshold, newLt, 'lt');
    assertEq(afterConfig.liquidationBonus, newLb + PercentageMath.PERCENTAGE_FACTOR, 'lb');
  }

  function test_onlyTheNewPTDiscountUpdateIsInjected() public {
    _executeBoth();

    address maturedPT = AaveV3PlasmaAssets.PT_sUSDE_22OCT2026_UNDERLYING;
    IPendlePriceCapAdapter maturedAdapter = IPendlePriceCapAdapter(
      AaveV3Plasma.ORACLE.getSourceOfAsset(maturedPT)
    );
    IPendlePriceCapAdapter adapter = IPendlePriceCapAdapter(
      AaveV3Plasma.ORACLE.getSourceOfAsset(EXPECTED_PT)
    );
    uint256 maturedRate = maturedAdapter.discountRatePerYear();
    uint256 newDiscountRate = adapter.discountRatePerYear() +
      AgentHubConfigs.DISCOUNT_RANGE_ABS /
      2;

    _publish(
      AgentHubConfigs.DISCOUNT_UPDATE_TYPE,
      maturedPT,
      abi.encodePacked(maturedRate + AgentHubConfigs.DISCOUNT_RANGE_ABS / 2)
    );
    _publish(AgentHubConfigs.DISCOUNT_UPDATE_TYPE, EXPECTED_PT, abi.encodePacked(newDiscountRate));

    uint256[] memory agentIds = new uint256[](1);
    agentIds[0] = proposal.DISCOUNT_RATE_AGENT_ID();
    (bool shouldExecute, IAgentHub.ActionData[] memory actions) = hub.check(agentIds);
    assertTrue(shouldExecute);
    assertEq(actions.length, 1);
    assertEq(actions[0].markets.length, 1, 'injected markets');
    assertEq(actions[0].markets[0], EXPECTED_PT);

    hub.execute(actions);

    assertEq(adapter.discountRatePerYear(), newDiscountRate, 'new PT discount rate');
  }

  function test_outOfRangeDiscountUpdateIsNotInjected() public {
    _executeBoth();

    IPendlePriceCapAdapter adapter = IPendlePriceCapAdapter(
      AaveV3Plasma.ORACLE.getSourceOfAsset(EXPECTED_PT)
    );
    _publish(
      AgentHubConfigs.DISCOUNT_UPDATE_TYPE,
      EXPECTED_PT,
      abi.encodePacked(adapter.discountRatePerYear() + AgentHubConfigs.DISCOUNT_RANGE_ABS + 1)
    );

    uint256[] memory agentIds = new uint256[](1);
    agentIds[0] = proposal.DISCOUNT_RATE_AGENT_ID();
    (bool shouldExecute, ) = hub.check(agentIds);
    assertFalse(shouldExecute);
  }

  /// @dev Each agent-id guard reverts with its own id when the hub points the id elsewhere.
  function test_executeRevertsOnAgentMismatch() public {
    uint256[2] memory ids = [proposal.DISCOUNT_RATE_AGENT_ID(), proposal.EMODE_AGENT_ID()];
    for (uint256 i; i < ids.length; i++) {
      vm.mockCall(
        address(hub),
        abi.encodeCall(IAgentConfigurator.getAgentAddress, (ids[i])),
        abi.encode(address(1))
      );
      vm.expectRevert(
        abi.encodeWithSelector(
          AaveV3Plasma_PTRiskOraclePTsUSDe28JAN2027Plasma_20261022.AgentMismatch.selector,
          ids[i]
        )
      );
      proposal.execute();
      vm.clearMockedCalls();
    }
  }

  /// @dev `removed == address(0)` means nothing is removed. Assumes no duplicate markets.
  function _assertMarketsDiff(
    string memory label,
    address[] memory before,
    address[] memory afterList,
    address added,
    address removed
  ) internal pure {
    assertFalse(_contains(before, added), label);
    if (removed != address(0)) assertTrue(_contains(before, removed), label);
    uint256 kept;
    for (uint256 i = 0; i < before.length; i++) {
      if (before[i] == removed) continue;
      assertTrue(_contains(afterList, before[i]), label);
      kept++;
    }
    assertEq(afterList.length, kept + 1, label);
    assertTrue(_contains(afterList, added), label);
  }

  function _contains(address[] memory list, address item) internal pure returns (bool) {
    for (uint256 i = 0; i < list.length; i++) {
      if (list[i] == item) return true;
    }
    return false;
  }

  function _executeBoth() internal {
    GovV3Helpers.executePayload(vm, address(listing));
    GovV3Helpers.executePayload(vm, address(proposal));
  }

  function _assertAbsoluteRange(
    uint256 agentId,
    string memory updateType,
    uint120 expected
  ) internal view {
    IRangeValidationModule.RangeConfig memory config = IRangeValidationModule(
      MiscPlasma.RANGE_VALIDATION_MODULE
    ).getDefaultRangeConfig(MiscPlasma.AGENT_HUB, agentId, updateType);

    assertEq(config.maxIncrease, expected, 'unexpected maxIncrease');
    assertEq(config.maxDecrease, expected, 'unexpected maxDecrease');
    // Absolute, because a relative cap is measured against a previous injection that a fresh id
    // does not have, which would leave the first one unbounded.
    assertFalse(config.isIncreaseRelative, 'increase should be absolute');
    assertFalse(config.isDecreaseRelative, 'decrease should be absolute');
  }

  function _publish(string memory updateType, address market, bytes memory newValue) internal {
    vm.prank(MiscPlasma.LLAMARISK_RISK_ORACLE_ROUTER);
    IRiskOracle(MiscPlasma.LLAMARISK_RISK_ORACLE).publishRiskParameterUpdate(
      'e2e-test',
      newValue,
      updateType,
      market,
      bytes('')
    );
  }
}
