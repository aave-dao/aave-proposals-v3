---
title: "rsETH Incident: WETH Deficit Coverage on Aave V3 Ethereum Core"
author: "Aave Labs"
discussions: "https://governance.aave.com/t/rseth-incident-report-april-20-2026/24580"
---

## Incident Recap

In April 2026, the rsETH exploit left the attacker's positions on Aave V3 backed by unbacked rsETH. Emergency actions froze rsETH and wrsETH on every market and set their LTV to 0. A follow-up AIP liquidated the attacker positions, which created bad debt that the Pool recorded as reserve deficit:

| Network       | Asset  | Deficit        |
| ------------- | ------ | -------------- |
| Ethereum Core | WETH   | 52,964.44 WETH |
| Arbitrum      | WETH   | 29,835.19 WETH |
| Arbitrum      | wstETH | 821.26 wstETH  |

On Ethereum, the same AIP raised the Umbrella WETH deficit offset from 77 WETH to 53,041.44 WETH, so that the deficit would not slash stkwaEthWETH stakers. It also granted Umbrella `DEFAULT_ADMIN_ROLE` to the Recovery Guardian Safe (`0x53cb4BB8F61fa45405dC75F476FaDAd801e653D9`) to cover the deficit. None of the deficit has been covered so far.

This payload covers the Ethereum Core WETH deficit. Arbitrum is handled separately.

## Coverage Plan

The Recovery Guardian Safe first receives aWETH, at least as much as the WETH deficit, and holds it until execution. It then executes this payload through a single `DELEGATECALL` transaction. In one transaction, the payload covers the full WETH deficit with that aWETH, puts the Umbrella WETH deficit offset back to its pre-incident value and gives up the Recovery Guardian's Umbrella roles. No AIP is needed.

## Specification

The payload `execute()` function, run in the Recovery Guardian Safe context:

1. Reverts unless it runs at the Recovery Guardian address, and reverts if the WETH reserve has no deficit.
2. Reads the WETH deficit `D` from `Pool.getReserveDeficit(WETH)`.
3. Grants itself `COVERAGE_MANAGER_ROLE` on Umbrella.
4. Approves `D` aWETH to Umbrella and calls `Umbrella.coverDeficitOffset(WETH, D)`, which pulls the aWETH and calls `Pool.eliminateReserveDeficit`. Reverts if any WETH deficit remains.
5. Calls `Umbrella.setDeficitOffset(WETH, 77 WETH)` to restore the pre-incident offset.
6. Renounces `COVERAGE_MANAGER_ROLE` and `DEFAULT_ADMIN_ROLE` on Umbrella.

The payload only uses aWETH: it never wraps ETH or supplies to the Pool, and any aWETH above `D` stays with the Safe. Umbrella spends the whole aWETH allowance, so none is left. The payload has no storage and only reads constants, so the Safe's own storage (owners, threshold, modules, guard, fallback handler) is not touched. After execution, the Governance Executor Lvl1 remains the only Umbrella admin. The rsETH freeze, the Arbitrum deficits and the Arbitrum Recovery Guardian permissions are out of scope.

## References

- Implementation: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261208_AaveV3Ethereum_RsETHIncidentDeficitCoverage/AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261208_AaveV3Ethereum_RsETHIncidentDeficitCoverage/AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.t.sol)
- [Discussion](https://governance.aave.com/t/rseth-incident-report-april-20-2026/24580)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
