// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {AaveV3XLayer, AaveV3XLayerAssets} from 'aave-address-book/AaveV3XLayer.sol';
import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';

import 'forge-std/Test.sol';
import {ProtocolV3TestBase} from 'aave-helpers/src/ProtocolV3TestBase.sol';
import {AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers_20261217} from './AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers_20261217.sol';

/**
 * @dev Flash loan receiver that repays principal plus premium and records the premium charged.
 */
contract PremiumRecordingReceiver {
  uint256 public lastPremium;

  function executeOperation(
    address[] calldata assets,
    uint256[] calldata amounts,
    uint256[] calldata premiums,
    address,
    bytes calldata
  ) external returns (bool) {
    lastPremium = premiums[0];
    IERC20(assets[0]).approve(msg.sender, amounts[0] + premiums[0]);
    return true;
  }
}

/**
 * @dev Test for AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers_20261217
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261217_AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers/AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers_20261217.t.sol -vv
 */
contract AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers_20261217_Test is
  ProtocolV3TestBase
{
  AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers_20261217 internal proposal;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('xlayer'), 78766142);
    proposal = new AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers_20261217();
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest(
      'AaveV3XLayer_AddAdditionalXLayerContractToFlashBorrowers_20261217',
      AaveV3XLayer.POOL,
      address(proposal)
    );
  }

  /**
   * @dev checks whether reserve configurations changed or stayed unchanged as expected
   */
  function test_reserveConfigChanges() public {
    address[] memory updatedAssets = new address[](0);

    reserveConfigChangesTest(AaveV3XLayer.POOL, address(proposal), updatedAssets);
  }

  function test_isFlashBorrower() external {
    assertEq(
      AaveV3XLayer.ACL_MANAGER.isFlashBorrower(proposal.MARGIN_TRADING()),
      false,
      'margin trading contract should not be a flash borrower before execution'
    );
    assertEq(
      AaveV3XLayer.ACL_MANAGER.isFlashBorrower(proposal.LOOP_TOOL()),
      false,
      'loop tool contract should not be a flash borrower before execution'
    );

    GovV3Helpers.executePayload(vm, address(proposal));
    assertEq(
      AaveV3XLayer.ACL_MANAGER.isFlashBorrower(proposal.MARGIN_TRADING()),
      true,
      'margin trading contract should be whitelisted as flash borrower'
    );
    assertEq(
      AaveV3XLayer.ACL_MANAGER.isFlashBorrower(proposal.LOOP_TOOL()),
      true,
      'loop tool contract should be whitelisted as flash borrower'
    );
  }

  function test_flashLoanPremium() public {
    uint256 amount = 1_000e6;
    uint256 expectedPremium = (amount * AaveV3XLayer.POOL.FLASHLOAN_PREMIUM_TOTAL()) / 100_00;
    assertGt(expectedPremium, 0, 'flash loan premium is zero');

    assertEq(
      _premiumPaidBy(proposal.MARGIN_TRADING(), amount),
      expectedPremium,
      'margin trading premium before'
    );
    assertEq(
      _premiumPaidBy(proposal.LOOP_TOOL(), amount),
      expectedPremium,
      'loop tool premium before'
    );

    GovV3Helpers.executePayload(vm, address(proposal));

    assertEq(_premiumPaidBy(proposal.MARGIN_TRADING(), amount), 0, 'margin trading premium after');
    assertEq(_premiumPaidBy(proposal.LOOP_TOOL(), amount), 0, 'loop tool premium after');
  }

  function _premiumPaidBy(address initiator, uint256 amount) internal returns (uint256) {
    PremiumRecordingReceiver receiver = new PremiumRecordingReceiver();
    address asset = AaveV3XLayerAssets.USDT_UNDERLYING;
    deal(asset, address(receiver), amount);

    address[] memory assets = new address[](1);
    assets[0] = asset;
    uint256[] memory amounts = new uint256[](1);
    amounts[0] = amount;
    uint256[] memory modes = new uint256[](1);

    vm.prank(initiator);
    AaveV3XLayer.POOL.flashLoan(address(receiver), assets, amounts, modes, initiator, '', 0);

    return receiver.lastPremium();
  }
}
