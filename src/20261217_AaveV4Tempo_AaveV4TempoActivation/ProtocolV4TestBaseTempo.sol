// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {ISpoke, IHub, ITokenizationSpoke, ISpokeConfigurator, PositionManagers} from 'aave-address-book/AaveV4.sol';
import {ProtocolV4TestBase} from 'aave-helpers/src/ProtocolV4TestBase.sol';

import {AaveV4Tempo, AaveV4TempoGetters} from './AaveV4Tempo.sol';

/// @title ProtocolV4TestBaseTempo
/// @notice Tempo binding of the chain-agnostic ProtocolV4TestBase, local to this proposal until
///         aave-helpers ships it.
contract ProtocolV4TestBaseTempo is ProtocolV4TestBase {
  uint256 internal constant TEMPO_CHAIN_ID = 4217;
  uint256 internal constant TEMPO_MAX_TX_GAS = 30_000_000;

  /// @dev TIP-20 tokens are precompiles at 0x20C0 followed by ten zero bytes and an 8 byte id.
  uint96 internal constant TIP20_ADDRESS_PREFIX = 0x20C000000000000000000000;
  uint256 internal constant TIP20_TOTAL_SUPPLY_SLOT = 8;
  uint256 internal constant TIP20_BALANCES_SLOT = 9;

  function _getHubs() internal view virtual override returns (IHub[] memory) {
    return AaveV4TempoGetters.getAllHubs();
  }

  function _getSpokes() internal view virtual override returns (ISpoke[] memory) {
    return AaveV4TempoGetters.getAllSpokes();
  }

  function _getTokenizationSpokes()
    internal
    view
    virtual
    override
    returns (ITokenizationSpoke[] memory)
  {
    return AaveV4TempoGetters.getAllTokenizationSpokes();
  }

  function _getPositionManagers() internal view virtual override returns (PositionManagers memory) {
    return AaveV4TempoGetters.getPositionManagers();
  }

  function _accessManager() internal view virtual override returns (address) {
    return address(AaveV4Tempo.ACCESS_MANAGER);
  }

  function _spokeConfigurator() internal view virtual override returns (ISpokeConfigurator) {
    return AaveV4Tempo.SPOKE_CONFIGURATOR;
  }

  function _getMaxPayloadGas() internal view virtual override returns (uint256) {
    if (block.chainid == TEMPO_CHAIN_ID) return TEMPO_MAX_TX_GAS;
    return super._getMaxPayloadGas();
  }

  /// @dev `deal` finds no balance slot on a TIP-20 precompile, so the balance and the total supply
  ///      are written at their fixed slots.
  function _patchedDeal(
    address asset,
    address user,
    uint256 amount
  ) internal virtual override returns (bool) {
    if (block.chainid != TEMPO_CHAIN_ID || uint96(uint160(asset) >> 64) != TIP20_ADDRESS_PREFIX) {
      return super._patchedDeal({asset: asset, user: user, amount: amount});
    }
    bytes32 balanceSlot = keccak256(abi.encode(user, TIP20_BALANCES_SLOT));
    bytes32 totalSupplySlot = bytes32(TIP20_TOTAL_SUPPLY_SLOT);
    uint256 balance = uint256(vm.load(asset, balanceSlot));
    uint256 totalSupply = uint256(vm.load(asset, totalSupplySlot));
    vm.store({target: asset, slot: balanceSlot, value: bytes32(amount)});
    vm.store({
      target: asset,
      slot: totalSupplySlot,
      value: bytes32(totalSupply - balance + amount)
    });
    return true;
  }
}
