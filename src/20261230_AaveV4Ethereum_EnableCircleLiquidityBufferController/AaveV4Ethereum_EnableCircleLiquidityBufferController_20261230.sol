// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import {AaveV4Ethereum, AaveV4EthereumHubs, AaveV4EthereumAssets} from 'aave-address-book/AaveV4Ethereum.sol';
import {MiscEthereum} from 'aave-address-book/MiscEthereum.sol';
import {AaveV4PayloadEthereum} from 'aave-helpers/src/v4-config-engine/AaveV4PayloadEthereum.sol';
import {IAaveV4ConfigEngine as IConfigEngine} from 'aave-address-book/AaveV4.sol';
import {EngineFlags} from 'aave-v4/config-engine/libraries/EngineFlags.sol';
import {IAssetInterestRateStrategy} from 'aave-v4/hub/interfaces/IAssetInterestRateStrategy.sol';
import {ILiquidityBufferController} from 'src/interfaces/ILiquidityBufferController.sol';

/**
 * @title Enable Circle Liquidity Buffer Controller
 * @author @TokenLogic
 * - Snapshot: TODO
 * - Discussion: https://governance.aave.com/t/arfc-enable-liquiditybuffercontroller-sweeps-via-circle-gateway-on-aave-v4-ethereum-core-hub/26469
 */
contract AaveV4Ethereum_EnableCircleLiquidityBufferController_20261230 is AaveV4PayloadEthereum {
  // TODO: LiquidityBufferController proxy, initialized with admin = Executor and the ARFC parameters
  address public constant LIQUIDITY_BUFFER_CONTROLLER = address(0);

  // TODO: TokenLogic keeper address
  address public constant TOKENLOGIC_KEEPER = address(0);

  function hubAssetConfigUpdates()
    public
    pure
    override
    returns (IConfigEngine.AssetConfigUpdate[] memory)
  {
    IConfigEngine.AssetConfigUpdate[] memory items = new IConfigEngine.AssetConfigUpdate[](1);
    items[0] = IConfigEngine.AssetConfigUpdate({
      hubConfigurator: AaveV4Ethereum.HUB_CONFIGURATOR,
      hub: address(AaveV4EthereumHubs.CORE_HUB),
      underlying: AaveV4EthereumAssets.USDC_UNDERLYING,
      liquidityFee: EngineFlags.KEEP_CURRENT,
      feeReceiver: EngineFlags.KEEP_CURRENT_ADDRESS,
      irStrategy: EngineFlags.KEEP_CURRENT_ADDRESS,
      irData: IAssetInterestRateStrategy.InterestRateData({
        optimalUsageRatio: EngineFlags.KEEP_CURRENT_UINT16,
        baseDrawnRate: EngineFlags.KEEP_CURRENT_UINT32,
        rateGrowthBeforeOptimal: EngineFlags.KEEP_CURRENT_UINT32,
        rateGrowthAfterOptimal: EngineFlags.KEEP_CURRENT_UINT32
      }),
      reinvestmentController: LIQUIDITY_BUFFER_CONTROLLER
    });
    return items;
  }

  function _postExecute() internal override {
    ILiquidityBufferController controller = ILiquidityBufferController(LIQUIDITY_BUFFER_CONTROLLER);
    bytes32 keeperRole = controller.KEEPER_ROLE();

    controller.grantRole(controller.PAUSER_ROLE(), MiscEthereum.PROTOCOL_GUARDIAN);
    controller.grantRole(keeperRole, TOKENLOGIC_KEEPER);

    // initialize() grants KEEPER_ROLE to the admin; only the keepers should hold it
    controller.revokeRole(keeperRole, address(this));
  }
}
