// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IERC20} from 'openzeppelin-contracts/contracts/token/ERC20/IERC20.sol';
import {IAccessControl} from 'openzeppelin-contracts/contracts/access/IAccessControl.sol';
import {SafeCast} from 'openzeppelin-contracts/contracts/utils/math/SafeCast.sol';
import {ProxyAdmin} from 'openzeppelin-contracts/contracts/proxy/transparent/ProxyAdmin.sol';
import {ITransparentUpgradeableProxy} from 'openzeppelin-contracts/contracts/proxy/transparent/TransparentUpgradeableProxy.sol';
import {AaveV3Ethereum} from 'aave-address-book/AaveV3Ethereum.sol';
import {GhoEthereum} from 'aave-address-book/GhoEthereum.sol';
import {GovernanceV3Ethereum} from 'aave-address-book/GovernanceV3Ethereum.sol';
import {MiscEthereum} from 'aave-address-book/MiscEthereum.sol';
import {IProposalGenericExecutor} from 'aave-helpers/src/interfaces/IProposalGenericExecutor.sol';
import {IsGho, IsGhoLegacy, IsGhoStoragePatch} from 'src/interfaces/IsGho.sol';
import {IsGhoSteward} from 'src/interfaces/IsGhoSteward.sol';

/**
 * @title sGHO Upgrade
 * @author Aave Labs
 * - Snapshot: https://snapshot.org/#/aavedao.eth/proposal/0xb1d38e7e1ba56f867badf45154f949d3366c86f7043931482af944d2779168a6
 * - Discussion: https://governance.aave.com/t/arfc-launch-sgho-cross-chain/25217
 */
contract AaveV3Ethereum_SGhoUpgrade_20261216 is IProposalGenericExecutor {
  // https://etherscan.io/address/0xD98304aED26cA9A22a8a83D12249d34f76cB2Ea6
  address public constant SGHO_STORAGE_PATCH_IMPL = 0xD98304aED26cA9A22a8a83D12249d34f76cB2Ea6;

  // https://etherscan.io/address/0xC4919359Bcd362A27139a09CEd131792575665de
  address public constant SGHO_IMPL = 0xC4919359Bcd362A27139a09CEd131792575665de;

  // https://etherscan.io/address/0x176ebFADB01f6242cE7DA1A852846A8d34FEc0C2
  address public constant NEW_SGHO_STEWARD = 0x176ebFADB01f6242cE7DA1A852846A8d34FEc0C2;

  // https://etherscan.io/address/0xc15700631020eba02317964550365b95a9a28adb
  address public constant SGHO_PROXY_ADMIN = 0xc15700631020Eba02317964550365B95a9a28aDb;

  uint16 public constant TARGET_RATE = 4_40;

  function execute() external {
    IAccessControl sghoAccessControl = IAccessControl(GhoEthereum.SGHO);
    IAccessControl stewardAccessControl = IAccessControl(NEW_SGHO_STEWARD);

    // Checkpoint the yield index in this block, which the storage patch requires
    sghoAccessControl.grantRole(
      IsGho(GhoEthereum.SGHO).YIELD_MANAGER_ROLE(),
      GovernanceV3Ethereum.EXECUTOR_LVL_1
    );
    IsGhoLegacy(GhoEthereum.SGHO).setTargetRate(IsGho(GhoEthereum.SGHO).targetRate());

    ProxyAdmin(SGHO_PROXY_ADMIN).upgradeAndCall(
      ITransparentUpgradeableProxy(GhoEthereum.SGHO),
      SGHO_STORAGE_PATCH_IMPL,
      abi.encodeCall(IsGhoStoragePatch.initialize, ())
    );
    ProxyAdmin(SGHO_PROXY_ADMIN).upgradeAndCall(
      ITransparentUpgradeableProxy(GhoEthereum.SGHO),
      SGHO_IMPL,
      ''
    );

    IsGho(GhoEthereum.SGHO).setTargetRate(TARGET_RATE, SafeCast.toUint40(block.timestamp));

    sghoAccessControl.revokeRole(
      IsGho(GhoEthereum.SGHO).YIELD_MANAGER_ROLE(),
      GovernanceV3Ethereum.EXECUTOR_LVL_1
    );
    sghoAccessControl.revokeRole(
      IsGho(GhoEthereum.SGHO).YIELD_MANAGER_ROLE(),
      GhoEthereum.SGHO_STEWARD
    );
    sghoAccessControl.grantRole(IsGho(GhoEthereum.SGHO).YIELD_MANAGER_ROLE(), NEW_SGHO_STEWARD);
    sghoAccessControl.grantRole(IsGho(GhoEthereum.SGHO).RATE_CANCELLER_ROLE(), NEW_SGHO_STEWARD);
    sghoAccessControl.grantRole(
      IsGho(GhoEthereum.SGHO).RATE_CANCELLER_ROLE(),
      MiscEthereum.PROTOCOL_GUARDIAN
    );

    IAccessControl(address(AaveV3Ethereum.COLLECTOR)).grantRole(
      AaveV3Ethereum.COLLECTOR.FUNDS_ADMIN_ROLE(),
      NEW_SGHO_STEWARD
    );

    stewardAccessControl.grantRole(
      IsGhoSteward(NEW_SGHO_STEWARD).RATE_MANAGER_ROLE(),
      GhoEthereum.RISK_COUNCIL
    );
    stewardAccessControl.grantRole(
      IsGhoSteward(NEW_SGHO_STEWARD).SUPPLY_CAP_MANAGER_ROLE(),
      GhoEthereum.RISK_COUNCIL
    );
    stewardAccessControl.grantRole(
      IsGhoSteward(NEW_SGHO_STEWARD).FUNDING_MANAGER_ROLE(),
      GhoEthereum.RISK_COUNCIL
    );

    AaveV3Ethereum.COLLECTOR.approve(IERC20(GhoEthereum.GHO_TOKEN), MiscEthereum.AFC_SAFE, 0);
  }
}
