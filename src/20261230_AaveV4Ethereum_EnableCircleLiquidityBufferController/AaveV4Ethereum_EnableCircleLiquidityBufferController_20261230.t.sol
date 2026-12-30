// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/src/GovV3Helpers.sol';
import {AaveV4EthereumHubs, AaveV4EthereumAssets} from 'aave-address-book/AaveV4Ethereum.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {MiscEthereum} from 'aave-address-book/MiscEthereum.sol';
import {IHub} from 'aave-v4/hub/interfaces/IHub.sol';
import {ProtocolV4TestBaseEthereum} from 'aave-helpers/src/v4-protocol-test/ProtocolV4TestBaseEthereum.sol';

import {ILiquidityBufferController} from 'src/interfaces/ILiquidityBufferController.sol';
import {AaveV4Ethereum_EnableCircleLiquidityBufferController_20261230} from './AaveV4Ethereum_EnableCircleLiquidityBufferController_20261230.sol';

interface IProxyAdminOwnable {
  function owner() external view returns (address);
}

/**
 * @dev Test for AaveV4Ethereum_EnableCircleLiquidityBufferController_20261230
 * command: FOUNDRY_PROFILE=test forge test --match-path=src/20261230_AaveV4Ethereum_EnableCircleLiquidityBufferController/AaveV4Ethereum_EnableCircleLiquidityBufferController_20261230.t.sol -vv
 */
contract AaveV4Ethereum_EnableCircleLiquidityBufferController_20261230_Test is
  ProtocolV4TestBaseEthereum
{
  // ERC-1967 admin slot: bytes32(uint256(keccak256('eip1967.proxy.admin')) - 1)
  bytes32 internal constant ADMIN_SLOT =
    0xb53127684a568b3173ae13b9f8a6016e243e63b6e8ee1178d6a717850b5d6103;

  // ARFC on-chain parameters
  uint256 internal constant LIQUID_BUFFER_BPS = 900;
  uint256 internal constant EXPOSURE_CAP_BPS = 2500;
  uint256 internal constant EXPOSURE_CAP_ABS = 10_000_000e6;
  uint256 internal constant SWEEP_MIN_DELAY = 1 days;
  uint256 internal constant MAX_FEE = 2e6;

  AaveV4Ethereum_EnableCircleLiquidityBufferController_20261230 internal proposal;
  IHub internal hub;
  ILiquidityBufferController internal controller;
  uint256 internal assetId;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26744229);

    proposal = new AaveV4Ethereum_EnableCircleLiquidityBufferController_20261230();
    hub = IHub(address(AaveV4EthereumHubs.CORE_HUB));
    controller = ILiquidityBufferController(proposal.LIQUIDITY_BUFFER_CONTROLLER());
    assetId = hub.getAssetId(AaveV4EthereumAssets.USDC_UNDERLYING);
  }

  /**
   * @dev executes the generic test suite including e2e and config snapshots
   * forge-config: default.isolate = true
   */
  function test_defaultProposalExecution() public {
    defaultTest('AaveV4Ethereum_EnableCircleLiquidityBufferController_20261230', address(proposal));
  }

  function test_hubUsdcConfig() public {
    IHub.AssetConfig memory configBefore = hub.getAssetConfig(assetId);
    assertEq(configBefore.reinvestmentController, address(0));
    assertEq(hub.getAssetSwept(assetId), 0);

    GovV3Helpers.executePayload(vm, address(proposal));

    IHub.AssetConfig memory configAfter = hub.getAssetConfig(assetId);
    assertEq(configAfter.reinvestmentController, address(controller));
    assertEq(configAfter.feeReceiver, configBefore.feeReceiver);
    assertEq(configAfter.liquidityFee, configBefore.liquidityFee);
    assertEq(configAfter.irStrategy, configBefore.irStrategy);
  }

  function test_controllerWiring() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    assertEq(controller.HUB(), address(hub));
    assertEq(controller.USDC(), AaveV4EthereumAssets.USDC_UNDERLYING);
    assertEq(controller.ASSET_ID(), assetId);
    assertFalse(controller.paused());
    assertEq(controller.getSweptAmount(), 0);
  }

  function test_controllerParameters() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    assertEq(controller.getLiquidBufferBps(), LIQUID_BUFFER_BPS);
    assertEq(controller.getExposureCapBps(), EXPOSURE_CAP_BPS);
    assertEq(controller.getExposureCapAbs(), EXPOSURE_CAP_ABS);
    assertEq(controller.getSweepMinDelay(), SWEEP_MIN_DELAY);
    assertEq(controller.getMaxFee(), MAX_FEE);
  }

  function test_controllerRoles() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    address executor = GovernanceV3Ethereum.EXECUTOR_LVL_1;
    bytes32 adminRole = controller.DEFAULT_ADMIN_ROLE();
    bytes32 keeperRole = controller.KEEPER_ROLE();
    bytes32 pauserRole = controller.PAUSER_ROLE();

    assertTrue(controller.hasRole(adminRole, executor));
    assertTrue(controller.hasRole(pauserRole, executor));
    assertFalse(controller.hasRole(keeperRole, executor));

    assertTrue(controller.hasRole(pauserRole, MiscEthereum.PROTOCOL_GUARDIAN));

    assertTrue(controller.hasRole(keeperRole, proposal.TOKENLOGIC_KEEPER()));
  }

  function test_controllerProxyAdmin() public view {
    address proxyAdmin = address(uint160(uint256(vm.load(address(controller), ADMIN_SLOT))));
    assertEq(IProxyAdminOwnable(proxyAdmin).owner(), GovernanceV3Ethereum.EXECUTOR_LVL_1);
  }

  function test_controllerCanSweepAfterExecution() public {
    GovV3Helpers.executePayload(vm, address(proposal));

    uint256 excess = controller.getSweepableExcess();
    vm.skip(excess == 0);

    vm.prank(proposal.TOKENLOGIC_KEEPER());
    controller.sweepExcess(excess);

    assertEq(hub.getAssetSwept(assetId), excess);
    assertEq(controller.getSweptAmount(), excess);
  }
}
