---
title: "Maintenance: Raise Vote Result Gas Limit on Avalanche and Polygon Voting Machines"
author: "Aave Labs"
discussions: "https://governance.aave.com/t/TODO"
---

## Simple Summary

This proposal raises the gas limit that the Avalanche and Polygon Voting Machines request for delivering vote results to Ethereum, from 250,000 to 600,000.

## Motivation

When voting ends on Avalanche or Polygon, the Voting Machine sends the result to Ethereum through a.DI. The CCIP, LayerZero and Hyperlane adapters ask their bridge for the Voting Machine's gas limit as execution gas on Ethereum (the Polygon native adapter takes no gas limit). These adapters add no base gas of their own (`BASE_GAS_LIMIT` is 0), so the Voting Machine's value is the entire budget.

On Ethereum, the a.DI CrossChainController confirms the result once per bridge. When enough confirmations arrive, it delivers the result to the Voting Portal, which calls `queueProposal` on Governance. Under the current gas schedule, both steps fit in 250,000 gas. The Amsterdam upgrade (EIP-8037/8038) raises the cost of creating and accessing state. Measured on an Ethereum mainnet fork with the Amsterdam rules:

| Step on Ethereum                                                | Gas needed (current) | Gas needed (Amsterdam) |
| --------------------------------------------------------------- | -------------------- | ---------------------- |
| First confirmation                                              | 72,888               | 252,122                |
| Second confirmation, delivery to Voting Portal, `queueProposal` | 196,000              | 484,000                |

After Amsterdam, 250,000 gas is not enough for either step, so every vote result would have to be re-executed by hand on the bridges.

The new limit of 600,000 covers the 484,000 needed, with margin. Limits between 390,500 and 483,999 must be avoided: there the last confirmation is recorded, but the delivery to the Voting Portal runs out of gas, and someone has to call `deliverEnvelope` by hand.

## Specification

The payload on each network calls `updateGasLimit` on the Voting Machine, executed by that network's Executor Lvl 1, which owns the contract.

| Network   | Voting Machine                                                                                                           | Current gas limit | New gas limit |
| --------- | ------------------------------------------------------------------------------------------------------------------------ | ----------------- | ------------- |
| Avalanche | [0x4D1863d22D0ED8579f8999388BCC833CB057C2d6](https://snowtrace.io/address/0x4D1863d22D0ED8579f8999388BCC833CB057C2d6)    | 250,000           | 600,000       |
| Polygon   | [0x44c8b753229006A8047A05b90379A7e92185E97C](https://polygonscan.com/address/0x44c8b753229006A8047A05b90379A7e92185E97C) | 250,000           | 600,000       |

The Voting Machine reads the gas limit when it sends a result, so results sent before execution keep the 250,000 limit.

## References

- Implementation: [AaveV3Polygon](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261214_Multi_MaintenanceRaiseVoteResultGasLimit/AaveV3Polygon_MaintenanceRaiseVoteResultGasLimit_20261214.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261214_Multi_MaintenanceRaiseVoteResultGasLimit/AaveV3Avalanche_MaintenanceRaiseVoteResultGasLimit_20261214.sol)
- Tests: [AaveV3Polygon](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261214_Multi_MaintenanceRaiseVoteResultGasLimit/AaveV3Polygon_MaintenanceRaiseVoteResultGasLimit_20261214.t.sol), [AaveV3Avalanche](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261214_Multi_MaintenanceRaiseVoteResultGasLimit/AaveV3Avalanche_MaintenanceRaiseVoteResultGasLimit_20261214.t.sol)
- Snapshot: Direct-to-AIP
- [Discussion](https://governance.aave.com/t/TODO)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
