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

These payloads cover the Ethereum Core WETH deficit. Arbitrum is handled separately.

## Coverage Plan

The Recovery Guardian Safe first receives aWETH, at least the WETH deficit plus 1 gwei, and holds it until execution. It then executes two payloads, each through a single `DELEGATECALL` Safe transaction:

1. `AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208` covers 1 WETH of the deficit through Umbrella, to test the coverage flow with a small amount. The Recovery Guardian keeps its Umbrella admin role.
2. `AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208` covers the remaining deficit, puts the Umbrella WETH deficit offset back to its pre-incident value and gives up the Recovery Guardian's Umbrella roles.

No AIP is needed. The 1 gwei buffer covers aToken rounding: each aWETH transfer can cost the Safe 1 wei more than the amount covered.

## Specification

Both payloads revert unless they run at the Recovery Guardian address, and only use aWETH already held by the Safe: they never wrap ETH or supply to the Pool. Umbrella spends the whole aWETH allowance, so none is left. The payloads have no storage and only read constants, so the Safe's own storage (owners, threshold, modules, guard, fallback handler) is not touched.

**Trial payload** `execute()`:

1. Reads the WETH deficit `D`.
2. Grants itself `COVERAGE_MANAGER_ROLE` on Umbrella.
3. Approves 1 aWETH to Umbrella and calls `Umbrella.coverDeficitOffset(WETH, 1 WETH)`, which pulls the aWETH and calls `Pool.eliminateReserveDeficit`. Reverts unless the deficit is now `D - 1 WETH`. The deficit offset also decreases by 1 WETH.
4. Renounces `COVERAGE_MANAGER_ROLE` on Umbrella.

**Full coverage payload** `execute()`:

1. Reads the WETH deficit `D` and reverts if it is 0.
2. Grants itself `COVERAGE_MANAGER_ROLE` on Umbrella.
3. Approves `D` aWETH to Umbrella and calls `Umbrella.coverDeficitOffset(WETH, D)`. Reverts if any WETH deficit remains.
4. Calls `Umbrella.setDeficitOffset(WETH, 77 WETH)` to restore the pre-incident offset.
5. Renounces `COVERAGE_MANAGER_ROLE` and `DEFAULT_ADMIN_ROLE` on Umbrella.

Any aWETH left above the deficit stays with the Safe. After execution, the Governance Executor Lvl1 remains the only Umbrella admin. The rsETH freeze, the Arbitrum deficits and the Arbitrum Recovery Guardian permissions are out of scope.

## References

- Implementation: [AaveV3Ethereum Trial](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261208_AaveV3Ethereum_RsETHIncidentDeficitCoverage/AaveV3Ethereum_RsETHIncidentDeficitCoverageTrial_20261208.sol), [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261208_AaveV3Ethereum_RsETHIncidentDeficitCoverage/AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.sol)
- Tests: [AaveV3Ethereum](https://github.com/aave-dao/aave-proposals-v3/blob/main/src/20261208_AaveV3Ethereum_RsETHIncidentDeficitCoverage/AaveV3Ethereum_RsETHIncidentDeficitCoverage_20261208.t.sol)
- [Discussion](https://governance.aave.com/t/rseth-incident-report-april-20-2026/24580)

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
