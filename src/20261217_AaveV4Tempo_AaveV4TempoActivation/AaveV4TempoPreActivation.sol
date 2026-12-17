// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Vm} from 'forge-std/Vm.sol';
import {IOwnable} from 'aave-address-book/common/IOwnable.sol';
import {IPoolAddressesProvider, IACLManager} from 'aave-address-book/Misc.sol';
import {IAccessManagerEnumerable} from 'aave-address-book/AaveV4.sol';
import {Roles} from 'aave-v4/deployments/utils/libraries/Roles.sol';
import {IOwnable2Step} from 'src/interfaces/IOwnable2Step.sol';

import {AaveV4Tempo, AaveV4TempoHubs, AaveV4TempoSpokes, AaveV4TempoTokenizationSpokes, AaveV4TempoPositionManagers} from './AaveV4Tempo.sol';
import {MiscTempo} from './MiscTempo.sol';

/**
 * @title AaveV4TempoPreActivation
 * @notice Replays the two steps that precede the activation payload: the deployer's relinquish run
 * (aave-v4 `AaveV4RelinquishTempo`) and the Security Council Safe setup batch (aave-v4
 * `scripts/markets/tempo/docs/safe-1-setup.json`). Each call is skipped when the fork already shows
 * its effect, so the tests run unchanged on a fork taken after the real transactions.
 */
