// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IAaveV4ConfigEngine as IConfigEngine, IHub} from 'aave-address-book/AaveV4.sol';
import {EngineFlags} from 'aave-v4/config-engine/libraries/EngineFlags.sol';
import {IAccessManaged} from 'aave-v4/dependencies/openzeppelin/IAccessManaged.sol';
import {IRiskStewardV4} from 'src/interfaces/IRiskStewardV4.sol';

import {AaveV4TempoActivationTestBase} from './AaveV4TempoActivationTestBase.sol';

/**
 * @dev The Tempo risk steward: unusable before the payload, bounded for the Risk Council after it.
 * forge-config: default.networks.network = "tempo"
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261217_AaveV4Tempo_AaveV4TempoActivation/AaveV4TempoRiskSteward.t.sol -vv
 */
contract AaveV4TempoRiskSteward_Test is AaveV4TempoActivationTestBase {
  /// @dev OUSD caps on the Main Spoke, in whole tokens.
  uint256 internal constant ADD_CAP = 25_000_000;
  uint256 internal constant DRAW_CAP = 22_500_000;

  function test_riskCouncilCannotUpdateCapsBeforeActivation() public {
    vm.expectRevert(
      abi.encodeWithSelector(
        IAccessManaged.AccessManagedUnauthorized.selector,
        address(RISK_STEWARD)
      ),
      address(HUB_CONFIGURATOR)
    );
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(_capsUpdate({addCap: 2 * ADD_CAP, drawCap: 2 * DRAW_CAP}));
  }

  /// @dev The steward lets a cap move by 100% of its value per update.
  function test_riskCouncilCanUpdateCapsWithinBounds() public activated {
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(_capsUpdate({addCap: 2 * ADD_CAP, drawCap: 2 * DRAW_CAP}));

    IHub.SpokeConfig memory config = HUB.getSpokeConfig(OUSD_ID, address(SPOKE));
    assertEq(config.addCap, 2 * ADD_CAP, 'add cap');
    assertEq(config.drawCap, 2 * DRAW_CAP, 'draw cap');
    assertEq(config.riskPremiumThreshold, 1100_00, 'risk premium threshold');
    assertTrue(config.active, 'active');
    assertFalse(config.halted, 'halted');

    IRiskStewardV4.HubSpokeAssetDebounce memory debounce = RISK_STEWARD.getHubSpokeAssetDebounce({
      hub: address(HUB),
      spoke: address(SPOKE),
      asset: OUSD
    });
    assertEq(debounce.addCap, block.timestamp, 'add cap debounce');
    assertEq(debounce.drawCap, block.timestamp, 'draw cap debounce');
  }

  function test_riskCouncilCannotUpdateCapsOutOfBounds() public activated {
    IConfigEngine.SpokeConfigUpdate[] memory aboveAddCapBound = _capsUpdate({
      addCap: 2 * ADD_CAP + 1,
      drawCap: EngineFlags.KEEP_CURRENT
    });
    vm.expectRevert(IRiskStewardV4.UpdateNotInRange.selector, address(RISK_STEWARD));
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(aboveAddCapBound);

    IConfigEngine.SpokeConfigUpdate[] memory aboveDrawCapBound = _capsUpdate({
      addCap: EngineFlags.KEEP_CURRENT,
      drawCap: 2 * DRAW_CAP + 1
    });
    vm.expectRevert(IRiskStewardV4.UpdateNotInRange.selector, address(RISK_STEWARD));
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(aboveDrawCapBound);

    IHub.SpokeConfig memory config = HUB.getSpokeConfig(OUSD_ID, address(SPOKE));
    assertEq(config.addCap, ADD_CAP, 'add cap');
    assertEq(config.drawCap, DRAW_CAP, 'draw cap');
  }

  function test_riskCouncilCannotUpdateCapsBeforeCooldown() public activated {
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(_capsUpdate({addCap: 2 * ADD_CAP, drawCap: 2 * DRAW_CAP}));

    skip(36 hours - 1);
    IConfigEngine.SpokeConfigUpdate[] memory update = _capsUpdate({
      addCap: 3 * ADD_CAP,
      drawCap: EngineFlags.KEEP_CURRENT
    });
    vm.expectRevert(IRiskStewardV4.DebounceNotRespected.selector, address(RISK_STEWARD));
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(update);

    skip(1);
    vm.prank(RISK_COUNCIL);
    RISK_STEWARD.updateHubSpokeCaps(update);
    assertEq(HUB.getSpokeConfig(OUSD_ID, address(SPOKE)).addCap, 3 * ADD_CAP, 'add cap');
  }

  function test_onlyRiskCouncilCanUpdateCaps() public activated {
    IConfigEngine.SpokeConfigUpdate[] memory update = _capsUpdate({
      addCap: 2 * ADD_CAP,
      drawCap: 2 * DRAW_CAP
    });
    address[3] memory others = [SECURITY_COUNCIL, EXECUTOR, DEPLOYER];
    for (uint256 i; i < others.length; ++i) {
      vm.expectRevert(address(RISK_STEWARD));
      vm.prank(others[i]);
      RISK_STEWARD.updateHubSpokeCaps(update);
    }
  }

  function _capsUpdate(
    uint256 addCap,
    uint256 drawCap
  ) internal pure returns (IConfigEngine.SpokeConfigUpdate[] memory updates) {
    updates = new IConfigEngine.SpokeConfigUpdate[](1);
    updates[0] = IConfigEngine.SpokeConfigUpdate({
      hubConfigurator: HUB_CONFIGURATOR,
      hub: address(HUB),
      underlying: OUSD,
      spoke: address(SPOKE),
      addCap: addCap,
      drawCap: drawCap,
      riskPremiumThreshold: EngineFlags.KEEP_CURRENT,
      active: EngineFlags.KEEP_CURRENT,
      halted: EngineFlags.KEEP_CURRENT
    });
  }
}