library AaveV4TempoPreActivation {
  struct Call {
    address to;
    bytes data;
  }

  Vm private constant vm = Vm(address(uint160(uint256(keccak256('hevm cheat code')))));

  address internal constant DEPLOYER = 0x26D595DdDbAd81Bf976eF6f24686a12A800b141F;
  address internal constant SECURITY_COUNCIL = MiscTempo.V4_SECURITY_COUNCIL;
  address internal constant EXECUTOR = MiscTempo.V4_SECURITY_COUNCIL_EXECUTOR;

  bytes32 internal constant DEFAULT_ADMIN_ROLE = bytes32(0);
  bytes32 private constant ERC1967_ADMIN_SLOT =
    0xb53127684a568b3173ae13b9f8a6016e243e63b6e8ee1178d6a717850b5d6103;

  function replay() internal {
    relinquish();
    safeRound1();
  }

  /// @dev ProxyAdmins move in one step, the Ownable2Step contracts get the Security Council as
  /// pending owner, and the deployer's AccessManager admin role goes last.
  function relinquish() internal {
    address[4] memory admins = proxyAdmins();
    for (uint256 i; i < admins.length; ++i) {
      if (IOwnable(admins[i]).owner() != DEPLOYER) continue;
      vm.prank(DEPLOYER);
      IOwnable(admins[i]).transferOwnership(SECURITY_COUNCIL);
    }

    address[5] memory ownables = twoStepOwnables();
    for (uint256 i; i < ownables.length; ++i) {
      IOwnable2Step ownable = IOwnable2Step(ownables[i]);
      if (ownable.owner() != DEPLOYER || ownable.pendingOwner() == SECURITY_COUNCIL) continue;
      vm.prank(DEPLOYER);
      ownable.transferOwnership(SECURITY_COUNCIL);
    }

    _grant(Roles.HUB_CONFIGURATOR_ROLE, SECURITY_COUNCIL);
    _grant(Roles.HUB_FEE_MINTER_ROLE, SECURITY_COUNCIL);
    _grant(Roles.HUB_DEFICIT_ELIMINATOR_ROLE, SECURITY_COUNCIL);
    _grant(Roles.HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE, EXECUTOR);
    _revokeFromDeployer(Roles.HUB_CONFIGURATOR_DOMAIN_ADMIN_ROLE);
    _grant(Roles.SPOKE_CONFIGURATOR_ROLE, SECURITY_COUNCIL);
    _grant(Roles.SPOKE_USER_POSITION_UPDATER_ROLE, SECURITY_COUNCIL);
    _grant(Roles.SPOKE_CONFIGURATOR_DOMAIN_ADMIN_ROLE, EXECUTOR);
    _grant(Roles.SPOKE_CONFIGURATOR_DOMAIN_ADMIN_ROLE, SECURITY_COUNCIL);
    _revokeFromDeployer(Roles.SPOKE_CONFIGURATOR_DOMAIN_ADMIN_ROLE);
    _grant(Roles.ACCESS_MANAGER_ADMIN_ROLE, SECURITY_COUNCIL);
    _grant(Roles.ACCESS_MANAGER_ADMIN_ROLE, EXECUTOR);
    _revokeFromDeployer(Roles.ACCESS_MANAGER_ADMIN_ROLE);
  }

  function safeRound1() internal {
    Call[] memory calls = safeRound1Calls();
    for (uint256 i; i < calls.length; ++i) {
      if (_safeRound1CallDone(i, calls[i].to)) continue;
      vm.prank(SECURITY_COUNCIL);
      (bool success, ) = calls[i].to.call(calls[i].data);
      require(success, string.concat('SAFE_ROUND_1_CALL_FAILED: ', vm.toString(i)));
    }
  }

  /// @dev The (to, data) pairs of the Safe batch file, in its order.
  function safeRound1Calls() internal pure returns (Call[] memory calls) {
    IACLManager aclManager = MiscTempo.ACL_MANAGER;
    address[5] memory ownables = twoStepOwnables();
    calls = new Call[](8);
    calls[0] = Call({
      to: address(MiscTempo.POOL_ADDRESSES_PROVIDER),
      data: abi.encodeCall(IPoolAddressesProvider.setACLManager, (address(aclManager)))
    });
    calls[1] = Call({
      to: address(aclManager),
      data: abi.encodeCall(aclManager.addRiskAdmin, (SECURITY_COUNCIL))
    });
    calls[2] = Call({
      to: address(aclManager),
      data: abi.encodeCall(aclManager.grantRole, (DEFAULT_ADMIN_ROLE, EXECUTOR))
    });
    for (uint256 i; i < ownables.length; ++i) {
      calls[3 + i] = Call({
        to: ownables[i],
        data: abi.encodeCall(IOwnable2Step.acceptOwnership, ())
      });
    }
  }

  function proxyAdmins() internal view returns (address[4] memory admins) {
    address[4] memory proxies = [
      address(AaveV4TempoSpokes.TREASURY_SPOKE),
      address(AaveV4TempoHubs.CORE_HUB),
      address(AaveV4TempoSpokes.MAIN_SPOKE),
      address(AaveV4TempoTokenizationSpokes.CORE_OUSD_TOKENIZATION_SPOKE)
    ];
    for (uint256 i; i < proxies.length; ++i) {
      admins[i] = address(uint160(uint256(vm.load(proxies[i], ERC1967_ADMIN_SLOT))));
    }
  }

  function twoStepOwnables() internal pure returns (address[5] memory) {
    return [
      address(AaveV4TempoSpokes.TREASURY_SPOKE),
      address(AaveV4TempoPositionManagers.SIGNATURE_GATEWAY),
      address(AaveV4TempoPositionManagers.GIVER_POSITION_MANAGER),
      address(AaveV4TempoPositionManagers.TAKER_POSITION_MANAGER),
      address(AaveV4TempoPositionManagers.CONFIG_POSITION_MANAGER)
    ];
  }

  function _safeRound1CallDone(uint256 index, address to) private view returns (bool) {
    if (index == 0) {
      return MiscTempo.POOL_ADDRESSES_PROVIDER.getACLManager() == address(MiscTempo.ACL_MANAGER);
    }
    if (index == 1) return MiscTempo.ACL_MANAGER.isRiskAdmin(SECURITY_COUNCIL);
    if (index == 2) return MiscTempo.ACL_MANAGER.hasRole(DEFAULT_ADMIN_ROLE, EXECUTOR);
    return IOwnable2Step(to).owner() == SECURITY_COUNCIL;
  }

  function _grant(uint64 roleId, address account) private {
    IAccessManagerEnumerable accessManager = AaveV4Tempo.ACCESS_MANAGER;
    (bool isMember, ) = accessManager.hasRole(roleId, account);
    if (isMember) return;
    vm.prank(DEPLOYER);
    accessManager.grantRole({roleId: roleId, account: account, executionDelay: 0});
  }

  function _revokeFromDeployer(uint64 roleId) private {
    IAccessManagerEnumerable accessManager = AaveV4Tempo.ACCESS_MANAGER;
    (bool isMember, ) = accessManager.hasRole(roleId, DEPLOYER);
    if (!isMember) return;
    vm.prank(DEPLOYER);
    accessManager.revokeRole(roleId, DEPLOYER);
  }
}
